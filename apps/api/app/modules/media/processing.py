"""Image validation and processing (runs in the worker, never in a request).

Security: the real format is sniffed from the bytes (the declared type is ignored),
decompression bombs are rejected, and every variant is re-encoded from pixels, which
drops EXIF/GPS metadata and anything appended to the file.
"""

import io
import math
from dataclasses import dataclass

from PIL import Image, ImageOps, UnidentifiedImageError

ALLOWED_FORMATS = {"JPEG": "image/jpeg", "PNG": "image/png", "WEBP": "image/webp"}
MAX_PIXELS = 40_000_000  # ~ 7700 x 5200
MIN_SIDE = 64
VARIANTS: dict[str, int] = {"thumb": 320, "md": 800, "lg": 1600}
WEBP_QUALITY = 82


class RejectedImageError(Exception):
    """The file is not an acceptable image. Not retried."""


@dataclass(frozen=True, slots=True)
class ProcessedVariant:
    name: str
    data: bytes
    width: int
    height: int


@dataclass(frozen=True, slots=True)
class ProcessedImage:
    mime_type: str
    width: int
    height: int
    blurhash: str
    variants: list[ProcessedVariant]


def process_image(data: bytes) -> ProcessedImage:
    Image.MAX_IMAGE_PIXELS = MAX_PIXELS
    try:
        with Image.open(io.BytesIO(data)) as probe:
            fmt = probe.format or ""
            probe.verify()  # structural check; the image must be reopened afterwards
        if fmt not in ALLOWED_FORMATS:
            raise RejectedImageError(f"unsupported format {fmt or 'unknown'}")
        with Image.open(io.BytesIO(data)) as opened:
            opened.load()
            image = ImageOps.exif_transpose(opened)  # apply camera rotation, then forget EXIF
    except (UnidentifiedImageError, Image.DecompressionBombError, OSError, SyntaxError) as exc:
        raise RejectedImageError(f"not a valid image: {type(exc).__name__}") from exc

    if min(image.size) < MIN_SIDE:
        raise RejectedImageError("image is too small")
    has_alpha = image.mode in ("RGBA", "LA") or "transparency" in image.info
    image = image.convert("RGBA" if has_alpha else "RGB")

    variants: list[ProcessedVariant] = []
    for name, max_side in VARIANTS.items():
        resized = image.copy()
        resized.thumbnail((max_side, max_side), Image.Resampling.LANCZOS)
        out = io.BytesIO()
        resized.save(out, format="WEBP", quality=WEBP_QUALITY, method=4)
        variants.append(ProcessedVariant(name, out.getvalue(), resized.width, resized.height))

    return ProcessedImage(
        mime_type=ALLOWED_FORMATS[fmt],
        width=image.width,
        height=image.height,
        blurhash=blurhash(image),
        variants=variants,
    )


# ── BlurHash (https://blurha.sh), 4x3 components ───────────────────────────

_B83 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz#$%*+,-.:;=?@[]^_{|}~"


def _b83(value: int, length: int) -> str:
    return "".join(_B83[(value // 83 ** (length - i - 1)) % 83] for i in range(length))


def _to_linear(v: int) -> float:
    x = v / 255
    return x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4


def _to_srgb(v: float) -> int:
    x = max(0.0, min(1.0, v))
    out = x * 12.92 if x <= 0.0031308 else 1.055 * x ** (1 / 2.4) - 0.055
    return round(out * 255)


def _sign_pow(v: float, exp: float) -> float:
    return math.copysign(abs(v) ** exp, v)


def blurhash(image: Image.Image, x_components: int = 4, y_components: int = 3) -> str:
    small = image.convert("RGB").resize((32, 32), Image.Resampling.BILINEAR)
    width, height = small.size
    raw = small.tobytes()  # packed RGB
    linear = [
        (_to_linear(raw[i]), _to_linear(raw[i + 1]), _to_linear(raw[i + 2]))
        for i in range(0, len(raw), 3)
    ]

    factors: list[tuple[float, float, float]] = []
    for j in range(y_components):
        for i in range(x_components):
            norm = 1.0 if i == 0 and j == 0 else 2.0
            r = g = b = 0.0
            for y in range(height):
                basis_y = math.cos(math.pi * j * y / height)
                for x in range(width):
                    basis = norm * math.cos(math.pi * i * x / width) * basis_y
                    pr, pg, pb = linear[y * width + x]
                    r += basis * pr
                    g += basis * pg
                    b += basis * pb
            scale = 1.0 / (width * height)
            factors.append((r * scale, g * scale, b * scale))

    dc, ac = factors[0], factors[1:]
    result = _b83((x_components - 1) + (y_components - 1) * 9, 1)
    if ac:
        max_value = max(abs(c) for f in ac for c in f)
        quantised = max(0, min(82, math.floor(max_value * 166 - 0.5)))
        max_ac = (quantised + 1) / 166
        result += _b83(quantised, 1)
    else:
        max_ac = 1.0
        result += _b83(0, 1)
    result += _b83((_to_srgb(dc[0]) << 16) + (_to_srgb(dc[1]) << 8) + _to_srgb(dc[2]), 4)
    for r, g, b in ac:
        q = [max(0, min(18, math.floor(_sign_pow(c / max_ac, 0.5) * 9 + 9.5))) for c in (r, g, b)]
        result += _b83(q[0] * 19 * 19 + q[1] * 19 + q[2], 2)
    return result
