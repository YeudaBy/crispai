import io

from PIL import Image


def jpeg_bytes(width: int = 640, height: int = 480, *, with_gps: bool = False) -> bytes:
    image = Image.new("RGB", (width, height), (200, 80, 40))
    for x in range(0, width, 40):  # some detail so the blurhash is not flat
        for y in range(height):
            image.putpixel((x, y), (20, 120, 200))
    exif = Image.Exif()
    exif[0x0110] = "TestCam"  # Model
    if with_gps:
        exif[0x8825] = {1: "N", 2: (32.0, 49.0, 0.0), 3: "E", 4: (34.0, 59.0, 0.0)}
    out = io.BytesIO()
    image.save(out, format="JPEG", exif=exif)
    return out.getvalue()


def png_with_alpha(size: int = 200) -> bytes:
    out = io.BytesIO()
    Image.new("RGBA", (size, size), (0, 0, 0, 0)).save(out, format="PNG")
    return out.getvalue()
