"""Build the in-game models from the Blender sources in assets/.

Run from the repository root:

    python tools/build_models.py [model ...]

For each model it writes into addons/<component>/data/:
- <set>_co/_nohq/_smdi/_as.paa and <set>.rvmat for each texture set the component owns,
  from the PBR textures in assets/textures
- trs_<model>.p3d (MLOD, built by tools/build_models_blender.py inside Blender)

Needs Pillow and numpy, Arma 3 Tools (ImageToPAA) and Blender with the
"Arma 3 Object Builder" extension enabled. Set A3_TOOLS or BLENDER if they
are not in their default locations.
"""

import json
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
A3_TOOLS = os.environ.get("A3_TOOLS", r"E:\SteamLibrary\steamapps\common\Arma 3 Tools")
IMAGE_TO_PAA = os.path.join(A3_TOOLS, "ImageToPAA", "ImageToPAA.exe")
BLENDER = os.environ.get("BLENDER", r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe")

# Texture set name -> (owning component, source texture prefix in assets/textures).
# A set is built with its owning component; other models can still use it.
TEXTURE_SETS = {
    "trs_mr3000p": ("mr3000p", "HandheltRadio"),
    "trs_m3tr_body": ("m3tr", "Corpus_high"),
    "trs_m3tr_panel": ("m3tr", "Radio_2"),
}

# parts: [entity, offset xyz, optional rotation about Z in degrees]. Offsets are in metres,
# Blender axes (front +Y, up +Z), applied after the rotation. They were measured from the
# source entities because the split put every entity's origin at its own bottom centre.
# materials: source material name -> texture set.
# Boxes for shadow, geometry and fire geometry are [min xyz, max xyz]. The antenna box is
# only used for the shadow.
MODELS = {
    "mr3000p": {
        "component": "mr3000p",
        "materials": {"HandheltRadio": "trs_mr3000p"},
        "mass": 1.0,
        # The battery slides into the body shell, the antenna sits on the TNC connector at
        # the top left (seen from the front).
        "parts": [
            ["mr3000p_body", [0, 0, 0]],
            ["mr3000p_battery", [-0.0033, -0.0004, 0]],
            ["mr3000p_antenna_short", [-0.0353, -0.0081, 0.1848]],
        ],
        "hull": [[[-0.0516, -0.0218, 0.0], [0.0516, 0.0218, 0.1865]]],
        "antenna": [[-0.0453, -0.0181, 0.1848], [-0.0253, 0.0019, 0.6043]],
    },
    "m3tr": {
        "component": "m3tr",
        "materials": {
            "Corpus_high": "trs_m3tr_body",
            "Radio_2": "trs_m3tr_panel",
            "Radio_2_ON": "trs_m3tr_panel",
            "HandheltRadio": "trs_mr3000p",
        },
        "mass": 6.0,
        # The radio stands on the battery. The antenna file holds the whip and a capped
        # connector 40 mm apart; they go on the two connectors at the -X end of the top
        # panel (whip on the small one, cap on the large toothed one).
        "parts": [
            ["m3tr_battery", [0, 0, 0]],
            ["m3tr_radio", [0, 0, 0.1249]],
            ["m3tr_antenna_whip", [-0.1361, 0.0187, 0.45], -96.9],
        ],
        "hull": [
            [[-0.1744, -0.0716, 0.0], [0.1744, 0.0716, 0.1249]],
            [[-0.1761, -0.0626, 0.1249], [0.1761, 0.0626, 0.4988]],
        ],
        "antenna": [[-0.1555, -0.0162, 0.4559], [-0.1305, 0.0088, 1.1955]],
    },
}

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
    return "\\".join(["z", "trs", "addons", component, *parts])


def to_paa(src, dst):
    subprocess.run([IMAGE_TO_PAA, src, dst], check=True, capture_output=True, timeout=300)
    if not os.path.isfile(dst) or os.path.getsize(dst) < 100:
        raise RuntimeError(f"PAA conversion failed: {src}")
    print(os.path.relpath(dst, ROOT), round(os.path.getsize(dst) / 1e6, 2), "MB")


def load_rgb(name):
    return np.asarray(Image.open(os.path.join(ASSETS, "textures", name)).convert("RGB"), np.uint8)


def build_textures(name, src, data, tmp):
    co, nor, mr = (load_rgb(f"{src}_{kind}.png") for kind in ("baseColor", "normal", "metallicRoughness"))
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


def build_p3d(name, spec, data):
    job = dict(spec)
    job["entities"] = os.path.join(ASSETS, "entities")
    job["output"] = os.path.join(data, f"{name}.p3d")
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
    log = [line for line in result.stdout.splitlines() if line.startswith("TRS ")]
    print("\n".join(log))
    if result.returncode != 0 or not os.path.isfile(job["output"]):
        print(result.stdout[-4000:], result.stderr[-4000:])
        raise RuntimeError(f"P3D export failed: {name}")


def main(names):
    for name in names or MODELS:
        spec = MODELS[name]
        component = spec["component"]
        data = os.path.join(ROOT, "addons", component, "data")
        os.makedirs(data, exist_ok=True)
        owned = sorted({s for s in spec["materials"].values() if TEXTURE_SETS[s][0] == component})
        with tempfile.TemporaryDirectory() as tmp:
            for texture_set in owned:
                build_textures(texture_set, TEXTURE_SETS[texture_set][1], data, tmp)
        for texture_set in owned:
            build_rvmat(texture_set, component, data)
        build_p3d(f"trs_{name}", spec, data)


if __name__ == "__main__":
    main(sys.argv[1:])
