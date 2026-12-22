# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

<!-- TEMPLATE: `hemtt publish` looks up the entry whose heading exactly
matches the current project version (see .hemtt/project.toml's
[version] / addons/main/script_version.hpp) -- so before publishing,
rename "[Unreleased]" below to "[X.Y.Z] - YYYY-MM-DD" matching that
version, and start a fresh empty [Unreleased] section above it. -->

## [Unreleased]

## [2.0.1] - 2026-12-22

### Fixed

* Common - Fix batteries in multiplayer: an empty radio can be switched off again, other players hear a radio right after a battery swap or mounting instead of up to 5 s later, the battery, antenna and GPS buttons work under Zeus remote control, and a shared manpack's battery can no longer come back after its holder took it out (#83) by Andx

## [2.0.0] - 2026-12-10

### Added

* M3TR - Add the M3TR Radio Station (Empty), `m3trs_m3tr_station_empty`: an empty vehicle mount to put your own radio in (#79) by Andx

### Changed

* M3TR - Change the M3TR Radio Station so players can take its radio out and mount their own; the model shows the radio only while one is mounted (#79) by Andx

### Removed

* M3TR - Remove the old manpack classname `ACRE_M3TRS_M3TR`, deprecated since 1.0.0: use `ACRE_M3TRS_MR3000U` (#80) by Andx

### Fixed

* Common - Fix vehicle racks and the radio station not having the vehicle antenna: ACRE2 never attached it, so a mounted radio used its own antenna (#76) by Andx

## [1.2.0] - 2026-12-06

### Added

* Compat - Add connecting all radios to the SATCOM antennas of "[AZM-9GU] Satcom for ACRE2" and "CTB ACRE UHF SATCOM Antenna" (#73) by Andx

### Fixed

* M3TR - Fix the MR3000U and MR3000H reaching much less far than ACRE2's AN/PRC-117F: the M3TR antenna now has the range of the 117F's whip (#72) by Andx

## [1.1.0] - 2026-12-05

### Added

* MR3000P, M3TR - Add a boot with a loading screen when a radio is switched on, timed like ACRE2's AN/PRC-152: it works after 3 seconds (#65) by Andx

### Fixed

* MR3000P, M3TR - Fix the lighting of the radio windows: all are now lit alike from the front and above, so the MR3000P's front is no longer dark and the M3TR's shadows no longer point up (#67) by Andx
* MR3000P, M3TR - Fix the ACE arsenal showing "?" for the radios' frequency range and transmit power, no effective range, and "No" for the external speaker (#68) by Andx
* MR3000P, M3TR - Fix channel names set by missions (ACRE2's `acre_api_fnc_setPresetChannelField` or Name Channels module) not showing on the radio screens and in ACRE2's radio list, channel switch hint and interaction menu (#69) by Andx
* MR3000P, M3TR - Fix a script error and a dropped transmission when two radios reach a receiver at exactly the same signal strength (#70) by Andx

## [1.0.0] - 2026-11-29

### Added

* MR3000P, M3TR - Add a loudspeaker mode on the AUDIO menu page, so everyone nearby hears the radio (#48) by Andx
* M3TR - Add the MR3000H, the HF/VHF version of the manpack (1.5 to 108 MHz) (#50) by Andx
* M3TR - Add a lit display to the radio station while its radio is on (#49) by Andx
* MR3000P, M3TR - Add a GPS menu page and the M3TR GPS Antenna for the manpacks' GPS socket (#51) by Andx
* MR3000P, M3TR - Add clickable antenna connectors and GPS socket to the radio windows, so antennas are swapped without ACE3 (#52) by Andx
* MR3000P, M3TR - Add pictures of the connected antenna (and the manpacks' GPS antenna) to the radio windows (#55) by Andx
* M3TR - Add the RX position of the mode switch: the radio receives but doesn't transmit (#60) by Andx
* MR3000P, M3TR - Add the grid of the station last heard to the LINK menu page, from its radio's GPS position report (#57) by Andx

### Changed

* MR3000P - Change the lower end of the frequency band to 25 MHz, like the real radio (#47) by Andx
* M3TR - Change the manpack's name to MR3000U (VHF/UHF, now 25 to 512 MHz) and its transmit power to 10 W, like the real radio (#50) by Andx

### Deprecated

* M3TR - Deprecate the classname `ACRE_M3TRS_M3TR`: it still works and gives MR3000Us; use `ACRE_M3TRS_MR3000U` (#50) by Andx

### Fixed

* M3TR - Fix the vehicle window (racks, radio station) looking dim and grey, and its amplifier's UHF/VHF/POWER connectors missing (#54) by Andx
* MR3000P, M3TR - Fix channels with a changed frequency or tone, and racked radios, suddenly losing their frequency (0.000 MHz) and power during a mission (#61) by Andx

## [0.10.0] - 2026-11-28

### Added

* MR3000P, M3TR - Add support for ACRE2's ground spike antenna (VHF30108) (#39) by Andx

## [0.9.0] - 2026-11-28

First published release. Version 0.1.0 was never released; its changes are included here.

### Added

* MR3000P - Add the MR3000P handheld radio as a placeable object in Eden and Zeus (#3) by Andx
* M3TR - Add the M3TR manpack radio as a placeable object in Eden and Zeus (#4) by Andx
* MR3000P, M3TR - Add the radios, their batteries and antennas as inventory items (#6) by Andx
* MR3000P - Add ACRE2 radio functionality: presets, channels, volume, power and a radio window (#7) by Andx
* M3TR - Add ACRE2 radio functionality: same channels as the MR3000P, 20 W, power switch and a radio window (#8) by Andx
* MR3000P, M3TR - Add turning knobs to the radio windows (#9) by Andx
* MR3000P, M3TR - Add a vehicle rack for both radios: the M3TR at 50 W with its own vehicle mount window, the MR3000P at 10 W (#10) by Andx
* MR3000P, M3TR - Add swappable antennas through ACE3 interaction; radios without an antenna only work at very short range (#11) by Andx
* MR3000P, M3TR - Add optional batteries that drain while the radio is on, with battery life settings and swapping through ACE3 interaction (#13) by Andx
* M3TR - Add the M3TR Radio Station, a placeable M3TR in its vehicle mount that anyone next to it can use (#15) by Andx
* MR3000P, M3TR - Add displays like the real radios' (RX/TX, battery, signal, power) and clickable keys; up and down change the channel (#20) by Andx
* MR3000P, M3TR - Add radio menus: channel select, frequency entry for the current channel, and battery, antenna and link status pages (#22) by Andx
* MR3000P, M3TR - Add a CTCSS tone setting to the radio menu, to talk to ACRE2's own radios (#23) by Andx
* MR3000P, M3TR - Add battery swapping in the radio window, also without ACE3: on the MR3000P click the battery to take it out and the empty slot to put in the fullest spare, with the battery sliding off and on (also from ACE3); on the M3TR a panel button swaps to the fullest spare (#25) by Andx
* MR3000P, M3TR - Add battery charging in vehicle racks, with a charge time setting (#26) by Andx
* Main - Add the mod's logo and launcher picture (#21) by Andx
* MR3000P, M3TR - Add a German translation (#32) by Andx
* Accessories - Add a radio handset, speaker microphone, headset and headset stand as props for Eden and Zeus (#34) by Andx

### Changed

* Change the license from MIT to GPL-3.0, like ACRE2 (#14) by Andx
* Main - Change the mod's name to M3TR Radio Suite: the prefix is now `m3trs`, so all classnames, functions, events and settings change (e.g. `ACRE_TRS_MR3000P` is now `ACRE_M3TRS_MR3000P`) (#19) by Andx

### Fixed

* MR3000P - Fix the battery being narrower than the radio: it now fills the full width below the front, like the real radio (#27) by Andx
