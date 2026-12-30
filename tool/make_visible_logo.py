from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(r"D:\Yards\Distant Eye")
ART = ROOT / "tool" / "app_icon_art.png"
SIZE = 1024


def _dense_bounds(image: Image.Image, alpha_min: int = 200, min_count: int = 20):
    pixels = image.load()
    width, height = image.size
    rows = [
        y
        for y in range(height)
        if sum(1 for x in range(width) if pixels[x, y][3] > alpha_min) > min_count
    ]
    cols = [
        x
        for x in range(width)
        if sum(1 for y in range(height) if pixels[x, y][3] > alpha_min) > min_count
    ]
    pad = 18
    left = max(0, cols[0] - pad)
    top = max(0, rows[0] - pad)
    right = min(width, cols[-1] + pad + 1)
    bottom = min(height, rows[-1] + pad + 1)
    return left, top, right, bottom


def build_logo(art: Image.Image) -> Image.Image:
    crop = art.crop(_dense_bounds(art))
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)

    inset = 28
    radius = 214
    rim = 34
    draw.rounded_rectangle(
        (inset, inset, SIZE - inset - 1, SIZE - inset - 1),
        radius=radius,
        fill=(236, 246, 255, 255),
    )
    draw.rounded_rectangle(
        (inset + 10, inset + 10, SIZE - inset - 11, SIZE - inset - 11),
        radius=radius - 8,
        fill=(62, 224, 208, 255),
    )
    inner = inset + rim
    draw.rounded_rectangle(
        (inner, inner, SIZE - inner - 1, SIZE - inner - 1),
        radius=radius - 22,
        fill=(14, 28, 54, 255),
    )

    target = 760
    scale = min(target / crop.width, target / crop.height)
    fitted = crop.resize(
        (max(1, int(crop.width * scale)), max(1, int(crop.height * scale))),
        Image.Resampling.LANCZOS,
    )
    left = (SIZE - fitted.width) // 2
    top = (SIZE - fitted.height) // 2 + 8
    canvas.alpha_composite(fitted, (left, top))
    return canvas


def save_icon_set(logo: Image.Image) -> None:
    icons = ROOT / "assets" / "icons"
    images = ROOT / "assets" / "images"
    logo.save(icons / "app_icon.png")
    logo.save(images / "app_icon.png")
    logo.resize((256, 256), Image.Resampling.LANCZOS).save(icons / "tray_icon.png")
    logo.resize((48, 48), Image.Resampling.LANCZOS).save(icons / "tray_icon_48.png")
    logo.resize((256, 256), Image.Resampling.LANCZOS).save(ROOT / "linux" / "distant_eye.png")
    ico_sizes = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
    logo.save(ROOT / "windows" / "runner" / "resources" / "app_icon.ico", sizes=ico_sizes)


def save_previews(logo: Image.Image) -> None:
    preview = logo.resize((256, 256), Image.Resampling.LANCZOS)
    white = Image.new("RGBA", preview.size, (255, 255, 255, 255))
    black = Image.new("RGBA", preview.size, (18, 18, 18, 255))
    Image.alpha_composite(white, preview).save(ROOT / "tool" / "_logo_on_white.png")
    Image.alpha_composite(black, preview).save(ROOT / "tool" / "_logo_on_black.png")


def main() -> None:
    source = ART if ART.exists() else ROOT / "assets" / "icons" / "app_icon.png"
    art = Image.open(source).convert("RGBA")
    if source != ART:
        art.save(ART)
    logo = build_logo(art)
    save_icon_set(logo)
    save_previews(logo)
    print("visible logo written")


if __name__ == "__main__":
    main()
