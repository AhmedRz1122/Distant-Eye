from pathlib import Path

from PIL import Image

ROOT = Path(r"D:\Yards\Distant Eye")
SOURCES = [
    ROOT / "assets" / "icons" / "app_icon.png",
    ROOT / "assets" / "images" / "app_icon.png",
    ROOT / "assets" / "icons" / "tray_icon.png",
    ROOT / "assets" / "icons" / "tray_icon_48.png",
]


def _close(a, b, tolerance=38):
    return all(abs(int(x) - int(y)) <= tolerance for x, y in zip(a[:3], b[:3]))


def make_transparent(path: Path) -> None:
    image = Image.open(path).convert("RGBA")
    pixels = image.load()
    width, height = image.size
    corners = [
        pixels[0, 0],
        pixels[width - 1, 0],
        pixels[0, height - 1],
        pixels[width - 1, height - 1],
    ]
    background = tuple(sum(channel[i] for channel in corners) // 4 for i in range(3))

    visited = [[False] * width for _ in range(height)]
    stack = []
    for x in range(width):
        stack.append((x, 0))
        stack.append((x, height - 1))
    for y in range(height):
        stack.append((0, y))
        stack.append((width - 1, y))

    while stack:
        x, y = stack.pop()
        if x < 0 or y < 0 or x >= width or y >= height or visited[y][x]:
            continue
        visited[y][x] = True
        color = pixels[x, y]
        if color[3] == 0:
            continue
        if not _close(color, background) and not (
            color[0] < 28 and color[1] < 36 and color[2] < 58
        ):
            continue
        pixels[x, y] = (color[0], color[1], color[2], 0)
        stack.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))

    image.save(path)
    print(f"transparent {path}")


def main() -> None:
    source = ROOT / "assets" / "icons" / "app_icon.png"
    make_transparent(source)
    logo = Image.open(source).convert("RGBA")
    logo.save(ROOT / "assets" / "images" / "app_icon.png")
    logo.resize((256, 256), Image.Resampling.LANCZOS).save(
        ROOT / "assets" / "icons" / "tray_icon.png"
    )
    logo.resize((48, 48), Image.Resampling.LANCZOS).save(
        ROOT / "assets" / "icons" / "tray_icon_48.png"
    )
    ico_sizes = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64),  (128, 128), (256, 256)]
    logo.save(ROOT / "windows" / "runner" / "resources" / "app_icon.ico", sizes=ico_sizes)
    linux_icon = ROOT / "linux" / "distant_eye.png"
    if linux_icon.exists():
        logo.resize((128, 128), Image.Resampling.LANCZOS).save(linux_icon)
    print("logo assets updated")


if __name__ == "__main__":
    main()
