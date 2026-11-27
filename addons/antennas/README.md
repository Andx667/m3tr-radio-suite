# trs_antennas

Swapping radio antennas in game. The antenna logic itself (components, radio state, range without an antenna) is in `trs_common`; this addon is the player side, built on the ACE3 interaction menu.

It needs ACE3 and is loaded only when ACE3 is (`skipWhenMissingDependencies`). Without ACE3, radios keep their own antenna and everything else works.

## How it works

- `XEH_postInit` adds *Radio Antennas* to the self interaction's *Equipment* menu (`ace_interact_menu_fnc_addActionToClass` on `CAManBase`).
- `fnc_getCarriedRadios`: the TRS radios in the player's inventory (from `acre_api_fnc_getCurrentRadioList`, limited to items the player carries; racked radios use the rack's antenna, so they're left out).
- `fnc_radioActions`: one entry per radio, named with its ACRE2 unique ID number so two of the same radio can be told apart.
- `fnc_antennaActions`: per radio, *Remove* for the fitted antenna and *Attach* / *Swap to* for each kind of TRS antenna (`trs_isAntenna` in `CfgAcreComponents`) the player carries. The work is done by `trs_common_fnc_removeAntenna` and `trs_common_fnc_attachAntenna`.
