"""Blender half of tools/build_models.py. Not meant to be run directly.

Assembles the source entities into one model, adds the LODs and exports an
MLOD P3D with the Arma 3 Object Builder extension. Takes one JSON argument
after "--" (see build_p3d in build_models.py).
"""

import json
import math
import os
import re
import sys

import addon_utils
import bmesh
import bpy
from mathutils import Matrix

job = json.loads(sys.argv[sys.argv.index("--") + 1])

A3OB = "bl_ext.user_default.Arma3ObjectBuilder"

# Visual LOD resolution -> decimate ratio
VISUAL_LODS = ((1, 1.0), (2, 0.4), (4, 0.12))
LOD_VISUAL, LOD_SHADOW, LOD_GEOMETRY, LOD_PHYSX, LOD_FIRE = "0", "4", "6", "8", "15"


def log(*args):
    print("TRS", *args)


def make_lod(obj, lod, resolution=0, props=()):
    a3 = obj.a3ob_properties_object
    a3.is_a3_lod = True
    a3.lod = lod
    a3.resolution = resolution
    for key, value in props:
        prop = a3.properties.add()
        prop.name, prop.value = key, value
    return obj


def link(name, mesh):
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def boxes(name, extents, mass=0.0):
    bm = bmesh.new()
    for lo, hi in extents:
        verts = [bm.verts.new((x, y, z)) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]
        for face in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
            bm.faces.new([verts[i] for i in face])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    if mass:
        layer = bm.verts.layers.float.new("a3ob_mass")
        for vert in bm.verts:
            vert[layer] = mass / len(bm.verts)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    return link(name, mesh)


def assemble():
    parts = []
    for entity, offset, *rotation in job["parts"]:
        placement = Matrix.Translation(offset) @ Matrix.Rotation(math.radians(rotation[0] if rotation else 0), 4, "Z")
        path = os.path.join(job["entities"], f"{entity}.blend")
        with bpy.data.libraries.load(path, link=False) as (src, dst):
            dst.objects = list(src.objects)
        for obj in dst.objects:
            bpy.context.scene.collection.objects.link(obj)
        bpy.context.view_layer.update()
        for obj in dst.objects:
            if obj.type != "MESH":
                continue
            matrix = placement @ obj.matrix_world
            obj.parent = None
            obj.data = obj.data.copy()
            obj.data.transform(matrix)
            obj.matrix_world.identity()
            parts.append(obj)
        for obj in dst.objects:
            if obj.type != "MESH":
                bpy.data.objects.remove(obj)

    with bpy.context.temp_override(active_object=parts[0], selected_editable_objects=parts):
        bpy.ops.object.join()
    obj = parts[0]
    obj.name = "visual"

    # Replace the source materials with one Arma material per texture/rvmat pair. Several
    # source materials can share a pair (e.g. Radio_2 and Radio_2_ON), so faces are remapped
    # to avoid splitting them into separate sections.
    targets = []
    remap = []
    for slot in obj.material_slots:
        # Appending from several files renames repeated materials to "<name>.001".
        source = re.sub(r"\.\d{3}$", "", slot.material.name) if slot.material else ""
        pair = job["materials"].get(source)
        if pair is None:
            raise RuntimeError(f"No texture set for source material {slot.material}")
        if pair not in targets:
            targets.append(pair)
        remap.append(targets.index(pair))
    indices = [0] * len(obj.data.polygons)
    obj.data.polygons.foreach_get("material_index", indices)
    # clear() resets every face's material index, so the remapped indices are set afterwards.
    obj.data.materials.clear()
    for texture, rvmat in targets:
        material = bpy.data.materials.new(rvmat)
        a3 = material.a3ob_properties_material
        a3.texture_type = "CUSTOM"
        a3.color_raw = texture
        a3.material_path = rvmat
        obj.data.materials.append(material)
    indices = [remap[i] for i in indices]
    obj.data.polygons.foreach_set("material_index", indices)
    log("materials", [(rvmat, indices.count(i)) for i, (_, rvmat) in enumerate(targets)])
    return obj


def main():
    bpy.ops.wm.read_homefile(use_empty=True)
    # Background mode doesn't load user extensions. The extension reads its own preferences
    # while registering, so it has to be added to the (unsaved) preferences too.
    addon_utils.enable(A3OB, default_set=True)
    if not hasattr(bpy.types.Material, "a3ob_properties_material"):
        raise RuntimeError(f"Blender extension {A3OB} (Arma 3 Object Builder) is not installed")

    visual = assemble()
    for resolution, ratio in VISUAL_LODS:
        obj = visual if resolution == 1 else link(f"visual_{resolution}", visual.data.copy())
        if ratio < 1:
            mod = obj.modifiers.new("decimate", "DECIMATE")
            mod.ratio = ratio
        make_lod(obj, LOD_VISUAL, resolution)

    hull = job["hull"]
    make_lod(boxes("shadow", hull + [job["antenna"]]), LOD_SHADOW, 0)
    make_lod(boxes("geometry", hull, job["mass"]), LOD_GEOMETRY, props=(("autocenter", "0"),))
    make_lod(boxes("physx", hull), LOD_PHYSX)
    make_lod(boxes("fire", hull), LOD_FIRE)

    for obj in bpy.context.scene.objects:
        log(obj.name, "lod", obj.a3ob_properties_object.lod, "res", obj.a3ob_properties_object.resolution,
            "faces", len(obj.data.polygons))

    # The exporter switches modes while generating components, which needs an active object.
    bpy.context.view_layer.objects.active = visual
    os.makedirs(os.path.dirname(job["output"]), exist_ok=True)
    result = bpy.ops.a3ob.export_p3d(filepath=job["output"], relative_paths=False, validate_lods=False)
    log("export", result, job["output"])


main()
