"""Build the in-game models from the Blender sources in assets/.

Run from the repository root:

    python tools/build_models.py [--only textures,model,icon] [model ...]

For each model it writes into addons/<component>/data/:
- <set>_co/_nohq/_smdi/_as.paa and <set>.rvmat for each texture set the component owns,
  from the PBR textures in assets/textures ("textures")
- m3trs_<model>.p3d (MLOD, built by tools/build_models_blender.py inside Blender) ("model")
- ui/m3trs_<model>_ca.paa, the inventory picture rendered in Blender ("icon")
- ui/m3trs_<model>_gui_ca.paa and ../gui_layout.hpp, the radio GUI background and its click
  regions, for models with a "gui" entry ("gui")

Needs Pillow and numpy, Arma 3 Tools (ImageToPAA) and Blender with the
"Arma 3 Object Builder" extension enabled. Set A3_TOOLS or BLENDER if they
are not in their default locations.
"""

import argparse
import itertools
import json
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
A3_TOOLS = os.environ.get("A3_TOOLS", r"E:\SteamLibrary\steamapps\common\Arma 3 Tools")
IMAGE_TO_PAA = os.path.join(A3_TOOLS, "ImageToPAA", "ImageToPAA.exe")
BLENDER = os.environ.get("BLENDER", r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe")

# Texture set name -> (owning component, source texture prefix in assets/textures).
# A set is built with its owning component; other models can still use it.
TEXTURE_SETS = {
    "m3trs_mr3000p": ("mr3000p", "HandheltRadio"),
    "m3trs_m3tr_body": ("m3tr", "Corpus_high"),
    "m3trs_m3tr_panel": ("m3tr", "Radio_2"),
    "m3trs_m3tr_ampfilter1": ("m3tr", "Ampfilter_First"),
    "m3trs_m3tr_ampfilter2": ("m3tr", "Ampfilter_Second"),
    "m3trs_accessories_handset": ("accessories", "Telephone"),
    "m3trs_accessories_speaker_mic": ("accessories", "HandRadio"),
    "m3trs_accessories_headset": ("accessories", "Headphones"),
    "m3trs_accessories_headset_stand": ("accessories", "HeadphoneHolder"),
}
# Textures are at most this size (the 4096 sources would make the mod much bigger for detail
# nobody sees on a radio)
MAX_TEXTURE_SIZE = 2048

# parts: [entity, offset xyz, rotation, objects]. Offsets are in metres, Blender axes (front +Y,
# up +Z), applied after the rotation. Rotation is degrees about Z, or [x, y, z] degrees.
# objects optionally limits the part to source objects whose names start with one of the
# given prefixes. The offsets were measured from the source entities because the split put
# every entity's origin at its own bottom centre.
# materials: source material name -> texture set.
# Boxes for shadow, geometry and fire geometry are [min xyz, max xyz]; without "hull" one box
# around the whole model is used. The antenna box is only used for the shadow.
# cylinders: source objects (name prefixes) that the low LODs draw as a simple cylinder, for
# thin antennas that decimation would otherwise make vanish.
# recenter: move the model so it rests on Z = 0 with its footprint centred (item models).
# lods: [[resolution, decimate ratio], ...] instead of the default visual LODs (VISUAL_LODS in
# build_models_blender.py), for models too big for the default lowest LOD to cast a shadow.
# icon_view: direction from the model to the camera for the inventory picture; icon_roll
# turns the picture by that many degrees. icon: False for models without one (props).
# selections: named selection -> indices into parts (and "display" for the display's faces); those
# faces get the selection in every visual LOD, for model.cfg animations (the station's radio,
# hidden while its rack is empty).
# shadow_box: False leaves out the shadow box, for thin props whose box would cast a solid
# rectangle; they cast their shadow from the lowest visual LOD.
# gui: radio GUI background: the parts to show, the camera direction and the knobs. Optional:
# size [width, height] for a wide picture (default 1024 square), layout (header file name,
# default gui_layout.hpp), prefix (macro prefix, default GUI) and knob_dir (default knobs),
# so one addon can hold several radio windows; light [x, y, z], the direction from the model to
# the sun (default: the inventory pictures' sun, from above). Every window uses FRONT_LIGHT, turned
# to its panel, so all radios are lit alike.
# keys: clickable keys, source object name prefix -> rows of key names (top to bottom, left to
# right on screen) or "dpad" for a four-way pad; or another model's name to reuse its keys.
# buttons: other clickable parts, region name -> source object name prefixes. They stay in the
# picture; gui_layout.hpp gets their region (e.g. the M3TR's battery quick change button).
# gui_only: the entry only builds a radio window (no textures, model or icon). Each knob
# is its source objects (name prefixes) and one angle per position, in degrees about the
# knob's vertical axis, anticlockwise seen from above, relative to the modelled position. The
# index of a position is the state the radio window shows it for (common renderGui):
# channel = channel index, volume = volume / 0.2, power = 0 off / 1 on. The display region is
# found in the render (the lit LCD).
# A moving part (the MR3000P battery) has "offsets" instead of "angles": one [x, y, z] move in
# metres per frame of its animation, with "hidden" to leave it out of the background (the
# dialog shows or fades its picture instead) and "frame_size" for frames larger than 128 px.
# Its region may reach past the picture; gui_layout.hpp also gets its frame count and, for a
# hidden part, <part>_visible: where it shows at its first position (the dialog's click area).
# A hidden part with "frame": False doesn't count for the picture's framing (an overlay that
# reaches far out, like a whip seen from above), and with "clip": True its region is cut to the
# picture, so it runs out of the window (the MR3000P's antenna). A window whose knobs name
# another model takes only its turning knobs, not its hidden parts.

# Volume knob without a scale (MR3000P): six positions 30 degrees apart, turning clockwise to
# go up. Modelled at position 4, ACRE2's default volume (0.8).
VOLUME_ANGLES = [(4 - i) * 30 for i in range(6)]

# The radio windows' sun for a front facing +Y: from the front, above and a little to the left,
# so shadows fall down. It is relative to the radio's front, not to the camera, so fronts seen
# at a slant (the MR3000P) are as bright as those seen straight on. Steeper, shadows reach the
# vehicle mount's labels and its base's edge glares.
FRONT_LIGHT = [0.15, 0.8, 0.5]

MODELS = {
    "mr3000p": {
        "component": "mr3000p",
        "materials": {"HandheltRadio": "m3trs_mr3000p"},
        "mass": 1.0,
        # The battery slides into the body shell, flush with its sides (as wide as the shell, see
        # assets/README.md), the antenna sits on the TNC connector at the top left (seen from the
        # front).
        "parts": [
            ["mr3000p_body", [0, 0, 0]],
            ["mr3000p_battery", [-0.0053, -0.0004, 0]],
            ["mr3000p_antenna_short", [-0.0353, -0.0081, 0.1848]],
        ],
        # Source objects drawn as a simple cylinder in the low LODs (see build_models_blender.py)
        "cylinders": ["HandheltRadio.028"],
        "hull": [[[-0.0516, -0.0218, 0.0], [0.0516, 0.0218, 0.1865]]],
        "antenna": [[-0.0453, -0.0181, 0.1848], [-0.0253, 0.0019, 0.6043]],
        # From high up, so the upright antenna doesn't shrink the radio in the picture
        "icon_view": [-0.6, 1, 2.2],
        "gui": {
            # The antenna as in the model: an overlay the window shows while it is fitted
            "parts": [
                ["mr3000p_body", [0, 0, 0]],
                ["mr3000p_battery", [-0.0053, -0.0004, 0]],
                ["mr3000p_antenna_short", [-0.0353, -0.0081, 0.1848]],
            ],
            "view": [0, 1, 0.5],
            "light": FRONT_LIGHT,
            # Left and right knurled knobs on top, seen from the front. Endless knobs: the
            # channel knob turns 22.5 degrees per channel.
            "knobs": {
                "channel": {"objects": ["HandheltRadio.011"], "angles": [-22.5 * i for i in range(16)]},
                "volume": {"objects": ["HandheltRadio.010"], "angles": VOLUME_ANGLES},
                # The battery slides down off the body when it is swapped (batteries addon)
                "battery": {"objects": ["HandheltRadio_low", "HandheltRadio.023"], "hidden": True,
                            "offsets": [[0, 0, -0.03 * i / 11] for i in range(12)], "frame_size": [512, 256]},
                # The antenna on its connector, running out of the top of the window
                "antenna_overlay": {"objects": ["HandheltRadio.028"], "offsets": [[0, 0, 0]], "hidden": True,
                                    "frame": False, "clip": True},
            },
            # Keypad: one object, each key two loose parts (body and face), named by row
            "keys": {
                "HandheltRadio.003": [["cal", "syn", "up"], ["aut", "sel", "down"], ["alr", "pwr", "spc"], ["esc", "set", "ent"]],
            },
            # The antenna connector on top (the background shows it without the antenna)
            "buttons": {"antenna_button": ["HandheltRadio.007", "HandheltRadio.027"]},
        },
    },
    "m3tr": {
        "component": "m3tr",
        "materials": {
            "Corpus_high": "m3trs_m3tr_body",
            "Radio_2": "m3trs_m3tr_panel",
            "Radio_2_ON": "m3trs_m3tr_panel",
            "HandheltRadio": "m3trs_mr3000p",
        },
        "mass": 6.0,
        # The radio stands on the battery, the whip on the small connector at the -X end of the
        # top panel (ANT). The large toothed one next to it (GPS) stays free: the GPS antenna
        # that sat on it in the source is its own item (m3tr_gps).
        "parts": [
            ["m3tr_battery", [0, 0, 0]],
            ["m3tr_radio", [0, 0, 0.1249]],
            ["m3tr_antenna_whip", [-0.1361, 0.0187, 0.45], -96.9],
        ],
        "cylinders": ["HandheltRadio.026"],
        "hull": [
            [[-0.1744, -0.0716, 0.0], [0.1744, 0.0716, 0.1249]],
            [[-0.1761, -0.0626, 0.1249], [0.1761, 0.0626, 0.4988]],
        ],
        "antenna": [[-0.1555, -0.0162, 0.4559], [-0.1305, 0.0088, 1.1955]],
        "icon_view": [-0.6, 1, 2.2],
        "gui": {
            # The whip and the GPS antenna on their connectors, as in the manpack model (radio
            # here at the origin, there on its battery): overlays the window shows while they
            # are connected
            "parts": [
                ["m3tr_radio", [0, 0, 0]],
                ["m3tr_antenna_whip", [-0.1361, 0.0187, 0.3251], -96.9],
                ["gps_antenna", [-0.1341, 0.0355, 0.325], -96.9],
            ],
            # The control panel on top, seen straight down. A slanted view shifts the tall
            # pointer knobs' tops against the panel markings (parallax); the tiny -Y offset
            # only orients the camera so the labels read upright.
            "view": [0, -0.01, 1],
            # FRONT_LIGHT for a panel facing up (+Z) with its labels' top towards +Y
            "light": [-0.15, 0.5, 0.8],
            # Angles measured from the panel markings in a top-down render:
            # - Channel selector: marks every 30 degrees clockwise MAN, 1-9, MORE, modelled at
            #   1. Channels 1-9 use positions 1-9, channels 10-16 rest on MORE.
            # - Power switch: modelled at RX-TX; RX is 28 and OFF 58 degrees anticlockwise.
            #   Positions OFF, RX, RX-TX (see fnc_onKnob).
            # - VOL: the volume arc runs clockwise from 7 degrees anticlockwise of the modelled
            #   pointer (quiet end) to 77 degrees clockwise of it (loud end).
            "knobs": {
                "channel": {"objects": ["RadioMR300.160"], "angles": [-30 * min(i, 9) for i in range(16)]},
                "power": {"objects": ["RadioMR300.194"], "angles": [58, 28, 0]},
                "volume": {"objects": ["RadioMR300.159"], "angles": [round(7 - 16.8 * i, 1) for i in range(6)]},
                # Overlays: antenna on ANT and GPS antenna on the GPS socket, seen from above
                "antenna_overlay": {"objects": ["HandheltRadio.026"], "offsets": [[0, 0, 0]], "hidden": True, "frame": False},
                "gps_overlay": {"objects": ["HandheltRadio.030", "HandheltRadio.031", "HandheltRadio.032", "HandheltRadio.033"],
                                "offsets": [[0, 0, 0]], "hidden": True, "frame": False},
            },
            # Number keys, CLR/ESC above ENT, and the four-way pad. CLR/ESC is "esc" like the
            # MR3000P's ESC, so menus handle both radios alike.
            "keys": {
                "RadioMR300.156": [["1", "2", "3", "4", "5"], ["6", "7", "8", "9", "0"]],
                "RadioMR300.157": [["esc"], ["ent"]],
                "RadioMR300.158": "dpad",
            },
            # The round button left of the channel selector, below the earth symbol: the
            # real one has another use, here it changes the battery (the window doesn't show it)
            # The antenna connector (ANT, the small one) and the GPS socket (the large toothed
            # one) at the left, without antenna or GPS antenna
            "buttons": {
                "battery_button": ["RadioMR300.189", "RadioMR300.188"],
                "antenna_button": ["RadioMR300.175", "RadioMR300.179", "RadioMR300.180"],
                "gps_button": ["RadioMR300.173", "RadioMR300.176", "RadioMR300.177", "RadioMR300.178"],
            },
        },
    },
    "m3tr_vehicle": {
        "component": "m3tr",
        "gui_only": True,
        "materials": {},
        "gui": {
            # The radio_slot empty in vehicle_mount.blend: the M3TR lies in the mount's bay with
            # its control panel facing forward (+Y), labels upright.
            "parts": [
                ["vehicle_mount", [0, 0, 0]],
                ["m3tr_radio", [0.0918, -0.1272, 0.2883], [90, 0.01, 179.78]],
            ],
            # Straight from the front, no parallax on the knobs; the tiny +Z only orients the
            # camera.
            "view": [0, 1, 0.0001],
            "light": FRONT_LIGHT,
            "size": [2048, 1024],
            "layout": "gui_layout_vehicle.hpp",
            "prefix": "GUI_VEHICLE",
            "knob_dir": "knobs_vehicle",
            # Same knobs and angles as the M3TR window; the radio's axes are turned by the slot,
            # so the angles are about the knob axis, which now points forward.
            "knobs": "m3tr",
            "knob_axis": [0, 1, 0],
            "keys": "m3tr",
        },
    },
    "mr3000p_battery": {
        "component": "mr3000p",
        "materials": {"HandheltRadio": "m3trs_mr3000p"},
        "mass": 0.3,
        "parts": [["mr3000p_battery", [0, 0, 0]]],
        "recenter": True,
    },
    "mr3000p_antenna": {
        "component": "mr3000p",
        "materials": {"HandheltRadio": "m3trs_mr3000p"},
        "mass": 0.05,
        # Lying on its side
        "parts": [["mr3000p_antenna_short", [0, 0, 0], [0, 90, 0]]],
        "recenter": True,
        "icon_view": [0, 0.3, 1],
        "icon_roll": 45,
    },
    "m3tr_battery": {
        "component": "m3tr",
        "materials": {"Radio_2": "m3trs_m3tr_panel"},
        "mass": 1.5,
        "parts": [["m3tr_battery", [0, 0, 0]]],
        "recenter": True,
    },
    "m3tr_antenna": {
        "component": "m3tr",
        "materials": {"HandheltRadio": "m3trs_mr3000p"},
        "mass": 0.3,
        # The whip, lying on its side
        "parts": [["m3tr_antenna_whip", [0, 0, 0], [0, 90, 0]]],
        "recenter": True,
        "icon_view": [0, 0.3, 1],
        "icon_roll": 45,
    },
    # GPS antenna for the manpacks' GPS socket: dome on a square base with its plug, standing
    "m3tr_gps": {
        "component": "m3tr",
        "materials": {"HandheltRadio": "m3trs_mr3000p"},
        "mass": 0.2,
        "parts": [["gps_antenna", [0, 0, 0]]],
        "recenter": True,
        "icon_view": [-0.6, 1, 1.2],
    },
    # Accessories from the source pack: decoration props only, no function
    "handset": {
        "component": "accessories",
        "materials": {"Telephone": "m3trs_accessories_handset"},
        "mass": 0.5,
        "parts": [["handset", [0, 0, 0]]],
        "recenter": True,
        "icon": False,
        "shadow_box": False,
    },
    "speaker_mic": {
        "component": "accessories",
        "materials": {"HandRadio": "m3trs_accessories_speaker_mic"},
        "mass": 0.4,
        "parts": [["speaker_mic", [0, 0, 0]]],
        "recenter": True,
        "icon": False,
        "shadow_box": False,
    },
    "headset": {
        "component": "accessories",
        "materials": {"Headphones": "m3trs_accessories_headset"},
        "mass": 0.3,
        "parts": [["headset", [0, 0, 0]]],
        "recenter": True,
        "icon": False,
        "shadow_box": False,
    },
    "headset_stand": {
        "component": "accessories",
        "materials": {"HeadphoneHolder": "m3trs_accessories_headset_stand"},
        "mass": 0.4,
        "parts": [["headset_stand", [0, 0, 0]]],
        "recenter": True,
        "icon": False,
        "shadow_box": False,
    },
    "m3tr_station": {
        "component": "m3tr",
        "materials": {
            "Ampfilter_First": "m3trs_m3tr_ampfilter1",
            "Ampfilter_Second": "m3trs_m3tr_ampfilter2",
            "Corpus_high": "m3trs_m3tr_body",
            "Radio_2": "m3trs_m3tr_panel",
            "Radio_2_ON": "m3trs_m3tr_panel",
            "HandheltRadio": "m3trs_mr3000p",
        },
        "mass": 15.0,
        # The M3TR in the vehicle mount, as in the vehicle mount window (m3tr_vehicle): on the
        # radio_slot empty, without battery or antenna (the mount powers it, the antenna is the
        # station's).
        "parts": [
            ["vehicle_mount", [0, 0, 0]],
            ["m3tr_radio", [0.0918, -0.1272, 0.2883], [90, 0.01, 179.78]],
        ],
        # About 35k faces: one level more than the radios, so the lowest (shadow) level stays
        # under the face count Arma accepts for shadows
        "lods": [[1, 1.0], [2, 0.3], [4, 0.1], [8, 0.025]],
        # The M3TR's display, lit while the station's radio is on (hidden selection, see
        # build_display)
        "display": {
            "material": "Radio_2_ON",
            "source": "Radio_2",
            "box": [1933, 1044, 2048, 1312],
            "size": [128, 256],
            "selection": "display",
        },
        # The radio with its display, hidden while the station's rack is empty (model.cfg), which
        # leaves the empty mount
        "selections": {"radio": [1, "display"]},
    },
}

STEPS = ("textures", "model", "icon", "gui")

# Lit display: emissive pixels brighter than this (0-255) show the reading over the base colour;
# the lit rvmat's emmisive[] strength
DISPLAY_LIT_THRESHOLD = 30
DISPLAY_GLOW = 5

STAGE = """class Stage{n} {{
    texture = "{tex}";
    uvSource = "tex";
    class uvTransform {{
        aside[] = {{1, 0, 0}};
        up[] = {{0, 1, 0}};
        dir[] = {{0, 0, 1}};
        pos[] = {{0, 0, 0}};
    }};
}};
"""


def pbo_path(component, *parts):
    return "\\".join(["z", "m3trs", "addons", component, *parts])


def to_paa(src, dst):
    subprocess.run([IMAGE_TO_PAA, src, dst], check=True, capture_output=True, timeout=300)
    if not os.path.isfile(dst) or os.path.getsize(dst) < 100:
        raise RuntimeError(f"PAA conversion failed: {src}")
    print(os.path.relpath(dst, ROOT), round(os.path.getsize(dst) / 1e6, 2), "MB")


def load_rgb(name):
    return np.asarray(Image.open(os.path.join(ASSETS, "textures", name)).convert("RGB"), np.uint8)


def build_textures(name, src, data, tmp):
    co, nor, mr = (load_rgb(f"{src}_{kind}.png") for kind in ("baseColor", "normal", "metallicRoughness"))
    if co.shape[0] > MAX_TEXTURE_SIZE:
        size = (MAX_TEXTURE_SIZE, MAX_TEXTURE_SIZE)
        co, nor = (np.asarray(Image.fromarray(i, "RGB").resize(size, Image.LANCZOS)) for i in (co, nor))
    images = {"co": co, "nohq": nor}
    # glTF metallicRoughness packs AO in R, roughness in G and metalness in B.
    small = np.asarray(Image.fromarray(mr, "RGB").resize((1024, 1024), Image.LANCZOS), float) / 255
    gloss, metal, ao = 1 - small[:, :, 1], small[:, :, 2], (small[:, :, 0] * 255).astype(np.uint8)
    spec_level = np.clip((0.08 + 0.35 * metal) * (0.35 + 0.65 * gloss), 0, 1)
    white = np.full(gloss.shape, 255, np.uint8)
    images["smdi"] = np.dstack((white, (spec_level * 255).astype(np.uint8), (gloss * 255).astype(np.uint8)))
    images["as"] = np.dstack((white, ao, white))
    for kind, pixels in images.items():
        png = os.path.join(tmp, f"{name}_{kind}.png")
        Image.fromarray(pixels, "RGB").save(png)
        to_paa(png, os.path.join(data, f"{name}_{kind}.paa"))


def build_rvmat(name, component, data):
    base = pbo_path(component, "data", name)
    stages = [
        f"{base}_nohq.paa",
        "#(argb,8,8,3)color(0.5,0.5,0.5,1,DT)",
        "#(argb,8,8,3)color(0,0,0,0,MC)",
        f"{base}_as.paa",
        f"{base}_smdi.paa",
        "#(ai,32,128,1)fresnel(1.3,0.7)",
        "#(argb,8,8,3)color(0,0,0,1,CO)",
    ]
    text = (
        "ambient[] = {1, 1, 1, 1};\ndiffuse[] = {1, 1, 1, 1};\nforcedDiffuse[] = {0, 0, 0, 0};\n"
        "emmisive[] = {0, 0, 0, 1};\nspecular[] = {1, 1, 1, 1};\n"
        'specularPower = 60;\nPixelShaderID = "Super";\nVertexShaderID = "Super";\n'
    )
    text += "".join(STAGE.format(n=i + 1, tex=t) for i, t in enumerate(stages))
    with open(os.path.join(data, f"{name}.rvmat"), "w", newline="\n") as f:
        f.write(text)


def build_display(name, spec, component, data, tmp):
    # A model's lit display (spec "display"): its part of the source texture ("box", pixels from
    # the top left) cut out at "size", unlit from the base colour and lit with the emissive
    # texture's reading on top, plus a plain and a glowing rvmat. The model's display faces are
    # mapped onto the whole of this small texture (build_models_blender.split_display).
    display = spec["display"]
    images = {}
    for kind in ("baseColor", "emissive"):
        image = Image.open(os.path.join(ASSETS, "textures", f"{display['source']}_{kind}.png")).convert("RGB")
        images[kind] = np.asarray(image.crop(display["box"]).resize(display["size"], Image.LANCZOS), np.uint8)
    lit = np.where(images["emissive"].max(axis=2, keepdims=True) > DISPLAY_LIT_THRESHOLD, images["emissive"], images["baseColor"])
    for suffix, pixels in (("", images["baseColor"]), ("_lit", lit)):
        texture = f"{name}_display{suffix}"
        png = os.path.join(tmp, f"{texture}_co.png")
        Image.fromarray(pixels, "RGB").save(png)
        to_paa(png, os.path.join(data, f"{texture}_co.paa"))
        glow = DISPLAY_GLOW if suffix else 0
        text = (
            "ambient[] = {1, 1, 1, 1};\ndiffuse[] = {1, 1, 1, 1};\nforcedDiffuse[] = {0, 0, 0, 0};\n"
            f"emmisive[] = {{{glow}, {glow}, {glow}, 1}};\nspecular[] = {{0.2, 0.2, 0.2, 1}};\n"
            'specularPower = 40;\nPixelShaderID = "Normal";\nVertexShaderID = "Basic";\n'
        )
        with open(os.path.join(data, f"{texture}.rvmat"), "w", newline="\n") as f:
            f.write(text)


def display_job(name, spec):
    # The display's source material, its box in Blender UVs (origin bottom left) and its
    # unlit texture/rvmat pair, for build_models_blender.py
    display = spec["display"]
    x0, y0, x1, y1 = display["box"]
    width, height = Image.open(os.path.join(ASSETS, "textures", f"{display['source']}_baseColor.png")).size
    component = spec["component"]
    return {
        "material": display["material"],
        "selection": display["selection"],
        "uv_box": [x0 / width, 1 - y1 / height, x1 / width, 1 - y0 / height],
        "pair": [
            pbo_path(component, "data", f"{name}_display_co.paa"),
            pbo_path(component, "data", f"{name}_display.rvmat"),
        ],
    }


def run_blender(name, spec, data, steps, tmp):
    job = dict(spec)
    job["entities"] = os.path.join(ASSETS, "entities")
    job["output"] = os.path.join(data, f"{name}.p3d") if "model" in steps else ""
    job["icon"] = os.path.join(tmp, f"{name}_icon.png") if "icon" in steps and spec.get("icon", True) else ""
    # The radio window is built by run_gui; the spec's "gui" entry isn't a path for Blender here
    job["gui"] = ""
    if "display" in spec:
        job["display"] = display_job(name, spec)
    job["materials"] = {}
    for source, texture_set in spec["materials"].items():
        component = TEXTURE_SETS[texture_set][0]
        job["materials"][source] = [
            pbo_path(component, "data", f"{texture_set}_co.paa"),
            pbo_path(component, "data", f"{texture_set}.rvmat"),
        ]
    script = os.path.join(ROOT, "tools", "build_models_blender.py")
    result = subprocess.run(
        [BLENDER, "--background", "--python-exit-code", "1", "--python", script, "--", json.dumps(job)],
        capture_output=True, text=True, timeout=600,
    )
    log = [line for line in result.stdout.splitlines() if line.startswith("M3TRS ")]
    print("\n".join(log))
    expected = [path for path in (job["output"], job["icon"]) if path]
    if result.returncode != 0 or not all(os.path.isfile(path) for path in expected):
        print(result.stdout[-4000:], result.stderr[-4000:])
        raise RuntimeError(f"Blender step failed: {name}")
    if job["icon"]:
        build_icon(name, job["icon"], data, tmp)


def run_gui(name, spec, data, tmp):
    gui = spec["gui"]
    knobs = gui["knobs"]
    if isinstance(knobs, str):
        # Another model's knobs (same radio in a different view)
        knobs = {k: v for k, v in MODELS[knobs]["gui"]["knobs"].items() if not v.get("hidden")}
    keys = gui.get("keys", {})
    if isinstance(keys, str):
        keys = MODELS[keys]["gui"]["keys"]
    job = dict(spec, parts=gui["parts"], gui_view=gui["view"], gui_knobs=knobs, gui_keys=keys, gui_size=gui.get("size", 1024),
               gui_knob_axis=gui.get("knob_axis", [0, 0, 1]), gui_light=gui.get("light"),
               gui_regions={**{knob: knob_spec["objects"] for knob, knob_spec in knobs.items()}, **gui.get("buttons", {})})
    job["entities"] = os.path.join(ASSETS, "entities")
    job["output"] = job["icon"] = ""
    job["gui"] = os.path.join(tmp, f"{name}_gui.png")
    job["materials"] = {}
    script = os.path.join(ROOT, "tools", "build_models_blender.py")
    result = subprocess.run(
        [BLENDER, "--background", "--python-exit-code", "1", "--python", script, "--", json.dumps(job)],
        capture_output=True, text=True, timeout=600,
    )
    if result.returncode != 0 or not os.path.isfile(job["gui"]):
        print(result.stdout[-4000:], result.stderr[-4000:])
        raise RuntimeError(f"Blender GUI render failed: {name}")
    with open(os.path.join(tmp, f"{name}_gui.json")) as f:
        regions = json.load(f)
    with open(os.path.join(tmp, f"{name}_gui_shifts.json")) as f:
        shifts = json.load(f)
    image = Image.open(job["gui"]).convert("RGBA")
    regions["display"] = find_display(image)
    blank_display(image, regions["display"])
    image.save(job["gui"])
    ui = os.path.join(data, "ui")
    os.makedirs(ui, exist_ok=True)
    to_paa(job["gui"], os.path.join(ui, f"{name}_gui_ca.paa"))
    prefix = gui.get("prefix", "GUI")
    # Knob pictures: each frame cut to the knob's region, which is where the dialog draws it.
    # Overlapping regions would let one knob's picture cover another knob.
    for a, b in itertools.combinations(knobs, 2):
        (ax, ay, aw, ah), (bx, by, bw, bh) = regions[a], regions[b]
        if ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah:
            raise RuntimeError(f"Knob regions overlap: {a}, {b}")
    knob_dir = os.path.join(ui, gui.get("knob_dir", "knobs"))
    os.makedirs(knob_dir, exist_ok=True)
    for knob, knob_spec in knobs.items():
        x, y, w, h = regions[knob]
        # Frames of a region reaching past the picture were rendered shifted by that much
        dx, dy = shifts[knob]
        box = (round((x - dx) * image.width), round((y - dy) * image.height), round((x - dx + w) * image.width), round((y - dy + h) * image.height))
        for index in range(len(knob_spec.get("angles") or knob_spec["offsets"])):
            frame = Image.open(os.path.join(tmp, f"{name}_gui_{knob}_{index}.png")).convert("RGBA")
            png = os.path.join(tmp, f"{knob}_{index}_ca.png")
            frame.crop(box).resize(tuple(knob_spec.get("frame_size", (128, 128))), Image.LANCZOS).save(png)
            to_paa(png, os.path.join(knob_dir, f"{knob}_{index}_ca.paa"))
        if knob_spec.get("hidden"):
            regions[f"{knob}_visible"] = visible_region(knob, regions[knob], shifts[knob], name, tmp)
    lines = [
        "// Generated by tools/build_models.py (gui step) from the GUI render. Don't edit by hand.",
        "// Regions are fractions of the GUI image width (X, W) and height (Y, H); X, Y is the top left.",
    ]
    keys = {region[4:]: values for region, values in regions.items() if region.startswith("key_")}
    for region, values in sorted(regions.items()):
        if region.startswith("key_"):
            continue
        for axis, value in zip("XYWH", values):
            lines.append(f"#define {prefix}_{region.upper()}_{axis} {value}")
        if "offsets" in knobs.get(region, {}):
            lines.append(f"#define {prefix}_{region.upper()}_FRAMES {len(knobs[region]['offsets'])}")
    if keys:
        # The dialog's key area covers only the keypad (around all keys), so it never lies over
        # a knob's button; the keys are fractions of that area.
        x0 = min(v[0] for v in keys.values())
        y0 = min(v[1] for v in keys.values())
        x1 = max(v[0] + v[2] for v in keys.values())
        y1 = max(v[1] + v[3] for v in keys.values())
        for axis, value in zip("XYWH", (x0, y0, x1 - x0, y1 - y0)):
            lines.append(f"#define {prefix}_KEYPAD_{axis} {round(value, 4)}")
        lines.append("// Keys: {name, X, Y, W, H}, fractions of the keypad region")
        relative = {key: [round((x - x0) / (x1 - x0), 4), round((y - y0) / (y1 - y0), 4), round(w / (x1 - x0), 4), round(h / (y1 - y0), 4)]
                    for key, (x, y, w, h) in keys.items()}
        lines.append(f"#define {prefix}_KEYS {{" + ", ".join(
            "{" + ", ".join([f'"{key}"'] + [str(v) for v in values]) + "}" for key, values in sorted(relative.items())) + "}")
    with open(os.path.join(os.path.dirname(data), gui.get("layout", "gui_layout.hpp")), "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("gui regions", regions)


def visible_region(knob, region, shift, name, tmp):
    # Where a hidden part shows at its first position, from its mask render (the rest of the
    # radio as holdout), for the dialog's click area. Only rows mostly covered count, then the
    # columns mostly covered within them, so a thin protruding bit (the MR3000P battery's side clip) doesn't stretch the area
    # over the keys.
    x, y, w, h = region
    dx, dy = shift
    mask = Image.open(os.path.join(tmp, f"{name}_gui_{knob}_mask.png")).convert("RGBA")
    box = (round((x - dx) * mask.width), round((y - dy) * mask.height), round((x - dx + w) * mask.width), round((y - dy + h) * mask.height))
    alpha = np.asarray(mask.crop(box), float)[:, :, 3] > 128
    rows = alpha.sum(axis=1)
    ys = np.nonzero(rows > rows.max() / 2)[0]
    cols = alpha[ys[0]:ys[-1] + 1].sum(axis=0)
    xs = np.nonzero(cols > cols.max() / 2)[0]
    height, width = alpha.shape
    return [float(round(x + xs[0] / width * w, 4)), float(round(y + ys[0] / height * h, 4)),
            float(round((xs[-1] + 1 - xs[0]) / width * w, 4)), float(round((ys[-1] + 1 - ys[0]) / height * h, 4))]


def blank_display(image, region):
    # Takes the fixed reading baked into the texture off the LCD, so the dialog can draw its own:
    # a morphological closing on brightness (max, then min filter) removes the dark strokes and
    # keeps the light background with its shading. Inside the display region everything is
    # replaced. The MR3000P's top line sits half in the bezel's shadow, just outside the region:
    # there only the text's blue-violet pixels are replaced, so the olive bezel stays sharp.
    size = max(3, round(min(image.size) / 1024 * 25) | 1)
    pad = size // 2
    x, y, w, h = region
    inner = (round(x * image.width), round(y * image.height), round((x + w) * image.width), round((y + h) * image.height))
    box = (inner[0] - pad, inner[1] - pad, inner[2] + pad, inner[3] + pad)
    margin = (box[0] - size, box[1] - size, box[2] + size, box[3] + size)
    closed = image.crop(margin).convert("RGB")
    closed = closed.filter(ImageFilter.MaxFilter(size)).filter(ImageFilter.MinFilter(size)).filter(ImageFilter.GaussianBlur(2))
    closed = np.asarray(closed, float)[size:-size, size:-size]
    pixels = np.asarray(image, float).copy()
    area = pixels[box[1]:box[3], box[0]:box[2]]
    mask = area[:, :, 2] - area[:, :, 0] > 8
    mask[pad:-pad, pad:-pad] = True
    area[:, :, :3][mask] = closed[mask]
    image.paste(Image.fromarray(pixels.astype(np.uint8), "RGBA"))


def find_display(image):
    # The LCD is the largest bright, low-saturation patch of the render that fills its bounding
    # box like a rectangle (thin bright edges and rims don't). Searched on a copy at most 512 px
    # wide; the result is in fractions, so the size doesn't matter.
    if image.width > 512:
        image = image.resize((512, round(image.height * 512 / image.width)), Image.LANCZOS)
    pixels = np.asarray(image, float)
    rgb, alpha = pixels[:, :, :3], pixels[:, :, 3]
    lit = (alpha > 0) & (rgb.min(axis=2) > 120) & (rgb.max(axis=2) - rgb.min(axis=2) < 60)
    height, width = lit.shape
    seen = np.zeros_like(lit)
    best, best_area = None, 0
    for y0, x0 in zip(*np.nonzero(lit)):
        if seen[y0, x0]:
            continue
        # Flood fill one connected patch
        stack, cells = [(y0, x0)], []
        seen[y0, x0] = True
        while stack:
            y, x = stack.pop()
            cells.append((y, x))
            for ny, nx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= ny < height and 0 <= nx < width and lit[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    stack.append((ny, nx))
        ys, xs = zip(*cells)
        box = (min(xs), min(ys), max(xs) + 1, max(ys) + 1)
        fill = len(cells) / ((box[2] - box[0]) * (box[3] - box[1]))
        if fill > 0.4 and len(cells) > best_area:
            best, best_area = box, len(cells)
    left, top, right, bottom = best
    return [float(round(left / width, 4)), float(round(top / height, 4)), float(round((right - left) / width, 4)), float(round((bottom - top) / height, 4))]


def build_icon(name, render, data, tmp):
    # Crop to the rendered object, pad to a square and scale to the inventory picture size.
    image = Image.open(render).convert("RGBA")
    image = image.crop(image.getchannel("A").getbbox())
    side = max(image.size)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    square.paste(image, ((side - image.width) // 2, (side - image.height) // 2))
    png = os.path.join(tmp, f"{name}_ca.png")
    square.resize((256, 256), Image.LANCZOS).save(png)
    ui = os.path.join(data, "ui")
    os.makedirs(ui, exist_ok=True)
    to_paa(png, os.path.join(ui, f"{name}_ca.paa"))


def main(names, steps):
    for name in names or MODELS:
        spec = MODELS[name]
        component = spec["component"]
        data = os.path.join(ROOT, "addons", component, "data")
        os.makedirs(data, exist_ok=True)
        if spec.get("gui_only"):
            if "gui" in steps:
                with tempfile.TemporaryDirectory() as tmp:
                    run_gui(f"m3trs_{name}", spec, data, tmp)
            continue
        owned = sorted({s for s in spec["materials"].values() if TEXTURE_SETS[s][0] == component})
        with tempfile.TemporaryDirectory() as tmp:
            if "textures" in steps:
                for texture_set in owned:
                    build_textures(texture_set, TEXTURE_SETS[texture_set][1], data, tmp)
                    build_rvmat(texture_set, component, data)
                if "display" in spec:
                    build_display(f"m3trs_{name}", spec, component, data, tmp)
            if "model" in steps or "icon" in steps:
                run_blender(f"m3trs_{name}", spec, data, steps, tmp)
            if "gui" in steps and "gui" in spec:
                run_gui(f"m3trs_{name}", spec, data, tmp)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Build the in-game models from assets/.")
    parser.add_argument("models", nargs="*", help="models to build (default: all): " + ", ".join(MODELS))
    parser.add_argument("--only", default=",".join(STEPS), help="comma-separated steps: " + ", ".join(STEPS))
    args = parser.parse_args()
    steps = args.only.split(",")
    if not set(steps) <= set(STEPS):
        parser.error(f"unknown step in --only: {args.only}")
    if not set(args.models) <= set(MODELS):
        parser.error(f"unknown model, choose from: {', '.join(MODELS)}")
    main(args.models, steps)
