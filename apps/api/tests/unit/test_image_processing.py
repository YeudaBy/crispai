import io

import pytest
from PIL import Image

from app.modules.media.processing import RejectedImageError, process_image
from tests.images import jpeg_bytes, png_with_alpha


def test_variants_are_webp_resized_and_metadata_free() -> None:
    result = process_image(jpeg_bytes(3000, 2000, with_gps=True))
    assert (result.width, result.height, result.mime_type) == (3000, 2000, "image/jpeg")
    sizes = {v.name: (v.width, v.height) for v in result.variants}
    assert sizes == {"thumb": (320, 213), "md": (800, 533), "lg": (1600, 1067)}
    for variant in result.variants:
        with Image.open(io.BytesIO(variant.data)) as image:
            assert image.format == "WEBP"
            assert not image.getexif()  # no camera / GPS metadata survives
    assert len(result.blurhash) == 28


def test_small_images_are_not_upscaled() -> None:
    result = process_image(jpeg_bytes(500, 300))
    assert {(v.width, v.height) for v in result.variants} == {(320, 192), (500, 300)}


def test_png_transparency_is_preserved() -> None:
    result = process_image(png_with_alpha())
    with Image.open(io.BytesIO(result.variants[0].data)) as image:
        assert image.mode == "RGBA"


def test_exif_orientation_is_applied() -> None:
    image = Image.new("RGB", (400, 200), "red")
    exif = Image.Exif()
    exif[0x0112] = 6  # rotate 90° CW on display
    out = io.BytesIO()
    image.save(out, format="JPEG", exif=exif)
    result = process_image(out.getvalue())
    assert (result.width, result.height) == (200, 400)


@pytest.mark.parametrize(
    "data",
    [
        b"definitely not an image",
        b"GIF89a" + b"\x00" * 100,
        b"<svg xmlns='http://www.w3.org/2000/svg'/>",
    ],
)
def test_rejects_non_images(data: bytes) -> None:
    with pytest.raises(RejectedImageError):
        process_image(data)


def test_rejects_tiny_and_unsupported_formats() -> None:
    with pytest.raises(RejectedImageError, match="too small"):
        process_image(jpeg_bytes(40, 40))
    gif = io.BytesIO()
    Image.new("RGB", (100, 100)).save(gif, format="GIF")
    with pytest.raises(RejectedImageError, match="unsupported format GIF"):
        process_image(gif.getvalue())


def test_rejects_decompression_bombs(monkeypatch: pytest.MonkeyPatch) -> None:
    import app.modules.media.processing as processing

    monkeypatch.setattr(processing, "MAX_PIXELS", 10_000)
    # process_image writes Pillow's global limit; put it back so later tests see the real one.
    monkeypatch.setattr(Image, "MAX_IMAGE_PIXELS", Image.MAX_IMAGE_PIXELS)
    with pytest.raises(RejectedImageError):
        process_image(jpeg_bytes(400, 400))
