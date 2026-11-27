# trs_compat_ace

ACE3 interaction for the radios. Loaded only when ACE3 is (`skipWhenMissingDependencies`); everything else in the mod works without ACE3.

## How it works

- `XEH_postInit` adds *Radio Antennas* to the self interaction's *Equipment* menu (`ace_interact_menu_fnc_addActionToClass` on `CAManBase`).
- `fnc_getCarriedRadios`: the TRS radios in the player's inventory (from `acre_api_fnc_getCurrentRadioList`, limited to items the player carries; racked radios use the rack's antenna, so they're left out).
- `fnc_radioActions`: one entry per radio, named with its ACRE2 unique ID number so two of the same radio can be told apart.
- `fnc_antennaActions`: per radio, *Remove* for the fitted antenna and *Attach* / *Swap to* for each kind of TRS antenna (`trs_isAntenna` in `CfgAcreComponents`) the player carries. The work is done by `trs_common_fnc_removeAntenna` and `trs_common_fnc_attachAntenna`.
