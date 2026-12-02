"""Draw the labelled radio window pictures for the docs (docs/images/<radio>_controls.png).

Run from the repository root after the gui step of build_models.py:

    python tools/build_docs_pictures.py [radio ...]

Each picture is the radio's window as the game shows it: the window picture, its knobs and
battery pictures and the LCD's home screen in Arma's LCD14 font, with labels in the style of the
R&S brochure: a blue heading and a short text at the side, and a thin line from there to the
control (straight, or with one turn). Positions come from the generated gui_layout.hpp, so the
lines follow the build. Each picture is written twice on a transparent background, in the
colours of the docs' light and dark theme (<radio>_controls.png, <radio>_controls_dark.png). Needs Pillow, Arma 3 Tools (ImageToPAA, BankRev, see build_models.py), the
game (ARMA3, for the font) and Windows' Arial.
"""

import argparse
import os
import re
import struct
import subprocess
import tempfile

import numpy as np
from PIL import Image, ImageDraw, ImageFont

import build_models as bm

ARMA3 = os.environ.get("ARMA3", r"E:\SteamLibrary\steamapps\common\Arma 3")
BANKREV = os.path.join(bm.A3_TOOLS, "BankRev", "BankRev.exe")
OUT = os.path.join(bm.ROOT, "docs", "images")
FONT, FONT_BOLD = r"C:\Windows\Fonts\arial.ttf", r"C:\Windows\Fonts\arialbd.ttf"
LCD = (48, 51, 92)
# File suffix -> heading and ink colour: the docs theme's link blues (docs/stylesheets/extra.css)
# with black, and for the dark theme (shown with #only-dark) its lighter blue with light grey
VARIANTS = {"": ((26, 117, 168), (20, 20, 20)), "_dark": ((88, 182, 228), (215, 218, 205))}
# Window picture scale, label column width, line width
SCALE, COLUMN, LINE = 1.5, 330, 2

# Labels: side ("left"/"right"), the y of its line (fraction of the window picture; outside the
# radio for a label above or below it), heading, text, and what the line points at: a region
# of gui_layout.hpp, "key:<name>" or [x, y] (fractions of the window picture), optionally with an
# offset [dx, dy] in fractions. The line runs from the label to the target's x, then straight to
# it; give labels on one side x turns that don't cross.
RADIOS = {
    "mr3000p": {
        "addon": "mr3000p",
        "dialog": "RscRadioDialog.hpp",
        "values": {"rxtx": "RX", "own": "03", "channel": "1", "modulation": "FM", "frequency": "40.000", "signal": "NO",
                   "secure": "NO", "squelch": "OFF", "power": "5W", "batteryBars": 4, "channelName": "PLT NET"},
        "labels": [
            ["left", "channel", "Channel selector", "Left click next, right click\nprevious channel", "channel"],
            ["right", 0.03, "Antenna connector", "Click to take the antenna off;\nwithout one, fit a spare", "antenna_button"],
            ["right", "volume", "Volume", "Left click up, right click down;\nall the way down switches off", "volume"],
            ["left", "display", "Display", "Home screen and menu pages", "display"],
            ["left", "gap:sel", "SEL", "Next menu page", "key:sel"],
            ["left", "key:alr", "Keypad", "Digits on CHAN, FREQ and TONE\n(CAL 1 ... SET 0)", "key:alr"],
            ["left", "key:esc", "ESC", "Delete digit, back to home", "key:esc"],
            ["right", "key:up", "\u25b2", "Channel up; previous menu page", "key:up"],
            ["right", "key:down", "\u25bc", "Channel down; next menu page", "key:down"],
            ["right", "key:ent", "ENT", "Confirm input", "key:ent"],
            ["right", "battery_visible", "Battery", "Click to take it out; click the\nempty slot to put in a spare", "battery_visible"],
        ],
    },
    "m3tr": {
        "addon": "m3tr",
        "dialog": "lcd.hpp",
        "values": {"channel2": "01", "signalLevel": 0.0, "battery": 0.75, "frequency": "40.000", "rxtx": "RX", "modulation": "FM",
                   "power": "10W", "secure": "NO", "channelName": "PLT NET"},
        "labels": [
            ["left", 0.22, "Volume control", "Left click up, right click down", "volume", [0.012, 0]],
            ["left", 0.27, "Mode switch", "OFF / RX / RX-TX: left up, right down", "power", [-0.012, 0]],
            ["left", "gps_button", "GPS socket", "Click to plug in or unplug\nthe GPS antenna", "gps_button"],
            ["left", "antenna_button", "Antenna connector (ANT)", "Click to take the antenna off;\nwithout one, fit a spare", "antenna_button"],
            ["left", 0.75, "Rotary switch", "Channels 1-9; MORE for 10-16", "channel"],
            ["left", 0.80, "Battery quick change", "Puts in your fullest spare battery", "battery_button"],
            ["right", 0.22, "Clear or discard input", "CLR/ESC: delete digit, back to home", "key:esc", [-0.006, 0]],
            ["right", 0.27, "Confirm input", "ENT", "key:ent", [0.022, 0]],
            ["left", 0.17, "Display", "Home screen and menu pages", "display"],
            ["right", 0.75, "Menu navigation", "\u25b2 home  \u25bc last  \u25c4 previous  \u25ba next", "dpad"],
            ["right", 0.80, "Keypad", "Digits on CHAN, FREQ and TONE", "key:8"],
        ],
    },
}


def macros(path):
    text = open(path, encoding="utf-8").read()
    values = {name: float(value) for name, value in re.findall(r"#define (\w+) ([\d.]+)\n", text)}
    keys = re.search(r"#define \w*KEYS (\{.*\})", text)
    parsed = {}
    if keys:
        for name, *box in re.findall(r'\{"(\w+)", ([\d.]+), ([\d.]+), ([\d.]+), ([\d.]+)\}', keys.group(1)):
            parsed[name] = [float(v) for v in box]
    return values, parsed


def to_png(paa, png):
    subprocess.run([bm.IMAGE_TO_PAA, paa, png], check=True, capture_output=True)
    return Image.open(png).convert("RGBA")


class Lcd14:
    # Arma's LCD14 font (lcd46: the largest size), from the game's uifonts_f_data.pbo. The glyph
    # table holds per glyph: index (character - 32), sheet, x, y, width, height, advance.
    CELL, INK_TOP = 71, 21

    def __init__(self, tmp):
        subprocess.run([BANKREV, "-f", tmp, os.path.join(ARMA3, "Addons", "uifonts_f_data.pbo")], check=True, capture_output=True)
        folder = os.path.join(tmp, "uifonts_f_data", "fonts", "lcd14")
        raw = open(os.path.join(folder, "lcd46.fxy"), "rb").read()
        records = (struct.unpack_from("<7H", raw, 8 + 14 * i) for i in range((len(raw) - 8) // 14))
        self.glyphs = {r[0] + 32: r[1:] for r in records}
        self.sheets = {}
        self.folder, self.tmp = folder, tmp

    def glyph(self, c):
        if c == " ":
            # No advance in the table; the game leaves a gap about a character wide
            return None, self.glyphs[ord("0")][5]
        sheet, x, y, w, h, advance = self.glyphs[ord(c)]
        if sheet not in self.sheets:
            name = f"lcd46-{sheet:02d}"
            self.sheets[sheet] = to_png(os.path.join(self.folder, name + ".paa"), os.path.join(self.tmp, name + ".png"))
        return self.sheets[sheet].crop((x, y, x + w, y + h)), advance

    def width(self, text, size):
        return sum(self.glyph(c)[1] for c in text) * size / self.CELL

    def draw(self, canvas, text, x, top, size):
        # size: the font size (sizeEx) in px, which the game maps to the glyph cell's height
        k = size / self.CELL
        for c in text:
            glyph, advance = self.glyph(c)
            if glyph is not None:
                glyph = glyph.resize((max(1, round(glyph.width * k)), max(1, round(glyph.height * k))), Image.LANCZOS)
                ink = Image.new("RGBA", glyph.size, LCD + (0,))
                ink.putalpha(glyph.getchannel("A"))
                canvas.alpha_composite(ink, (round(x), round(top)))
            x += advance * k


def draw_lcd(canvas, font, dialog, display, values):
    # Home screen controls of the dialog: class X: Base {LCD_POS(x, y, w, h); key = value; ...};
    dx, dy, dw, dh = display
    width, height = canvas.size
    classes = {}
    for name, base, body in re.findall(r"class (\w+): ([\w(),]+) \{(LCD_POS\([^}]*)\};", open(dialog, encoding="utf-8").read()):
        props = dict(classes.get(base, {}))
        props["kind"] = props.get("kind") or {"EGVAR(common,LcdText)": "text", "EGVAR(common,LcdSegment)": "segment",
                                              "EGVAR(common,LcdBar)": "bar"}.get(base)
        props["pos"] = [float(v) for v in re.search(r"LCD_POS\(([^)]*)\)", body).group(1).split(",")]
        props.update({k: v.strip().strip('"') for k, v in re.findall(r"(\w+) = ([^;]+);", body)})
        classes[name] = props
    draw = ImageDraw.Draw(canvas)
    for props in classes.values():
        if props.get("m3trs_page", "home") != "home":
            continue
        fx, fy, fw, fh = props["pos"]
        left, top = (dx + fx * dw) * width, (dy + fy * dh) * height
        w, h = fw * dw * width, fh * dh * height
        field = props.get("m3trs_field", "")
        value = values.get(field)
        if props["kind"] == "segment":
            if field == "" or value >= int(props.get("m3trs_segment", 0)):
                draw.rectangle([left, top, left + w, top + h], fill=LCD)
        elif props["kind"] == "bar":
            draw.rectangle([left, top, left + w, top + h], outline=LCD, width=2)
            draw.rectangle([left, top, left + w * value, top + h], fill=LCD)
        else:
            # Like renderGui: an empty field shows the control's own text (e.g. the MR3000P's caption)
            text = props.get("text", "") if value in (None, "") else props.get("m3trs_format", "%1").replace("%1", str(value))
            x = {0: left, 1: left + w - font.width(text, h), 2: left + (w - font.width(text, h)) / 2}[int(props.get("style", 0))]
            font.draw(canvas, text, x, top, h)


def window_picture(name, spec, font, tmp):
    addon = os.path.join(bm.ROOT, "addons", spec["addon"])
    ui = os.path.join(addon, "data", "ui")
    regions, keys = macros(os.path.join(addon, "gui_layout.hpp"))
    region = {r[4:-2].lower() for r in regions if r.startswith("GUI_") and r.endswith("_X")}
    region = {r: [regions[f"GUI_{r.upper()}_{a}"] for a in "XYWH"] for r in region}
    picture = to_png(os.path.join(ui, f"m3trs_{name}_gui_ca.paa"), os.path.join(tmp, "gui.png"))
    size = picture.size
    # Knobs at their default position (channel 1, volume 0.8, on), the battery in and the antenna
    # fitted (radios come without the GPS antenna, so its socket stays free)
    layers = [("channel", "channel_0"), ("volume", "volume_4"), ("power", "power_2"), ("battery", "battery_0"),
              ("antenna_overlay", "antenna_overlay_0")]
    canvas = Image.new("RGBA", (size[0], round(size[1] * 1.25)), (0, 0, 0, 0))
    canvas.alpha_composite(picture)
    for key, frame in layers:
        path = os.path.join(ui, "knobs", f"{frame}_ca.paa")
        if key not in region or not os.path.isfile(path):
            continue
        x, y, w, h = region[key]
        layer = to_png(path, os.path.join(tmp, frame + ".png")).resize((round(w * size[0]), round(h * size[1])), Image.LANCZOS)
        canvas.alpha_composite(layer, (round(x * size[0]), round(y * size[1])))
    window = canvas.crop((0, 0) + size)
    draw_lcd(window, font, os.path.join(addon, spec["dialog"]), region["display"], spec["values"])
    # The battery reaches below the picture's edge only while it slides; at rest it is inside
    canvas.paste(window, (0, 0))
    canvas = canvas.crop((0, 0) + size)
    if keys:
        kx, ky, kw, kh = region["keypad"]
        for key, (x, y, w, h) in keys.items():
            region[f"key:{key}"] = [kx + x * kw, ky + y * kh, w * kw, h * kh]
        if all(f"key:{d}" in region for d in ("up", "down", "left", "right")):
            boxes = [region[f"key:{d}"] for d in ("up", "down", "left", "right")]
            x0, y0 = min(b[0] for b in boxes), min(b[1] for b in boxes)
            region["dpad"] = [x0, y0, max(b[0] + b[2] for b in boxes) - x0, max(b[1] + b[3] for b in boxes) - y0]
    return canvas, region


def centre(region, target, offset=(0, 0)):
    if isinstance(target, list):
        return target
    x, y, w, h = region[target]
    return [x + w / 2 + offset[0], y + h / 2 + offset[1]]


def build(name):
    spec = RADIOS[name]
    with tempfile.TemporaryDirectory() as tmp:
        font = Lcd14(tmp)
        window, region = window_picture(name, spec, font, tmp)
    # Crop the window picture to the radio
    alpha = np.asarray(window)[:, :, 3] > 8
    ys, xs = np.nonzero(alpha.any(axis=1))[0], np.nonzero(alpha.any(axis=0))[0]
    box = (xs[0], ys[0], xs[-1] + 1, ys[-1] + 1)
    radio = window.crop(box)
    radio = radio.resize((round(radio.width * SCALE), round(radio.height * SCALE)), Image.LANCZOS)
    W, H = window.size

    def to_canvas(fx, fy):
        return (fx * W - box[0]) * SCALE + COLUMN, (fy * H - box[1]) * SCALE + top

    labels = []
    for side, line_y, heading, text, target, *offset in spec["labels"]:
        tx, ty = centre(region, target, offset[0] if offset else (0, 0))
        if isinstance(line_y, str):
            if line_y.startswith("gap:"):
                # Between the key's row and the row above it
                x, y, w, h = region["key:" + line_y[4:]]
                line_y = y - (y - max(r[1] + r[3] for k, r in region.items() if k.startswith("key:") and r[1] + r[3] <= y + 1e-6)) / 2
            else:
                line_y = centre(region, line_y)[1]
        labels.append((side, line_y, heading, text, tx, ty))
    heading_font, text_font = ImageFont.truetype(FONT_BOLD, 21), ImageFont.truetype(FONT, 17)
    text_height = lambda t: 26 + 21 * (t.count("\n") + 1)  # noqa: E731
    above = max([0] + [text_height(t) - ((ly * H - box[1]) * SCALE) + 10 for _, ly, _, t, _, _ in labels])
    below = max([0] + [((ly * H - box[1]) * SCALE) - radio.height + 16 for _, ly, _, _, _, _ in labels])
    top = round(max(above, 20))
    size = (radio.width + 2 * COLUMN, round(top + radio.height + max(below, 20)))
    # Headings and ink (text, lines) as masks, coloured per variant below
    headings, ink = Image.new("L", size), Image.new("L", size)
    draw_headings, draw_ink = ImageDraw.Draw(headings), ImageDraw.Draw(ink)
    for side, line_y, heading, text, tx, ty in labels:
        x, y = to_canvas(tx, ty)
        _, ly = to_canvas(0, line_y)
        edge = 12 if side == "left" else size[0] - 12
        # Heading and text above the line, at the outer edge
        anchor = "ls" if side == "left" else "rs"
        align = "left" if side == "left" else "right"
        lines = text.split("\n") if text else []
        base = ly - 8 - 21 * len(lines)
        draw_headings.text((edge, base), heading, font=heading_font, fill=255, anchor=anchor)
        for i, line in enumerate(lines):
            draw_ink.text((edge, base + 21 * (i + 1)), line, font=text_font, fill=255, anchor=anchor, align=align)
        draw_ink.line([(edge, ly), (x, ly), (x, y)], fill=255, width=LINE)
    os.makedirs(OUT, exist_ok=True)
    for suffix, (heading_color, ink_color) in VARIANTS.items():
        # Transparent, so the picture sits on the docs page's own background
        canvas = Image.new("RGBA", size, (0, 0, 0, 0))
        canvas.alpha_composite(radio, (COLUMN, top))
        for mask, color in ((ink, ink_color), (headings, heading_color)):
            layer = Image.new("RGBA", size, color)
            layer.putalpha(mask)
            canvas.alpha_composite(layer)
        path = os.path.join(OUT, f"{name}_controls{suffix}.png")
        canvas.save(path, optimize=True)
        print(path, canvas.size)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("radios", nargs="*", default=list(RADIOS))
    for name in parser.parse_args().radios:
        build(name)


if __name__ == "__main__":
    main()
