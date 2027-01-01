"""產生 Android 圖標。改了形狀或顏色後執行：python3 tool/make_icon.py

需要 Pillow。形狀的座標以 1254×1254 的原圖為準。
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"

BLUE = "#0173FD"
YELLOW = "#FFD904"
WHITE = "#FFFFFF"

ART = 1254
RADIUS = 48
# 左、上、右、下
CARDS = [
    (136, 215, 444, 695),
    (136, 725, 444, 1041),
    (474, 215, 782, 499),
    (474, 529, 782, 1041),
    (812, 529, 1120, 1041),
]
# 書籤往上超出畫面，桌面移動圖標時才不會露出上緣。
RIBBON = [(818, -500), (1082, -500), (1082, 507), (950, 399), (818, 507)]

# 自適應圖標是 108dp，桌面只會顯示中間的 72dp，再裁成圓形或圓角。
# 圖案縮到 88%，圓形裁切時四角的課程方塊仍然完整。
CANVAS = 108
VISIBLE = 72
SCALE = 0.88


def to_canvas(x, y, canvas=CANVAS, visible=VISIBLE, scale=SCALE):
    k = visible / ART * scale
    return canvas / 2 + (x - ART / 2) * k, canvas / 2 + (y - ART / 2) * k


def number(value):
    return f"{value:.2f}".rstrip("0").rstrip(".")


def card_path(card):
    left, top = to_canvas(*card[:2])
    right, bottom = to_canvas(*card[2:])
    r = RADIUS * VISIBLE / ART * SCALE
    w, h, n = right - left - 2 * r, bottom - top - 2 * r, number
    arc = f"a{n(r)},{n(r)} 0 0 1"
    return (
        f"M{n(left + r)},{n(top)}h{n(w)}{arc} {n(r)},{n(r)}"
        f"v{n(h)}{arc} {n(-r)},{n(r)}h{n(-w)}{arc} {n(-r)},{n(-r)}"
        f"v{n(-h)}{arc} {n(r)},{n(-r)}z"
    )


def ribbon_path():
    points = [to_canvas(x, y) for x, y in RIBBON]
    return "M" + "L".join(f"{number(x)},{number(max(y, 0))}" for x, y in points) + "z"


def vector(card_color, ribbon_color):
    paths = [(card_path(card), card_color) for card in CARDS]
    paths.append((ribbon_path(), ribbon_color))
    body = "".join(
        f'    <path\n        android:fillColor="{color}"\n        android:pathData="{data}" />\n'
        for data, color in paths
    )
    return (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<!-- 由 tool/make_icon.py 產生。 -->\n"
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        f'    android:width="{CANVAS}dp"\n    android:height="{CANVAS}dp"\n'
        f'    android:viewportWidth="{CANVAS}"\n    android:viewportHeight="{CANVAS}">\n'
        f"{body}</vector>\n"
    )


ADAPTIVE = """<?xml version="1.0" encoding="utf-8"?>
<!-- 由 tool/make_icon.py 產生。 -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@android:color/white" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
"""


def legacy_png(size):
    """Android 7 以下不會自己裁切，所以直接畫成圓角方形。"""
    big = size * 8
    box = big * 44 / 48
    k = box / ART * SCALE

    def at(x, y):
        return big / 2 + (x - ART / 2) * k, big / 2 + (y - ART / 2) * k

    art = Image.new("RGB", (big, big), WHITE)
    draw = ImageDraw.Draw(art)
    for card in CARDS:
        draw.rounded_rectangle((*at(*card[:2]), *at(*card[2:])), RADIUS * k, BLUE)
    draw.polygon([at(x, y) for x, y in RIBBON], YELLOW)

    mask = Image.new("L", (big, big), 0)
    edge = (big - box) / 2
    ImageDraw.Draw(mask).rounded_rectangle(
        (edge, edge, big - edge, big - edge), box * 0.22, 255
    )
    art.putalpha(mask)
    return art.resize((size, size), Image.Resampling.LANCZOS)


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    write(RES / "drawable/ic_launcher_foreground.xml", vector(BLUE, YELLOW))
    # 「主題圖標」只看形狀，顏色由系統決定。
    write(RES / "drawable/ic_launcher_monochrome.xml", vector(WHITE, WHITE))
    write(RES / "mipmap-anydpi-v26/ic_launcher.xml", ADAPTIVE)
    for name, size in {
        "mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192,
    }.items():
        legacy_png(size).save(RES / f"mipmap-{name}/ic_launcher.png", optimize=True)
    legacy_png(384).save(ROOT / "docs/icon.png", optimize=True)  # README 用
