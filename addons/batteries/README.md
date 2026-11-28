# m3trs_batteries

Swapping radio batteries in game. The battery logic itself (charge, drain, settings, empty radios switching off) is in `m3trs_common`; this addon is the player side, built on the ACE3 interaction menu, like `m3trs_antennas`.

It needs ACE3 and is loaded only when ACE3 is (`skipWhenMissingDependencies`). Without ACE3, batteries still drain if enabled and are swapped only in the radio windows (`m3trs_common_fnc_onBattery`).

## How it works

- Works like `m3trs_antennas`: an object action on the player at `["ACE_SelfActions", "ACRE_Interact", <radio ID>]` for each carried M3TRS radio (`m3trs_common_fnc_getCarriedRadios`), added on CBA's `loadout` and `unit` player events, never removed, and hidden while the radio isn't carried.
- Only while batteries are enabled (`m3trs_common_batteries`): the player events are added after `CBA_settingsInitialized`, and the setting needs a mission restart to change.
- A modifier function shows the charge in the entry's name.
- `fnc_batteryActions`: *Remove battery* for the battery in the radio, and *Insert* / *Swap to* for each charge level of the radio's own battery (`m3trs_battery`) the player carries. The work is done by `m3trs_common_fnc_removeBattery` and `m3trs_common_fnc_insertBattery`, run through `m3trs_common_fnc_changeBattery`, which first opens the MR3000P's window and slides the battery off (and the new one on). The ACE3 entries are the way to pick a battery with a given charge; a click in the window always puts in the fullest.
