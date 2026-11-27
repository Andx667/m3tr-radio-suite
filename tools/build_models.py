"""Build the in-game models from the Blender sources in assets/.

Run from the repository root:

    python tools/build_models.py [model ...]

For each model it writes into addons/<component>/data/:
- <name>_co/_nohq/_smdi/_as.paa from the PBR textures in assets/textures
- <name>.rvmat (Super shader)
- <name>.p3d (MLOD, built by tools/build_models_blender.py inside Blender)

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

# Offsets are in metres, Blender axes (front +Y, up +Z), relative to the first part's origin.
# They were measured from the source entities: the battery slides into the body shell, the
# antenna sits on the TNC connector at the top left (seen from the front).
MODELS = {
    "mr3000p": {
        "component": "mr3000p",
        "texture": "HandheltRadio",
        "mass": 1.0,
        "parts": [
            ["mr3000p_body", [0, 0, 0]],
            ["mr3000p_battery", [-0.0033, -0.0004, 0]],
            ["mr3000p_antenna_short", [-0.0353, -0.0081, 0.1848]],
        ],
        # Simple boxes for shadow, geometry and fire geometry: [min xyz, max xyz]
        "hull": [[-0.0516, -0.0218, 0.0], [0.0516, 0.0218, 0.1865]],
        "antenna": [[-0.0453, -0.0181, 0.1848], [-0.0253, 0.0019, 0.6043]],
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


def build_textures(name, spec, data, tmp):
    src = spec["texture"]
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


def build_rvmat(name, spec, data):
    base = pbo_path(spec["component"], "data", name)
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
    job["texture_path"] = pbo_path(spec["component"], "data", f"{name}_co.paa")
    job["material_path"] = pbo_path(spec["component"], "data", f"{name}.rvmat")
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
        data = os.path.join(ROOT, "addons", spec["component"], "data")
        os.makedirs(data, exist_ok=True)
        model = f"trs_{name}"
        with tempfile.TemporaryDirectory() as tmp:
            build_textures(model, spec, data, tmp)
        build_rvmat(model, spec, data)
        build_p3d(model, spec, data)


if __name__ == "__main__":
    main(sys.argv[1:])
