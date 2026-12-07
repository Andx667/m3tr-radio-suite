# M3TR Radio Suite

<p align="center">
    <img src="./img/banner.jpg" alt="M3TR Radio Suite">
</p>

<p align="center">
    <a href="https://github.com/Andx667/m3tr-radio-suite/issues">
        <img src="https://img.shields.io/github/issues-raw/Andx667/m3tr-radio-suite.svg?style=flat-square&label=Issues" alt="M3TR Radio Suite Issues">
    </a>
    <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3847288712">
        <img src="https://img.shields.io/steam/downloads/3847288712.svg?style=flat-square&label=Downloads" alt="M3TR Radio Suite Downloads">
    </a>
    <a href="https://github.com/Andx667/m3tr-radio-suite/blob/main/LICENSE">
        <img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=flat-square" alt="M3TR Radio Suite License">
    </a>
    <br>
    <img src="https://img.shields.io/github/actions/workflow/status/Andx667/m3tr-radio-suite/check.yml?style=flat-square&label=Check" alt="Check">
    <img src="https://img.shields.io/github/actions/workflow/status/Andx667/m3tr-radio-suite/validate.yml?style=flat-square&label=Validate" alt="Validate">
</p>

__Requires__ [CBA_A3](https://github.com/CBATeam/CBA_A3) and [ACRE2](https://github.com/IDI-Systems/acre2). [ACE3](https://github.com/acemod/ACE3) is optional: it adds picking a specific antenna or battery and ACRE2's rack interaction.

__M3TR Radio Suite__ (M3TRS) is an ACRE2 radio suite built around the M3TR family of military radios: the MR3000P handheld and the MR3000U and MR3000H manpacks, which also mount in vehicles and as a radio station.

The project is entirely __open-source__ and any contributions are welcome.

Radio Matrix: <https://radio.andx.eu>  
Documentation: <https://andx667.github.io/m3tr-radio-suite/>  
Steam Workshop: <https://steamcommunity.com/sharedfiles/filedetails/?id=3847288712>  
Discord: <https://discord.gg/ag4v6kxYAa>  

## Features

- MR3000P handheld and MR3000U / MR3000H manpack radios (VHF/UHF and HF/VHF) of the R&S M3TR family for ACRE2, with radio windows like the real radios': turning knobs, clickable keys and a working display
- Radio menus: channel select, frequency and CTCSS tone per channel (to talk to ACRE2's own radios), headset or loudspeaker, battery, antenna, GPS position and link status
- GPS built into the MR3000P, and a GPS antenna for the manpacks; the LINK page shows the grid of the station last heard
- Receive-only (RX) position on the manpacks' mode switch
- Vehicle racks for all radios (manpacks at 50 W in their vehicle mount, MR3000P at 10 W) and a placeable M3TR radio station
- Swappable antennas that change the radio's range, swapped in the radio window or with ACE3
- Optional batteries that drain while the radio is on, swapped in the radio window or with ACE3, and charged in vehicle racks
- Inventory items and placeable props for Eden and Zeus

See the [documentation](https://andx667.github.io/m3tr-radio-suite/) for how to use the radios, settings and mission setup.

## Contributing

For new contributors, see the [Contributing Setup & Guidelines](./.github/CONTRIBUTING.md).

## Credits

Radio, antenna, battery and accessory models: [R&S Military radio](https://sketchfab.com/3d-models/rs-military-radio-e47a8919a7ae432eb91cc744a287e9f8) by ~D-Try~, licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). See [assets/README.md](./assets/README.md).

## License

M3TR Radio Suite is licensed under the [GNU General Public License v3.0](./LICENSE), like ACRE2. The models and textures are based on assets licensed CC BY 4.0, see [Credits](#credits).
