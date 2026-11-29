# m3trs_antennas

Swapping radio antennas in game. The antenna logic itself (components, radio state, range without an antenna) is in `m3trs_common`; this addon is the player side, built on the ACE3 interaction menu.

It needs ACE3 and is loaded only when ACE3 is (`skipWhenMissingDependencies`). Without ACE3, antennas and the GPS antenna are still swapped in the radio windows (`m3trs_common_fnc_onConnector`); the ACE3 entries add picking a particular antenna.

## How it works

- The entries sit in ACRE2's radio menu: self interaction > *Radios* > <radio> > *Antenna: <fitted antenna>*. ACRE2 builds that menu dynamically (`acre_ace_interact_fnc_radioListChildrenActions`) and names each radio's entry after its radio ID, and ACE also shows object actions registered at a matching path. So `fnc_addRadioActions` adds an object action on the player at `["ACE_SelfActions", "ACRE_Interact", <radio ID>]` for each carried M3TRS radio.
- `XEH_postInit` calls it on CBA's `loadout` (inventory changed, e.g. ACRE2 swapped in a radio's ID class) and `unit` (respawn, remote control) player events: no polling.
- Entries are never removed, because ACE has no public function for that. Each is added once per unit and radio, and its condition hides it while the radio isn't carried, e.g. after it was dropped or mounted in a rack.
- A modifier function shows the fitted antenna in the entry's name.
- Radios that take a GPS antenna (`m3trs_gpsAntenna` in their config, the manpacks) get a second entry the same way, *GPS: <plugged-in GPS antenna or none>*. `fnc_gpsActions`: *Remove* for the plugged-in GPS antenna, *Attach* if the player carries the radio's. The work is done by `m3trs_common_fnc_removeGpsAntenna` and `m3trs_common_fnc_attachGpsAntenna`.
- `m3trs_common_fnc_getCarriedRadios`: the M3TRS radio IDs in a unit's inventory, in lower case like ACRE2's IDs (shared with the `batteries` addon).
- `fnc_antennaActions`: per radio, *Remove* for the fitted antenna and *Attach* / *Swap to* for each kind of M3TRS antenna (`m3trs_isAntenna` in `CfgAcreComponents`) the player carries. The work is done by `m3trs_common_fnc_removeAntenna` and `m3trs_common_fnc_attachAntenna`.
