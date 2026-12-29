from pathlib import Path

from PIL import Image

ROOT = Path(r"D:\Yards\Distant Eye")
SRC_ICON = Path(r"C:\Users\hp\.cursor\projects\d-Yards-Distant-Eye\assets\distant_eye_icon.jpg")
SRC_SPLASH = Path(r"C:\Users\hp\.cursor\projects\d-Yards-Distant-Eye\assets\distant_eye_splash.jpg")
SRC_HORIZON = Path(r"C:\Users\hp\.cursor\projects\d-Yards-Distant-Eye\assets\distant_horizon.jpg")

icons = ROOT / "assets" / "icons"
images = ROOT / "assets" / "images"
icons.mkdir(parents=True, exist_ok=True)
images.mkdir(parents=True, exist_ok=True)

icon = Image.open(SRC_ICON).convert("RGBA")
pixels = icon.load()
width, height = icon.size
navy = (7, 14, 32, 255)
for y in range(height):
    for x in range(width):
        r, g, b, _a = pixels[x, y]
        if r > 235 and g > 235 and b > 235:
            pixels[x, y] = navy

def _close(a, b, tolerance=38):
    return all(abs(int(x) - int(y)) <= tolerance for x, y in zip(a[:3], b[:3]))


def make_transparent(image: Image.Image) -> Image.Image:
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
    stack = [(x, 0) for x in range(width)] + [(x, height - 1) for x in range(width)]
    stack += [(0, y) for y in range(height)] + [(width - 1, y) for y in range(height)]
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
    return image


icon_1024 = make_transparent(icon.resize((1024, 1024), Image.Resampling.LANCZOS))
icon_1024.save(icons / "app_icon.png")
icon_1024.save(images / "app_icon.png")
icon_1024.resize((256, 256), Image.Resampling.LANCZOS).save(icons / "tray_icon.png")
icon_1024.resize((48, 48), Image.Resampling.LANCZOS).save(icons / "tray_icon_48.png")

ico_sizes = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
icon_1024.save(ROOT / "windows" / "runner" / "resources" / "app_icon.ico", sizes=ico_sizes)

Image.open(SRC_SPLASH).convert("RGB").save(images / "splash.png", quality=92)
Image.open(SRC_HORIZON).convert("RGB").save(images / "horizon.png", quality=92)
print("assets prepared")
