# Source assets

Blender sources for the radios, antennas, batteries and accessories. These files are not packed into the mod; addons build their P3Ds and PAAs from them.

## Origin and license

Everything here comes from [R&S Military radio](https://sketchfab.com/3d-models/rs-military-radio-e47a8919a7ae432eb91cc744a287e9f8) by **~D-Try~**, licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Credit the author wherever the mod is published (README, Workshop page, docs).

The model depicts two Rohde & Schwarz radios:

- **MR3000P**: handheld radio (its front panel label reads MR3000P)
- **M3TR**: the larger manpack/vehicle transceiver, plus its shock-mounted vehicle installation with an amplifier/filter unit

## Layout

```
assets/
  textures/   original PBR textures from the download, unchanged (baseColor, normal,
              metallicRoughness, emissive; 2048² or 4096²)
  entities/   one .blend per entity; materials link ../textures relatively, nothing is packed
```

Both folders are stored with Git LFS (`git lfs install` before cloning).

## Conventions

- Real-world scale in metres, object scale applied (all objects at scale 1).
- Origin at the bottom centre of the entity, resting on Z = 0.
- Front faces **+Y**, which is Arma's forward axis with Arma 3 Object Builder. In Blender, look at the front with *Back* view (Ctrl+Numpad 1).
- Each entity file has one scene and one collection named `m3trs_<entity>`, holding an empty `m3trs_<entity>` that all parts are parented to.
- Parts keep their original object names (for example `HandheltRadio.010_low.004_HandheltRadio`), so knobs and switches can be traced back to the download and animated later.

## Entities

| File | What it is | Parts | Faces | Size W×D×H (m) | Source objects |
|---|---|---|---|---|---|
| `mr3000p_body.blend` | MR3000P handheld without battery and antenna | 23 | 7,461 | 0.103 × 0.044 × 0.186 | upright `HandheltRadio*_low.004` copy, minus the parts below |
| `mr3000p_battery.blend` | MR3000P battery pack (bottom section of the handheld) | 2 | 362 | 0.094 × 0.041 × 0.062 | `HandheltRadio_low.004`, `HandheltRadio.023_low.004`; the pack below z 0.0335 widened to the body shell's width plus 0.6 mm (the source pack is narrower than the shell, the real one fills the width under the green front), with a step up to the unchanged part that slides into the radio |
| `mr3000p_antenna_short.blend` | Short flexible antenna (about 0.42 m) | 1 | 730 | 0.025 × 0.025 × 0.419 | `HandheltRadio.028_low.004` |
| `m3tr_antenna_whip.blend` | Long whip antenna (about 0.75 m). Its origin is where the GPS antenna's and its own shared one, 2 cm beside the whip's foot, so the M3TR model's offset still fits | 1 | 1,888 | 0.035 × 0.035 × 0.740 | `HandheltRadio.026_low.001` (the copy mounted on the M3TR) |
| `gps_antenna.blend` | GPS antenna for the M3TR's GPS socket: dome on a square base with its plug | 4 | 1,176 | 0.037 × 0.037 × 0.042 | `HandheltRadio.030–.033_low.001` (the copy plugged into the M3TR; a loose copy, `_low.004`, lies on the desk) |
| `m3tr_radio.blend` | M3TR transceiver, upright as carried, control panel on top | 48 | 13,438 | 0.352 × 0.125 × 0.374 | `RadioMR300*` copy standing on its battery, without the battery |
| `m3tr_battery.blend` | M3TR battery box | 5 | 318 | 0.349 × 0.144 × 0.125 | loose `RadioMR300.198–.202` |
| `vehicle_mount.blend` | Shock-mounted vehicle tray with amplifier/filter unit; includes the `radio_slot` empty | 46 | 23,504 | 0.607 × 0.493 × 0.351 | `RadioAmpfilter*`, `RadioAmpfilter1*` |
| `handset.blend` | Telephone-style handset with coiled cord | 6 | 4,941 | 0.257 × 0.425 × 0.307 | `Telephone*` |
| `speaker_mic.blend` | Round speaker-microphone with coiled cord | 8 | 5,054 | 0.403 × 0.477 × 0.400 | `HandRadio*` |
| `headset.blend` | Headset with cable | 8 | 6,452 | 0.602 × 0.524 × 0.281 | `Headphone*` |
| `headset_stand.blend` | Headset stand | 1 | 610 | 0.202 × 0.202 × 0.254 | `HeadphoneHolder` |

### Vehicle mount radio slot

`vehicle_mount.blend` has an empty called `radio_slot`. Placing `m3tr_radio` (origin to origin) on it puts the radio in the mount's bay exactly as in the original scene: lying flat, with its control panel flush with the amplifier panel. Use it as the proxy position for the rack model.

### Left out

- The desk (`Table*`).
- Three more copies of the M3TR and a second MR3000P copy. They duplicate the exported ones in other poses.
- `HandheltRadio.029`: a loose part about 1 cm across, lying away from both handheld copies.

## Materials

| Material | Textures | Used by |
|---|---|---|
| `HandheltRadio` / `HandheltRadio_OFF` | `HandheltRadio_*` (2048², with emissive for the display) | MR3000P body, battery, antennas |
| `Corpus_high`, `Radio_2`, `Radio_2_ON` | `Corpus_high_*`, `Radio_2_*` (2048², `Radio_2` with emissive) | M3TR radio, M3TR battery |
| `Ampfilter_First`, `Ampfilter_Second` | `Ampfilter_*` (4096²) | Vehicle mount |
| `Telephone`, `HandRadio`, `Headphones`, `HeadphoneHolder` | matching textures (4096²) | Accessory props (`addons/accessories`) |

The `_ON`/`_OFF` materials are the powered and unpowered display variants. They differ only in emission strength and share the same textures; the base colour shows a blank, unlit display, the emissive texture the lit reading. The in-game models use the base colour only, so their displays look off. The exception is the M3TR radio station: a model's `display` entry in `tools/build_models.py` cuts its display out of the source texture into two small textures, unlit (base colour) and lit (the emissive reading over it), with a plain and a glowing rvmat, and puts the display faces in a `display` named selection with their own UVs, which the game swaps while the radio is on.

## Building the in-game models

`tools/build_models.py` turns these sources into the P3D, PAA and rvmat files in `addons/<component>/data/`. Those generated files are committed, so building the mod doesn't need Blender. Run the script again after changing an entity or a texture:

```sh
python tools/build_models.py                        # all models
python tools/build_models.py mr3000p                # one model
python tools/build_models.py --only icon mr3000p    # some steps: textures, model, icon, gui
```

Requirements:

- Python 3 with Pillow and numpy
- Arma 3 Tools (for `ImageToPAA`); set `A3_TOOLS` if it's not in the default Steam library path in the script
- Blender with the [Arma 3 Object Builder](https://github.com/MrClock8163/Arma3ObjectBuilder) extension installed; set `BLENDER` to `blender.exe` if needed. The script enables the extension itself, so Blender's preferences aren't changed.

What it does for each model in `MODELS`:

1. Textures, for each texture set in `TEXTURE_SETS` that the model's component owns: `baseColor` becomes `_co`, `normal` becomes `_nohq` (both scaled down to 2048² if larger), and `metallicRoughness` (AO, roughness, metalness) becomes a 1024² `_smdi` and `_as`. A model can also use a set owned by another component; the M3TR whip uses `m3trs_mr3000p`.
2. Writes a Super shader rvmat per texture set.
3. Runs `tools/build_models_blender.py` in background Blender. It appends the parts at their offsets and rotations (optionally only some objects of an entity), joins them into one mesh and, for item models, moves it to rest on the ground. It renders the inventory picture with EEVEE from the source PBR materials, maps each source material to its texture set, adds decimated visual LODs 2, 4 and 8 and box shadow/geometry/PhysX/fire LODs, and exports an MLOD P3D. Each part is decimated on its own and keeps at least 100 faces, so small parts don't fall apart; from LOD 4 down, the objects listed in the model's `cylinders` (thin antennas, which decimation would remove) become a simple 8-sided cylinder. LODs under 300 faces are left out, and corners the decimation leaves with a zero normal get their face's normal. Arma casts shadows from the lowest visual LOD and refuses one with too many faces (about 2000), which LOD 8 keeps well below. A model can set its own `lods` (the M3TR radio station, about 37k faces, decimates harder).
4. Crops the rendered picture, scales it to 256² and converts it to `data/ui/m3trs_<model>_ca.paa`.
5. For radios with a `gui` entry: renders the radio window background (1024², without the antenna) to `data/ui/m3trs_<model>_gui_ca.paa` and writes `addons/<component>/gui_layout.hpp`. That header holds the knob regions, the display region, found as the largest lit, low-saturation area of the render, and the keys (`GUI_KEYPAD` around all keys, and `GUI_KEYS` as fractions of it). The fixed reading baked into the display texture is taken off the picture (a closing filter that keeps the LCD's shading), so the dialog can draw its own.
6. Knobs: each knob in `gui.knobs` lists its source objects and one angle per position. The knob objects are kept out of the joined mesh, and for every position the whole radio is rendered again with that knob turned about its vertical axis. The knob's region (covering all its positions) is cut out of each frame to `data/ui/knobs/<knob>_<position>_ca.paa` (128²). Because the rest of the frame is identical to the background, the dialog can draw that rectangle over it; knobs cast no shadow in these renders so nothing changes outside their region, and the script stops if two knob regions overlap. A moving part (the MR3000P battery) has `offsets` (one `[x, y, z]` move in metres per frame) instead of angles, `hidden` to leave it out of the background (the dialog draws or fades it), and `frame_size` for larger frames. Its region may reach past the picture: those frames are rendered with the camera shifted, and `gui_layout.hpp` also gets `<PREFIX>_<PART>_FRAMES` and, for a hidden part, `<PREFIX>_<PART>_VISIBLE` (where it shows at its first position, from a render with the rest of the radio as holdout), the dialog's click area.
7. All windows are lit alike: `light` is the direction to the sun, set to `FRONT_LIGHT` (from the front, above and a little to the left) or, for the M3TR seen from above, the same turned to its panel. Give a new window the same light relative to its front.
8. Options for other windows: `size` (e.g. `[2048, 1024]` for a wide picture), `layout`, `prefix` and `knob_dir` so one addon can hold several windows, `knob_axis` when the radio is turned (the M3TR in its vehicle mount has its knobs pointing forward), and `knobs` naming another model to reuse its knob definitions. `keys` maps a key object (name prefix) to its rows of key names, top to bottom and left to right on screen, or to `"dpad"` for a four-way pad; the object's loose parts that overlap on screen (key body and face) are one key. `keys` can also name another model. `buttons` maps a region name to source objects for other clickable parts that stay in the picture (the M3TR's battery quick change button). `gui_only` entries (like `m3tr_vehicle`) only build a window.

Part offsets are relative to the first part's origin, in Blender axes. HEMTT binarizes the P3D at build time, using `model.cfg` from the addon.

Rebuilding a model always changes its P3D slightly, even when nothing else changed: the exporter writes the box LODs' sharp edges in a different order each run. The geometry is the same, so only rebuild and commit the models you actually changed. `--only icon` re-renders a picture without touching the P3D.

## Promo images

`python tools/promo/build_promo.py [shot ...]` renders the Workshop preview and gallery and the README banner into `img/`. `tools/promo/scene.py` builds a tabletop scene in Blender (Cycles) from the same entities and parts as the models, in a composition modelled on the author's original render: dark background, warm side light, shallow depth of field. `tools/promo/shots.json` holds the scene layout, lights and one camera per shot; shots with a `title` get the mod name drawn on (Bahnschrift). They are renders, not in-game footage, and the Workshop description says so. Two shots are for the game: `mod_logo` (the MR3000P on a transparent background) becomes `img/icon_ca.paa` and `docs/icon.png`, `mod_picture` (the overview at 2048×1024) becomes `img/picture_co.paa`; `mod.cpp` uses them and `.hemtt/project.toml` packs them. Re-run it after model changes that show in the shots.

## Docs pictures

`python tools/build_docs_pictures.py [radio ...]` draws the labelled radio windows for the docs into `docs/images/<radio>_controls.png` and `<radio>_controls_dark.png` (transparent, in the colours of the docs' light and dark theme from `docs/stylesheets/extra.css`; the pages show one each with `#only-light` / `#only-dark`): the window picture with its knob and battery pictures at rest and the LCD's home screen in Arma's `LCD14` font (unpacked from the game's `uifonts_f_data.pbo`; set `ARMA3` to the game folder), with labels after the style of the R&S brochure: a blue heading and a short text at the side and a thin line to the control. The lines' ends come from the generated `gui_layout.hpp`; the labels and where their lines turn are set by hand in the script's `RADIOS`. Re-run it after the `gui` step of `build_models.py`.
