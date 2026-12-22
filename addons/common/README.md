# m3trs_common

The ACRE2 radio implementation shared by all M3TRS radios (MR3000P, M3TR). A radio addon only adds its config, model and radio window picture.

## How it works

### Adding a radio

1. Item (`CfgWeapons`): a class inheriting `ACRE_BaseRadio` with the `{"Vehicle", CONNECTOR_M3TRS_RACK}` connector third if it can go in a rack, plus `M3TRS_RADIO_IDS(<class>)` from `main/script_radio_ids.hpp` for the 512 unique ID classes ACRE2 swaps in when a radio is handed out. ACRE2 builds the ID names with `format ["%1_id_%2", ...]`, so that naming is fixed.
2. The classname has to start with `ACRE` (we use `ACRE_M3TRS_<RADIO>`): ACRE2 ignores every other inventory item when looking for radios (`acre_sys_core_fnc_getGear`, `acre_sys_server_fnc_masterIdTracker`). A radio without the prefix never gets an ID, and nothing errors.
3. ACRE2 component (`CfgAcreComponents`): a class of the same name inheriting `m3trs_common_radioBase`, which wires every interface to the functions here. The radio sets `name`, `isPackRadio`, receiver (`sinadRating`, `sensitivityMin/Max`), `connectors[]`, `defaultComponents[]` and:
   - `m3trs_dialog`: its dialog class
   - `m3trs_transmitPower`: transmit power in mW for its presets
   - `m3trs_volumeIsPower`: 1 if volume all the way down switches the radio off (radios without a power switch)
   - `m3trs_knobImages`: format string for its knob pictures (`%1` knob, `%2` position), usually `QPATHTOF(data\ui\knobs\%1_%2_ca.paa)`
   - `m3trs_battery`, `m3trs_batteryLife`, `m3trs_batteryTransmitFactor`: its battery, see *Batteries*
   - `m3trs_gpsBuiltIn`, `m3trs_gpsAntenna`: its GPS, see *GPS*
4. Dialog: inherits `m3trs_common_RadioDialog`, with a picture, LCD controls (`m3trs_common_LcdText`, `LcdSegment`, `LcdBar`, placed with `LCD_POS`), `m3trs_common_Knob` controls and the key area (`m3trs_common_KeyArea`, `KeyPressed`, `m3trs_keys[] = GUI_KEYS`), all placed from the radio's generated `gui_layout.hpp`. All radio dialogs share the IDD and IDCs in `script_radio.hpp` (`IDC_CHANNEL`, `IDC_VOLUME`, `IDC_POWER`, ...); a radio only adds the controls it has.

`XEH_preInit` registers the presets of every `CfgAcreComponents` class with `m3trs_isRadio = 1` and adds its battery life setting, so radio addons need no scripts.

### Radio data and presets

- ACRE2 calls the interface functions with `[radioId, event, eventData, radioData]` and syncs `radioData` between machines itself; the functions only read and write that hash.
- Radio data: `channels` (array of channel hashes copied from the preset), `currentChannel` (from 0), `volume` (knob position 0-1; `getVolume` returns its cube as the gain), `radioOn` (0 off, 0.5 booting, 1 on), `bootStart` (see *Booting*) and ACRE2's own `ACRE_INTERNAL_RADIOSPATIALIZATION`, which ACRE2 reads by name.
- Presets (`fnc_registerPresets`): all radios share one channel plan (`script_component.hpp`), so a handheld and a manpack are in the same net by default. Each channel hash holds every key ACRE2's signal code reads (`mode`, `frequencyTX/RX`, `power`, `modulation`, `encryption`, `TEK`, `trafficRate`, `syncLength`, `CTCSSTx/Rx`, `squelch`), so `getChannelData` returns the stored hash without copying. They also hold empty `label`, `name` and `description` for channel names: `acre_api_fnc_setPresetChannelField` only sets keys a channel already has and maps between these names only for ACRE2's own radios, so missions may use any of the three. `getChannelDescription` (ACRE2's `getListInfo` too) shows the first one set, else "Channel n". `menuHome` gives the radio displays its first `CHANNEL_NAME_LENGTH` characters as the `channelName` field. An LCD control whose field is empty shows its config `text` instead, so the MR3000P's FREQUENCY caption turns into the name only when one is set.
- `setChannelData` is a no-op: programming a radio in play isn't supported yet. Presets can be changed with ACRE2's `acre_api_fnc_setPresetChannelField` before radios are created, because `initializeRadio` copies the channels from the preset and the channel keys are ACRE2's standard field names.
- `fnc_getRadioConfig` maps a radio ID to its `CfgAcreComponents` class and caches it, because reception reads the receiver sensitivity many times a second.

### Booting

Switching a radio on boots it with the same timing as ACRE2's AN/PRC-152: it works after 3 s (`BOOT_TIME`, logo on the LCD), and its boot screen ends after 8.25 s (`BOOT_SCREEN_TIME`, progress bar for the last 5.25 s). `fnc_startBoot` sets the on/off state to 0.5 (`RADIO_BOOTING`) and, after `BOOT_TIME`, to 1. ACRE2 only transmits and receives on radios whose state is exactly 1.

- **What boots:** switching on with a knob (`onKnob`), and a switched-on radio getting power: a battery put in or swapped (`insertBattery`, batteries enabled), or a radio without charge mounted in a rack (`rackMountRadio`, only on the machine that mounts it, as ACRE2 runs that event everywhere). New radios start on, and `setOnOffState` 1 from outside switches on at once.
- **The final event** is needed although the time is known: on `setOnOffState` ACRE2 clears its cached on/off states and picks up transmissions already running. The timer only sends it if the radio is still in the boot it belongs to (same `bootStart`).
- **No stuck radios:** each machine stores `bootStart` (`CBA_missionTime`) when the state becomes 0.5, and `getOnOffState` returns 1 once `BOOT_TIME` has passed, even if the player who switched it on disconnected. `radioOn` then stays 0.5, so check `radioOn` with `> 0`, and use `getOnOffState` to ask whether the radio is ready.
- **Display:** until `BOOT_SCREEN_TIME` after `bootStart`, `renderGui` sets `GVAR(bootScreen)`, shows the `logo` layout (until `BOOT_TIME`) or the `boot` layout with the fields `name` and `progress`, and resets the menu to the home page. `onKey` ignores the keys meanwhile; the knobs work. This is display only: during the progress bar the radio already sends and receives. The radio station's display is lit while booting.

### Reception

`fnc_handleMultipleTransmissions`: the strongest compatible transmission wins (same modulation, same encryption and key, matching CTCSS tone if set). With ACRE2's interference setting on, it keeps `best / (best + others)` of its strength. Anything below the radio's `sensitivityMin` (plus the channel squelch) is dropped. `fnc_setReceiving` plays the squelch clicks when reception starts or stops.

### Radio window

`fnc_openGui` opens the radio's `m3trs_dialog`; `fnc_renderGui` fills the LCD, turns the knobs and sets the tooltips; `fnc_onKnob` handles `channel`, `volume` and `power` clicks (left click up, right click down). `power` is the M3TR's mode switch, OFF, RX and RX-TX: RX is the radio on with radio state `rxOnly` (synced, so it stays with the radio and in racks), and `fnc_handlePTTDown` refuses PTT with `Acre_GenericBeepLow` while it is set. While the window is open, a PFH runs `renderGui` every 0.25 s (`LCD_REFRESH_INTERVAL`), so reception, transmission and battery show live; it removes itself when the window closes.

**LCD.** The build takes the fixed reading baked into the texture off the window picture, and the dialog draws its own in Arma's `LCD14` (14-segment) font, laid out like the original's home screen. Controls with `m3trs_lcd = 1` are hidden while the radio is off. A control with an `m3trs_field` shows that field of the current menu page: text controls through `m3trs_format`, bars (`LcdBar`) as 0-1, segments (`m3trs_segment = n`) while the value is at least n. Controls without a field are the radio's fixed markings (`CH`, `BAT`, ...). `renderGui` collects the LCD controls once per window.

**Keys and menu.** One invisible button (`IDC_KEYS`) covers the keypad (`GUI_KEYPAD`, around all keys); it must not overlap a knob, or it takes the knob's clicks. `fnc_onKey` finds the key under the mouse in the dialog's `m3trs_keys[]` (`{name, x, y, w, h}`, fractions of the keypad region, generated by the build from the key objects), darkens it briefly (`IDC_KEY_PRESSED`) and clicks. While the radio is on, it looks the key up in the dialog's `m3trs_keyActions[]` (`{key, action, digit}`) and passes action and digit to `fnc_menuKey`. So the radios differ only in config: the manpacks' four-way pad turns pages like the real radio's (`prev`, `next`, `home`, `last`) and its number keys type; the MR3000P's keys type their digits (CAL 1 ... SET 0) and some also have an action (SEL `next`, ↑ ↓ `up` `down`); those type only once something is typed, so they still turn pages (`menuKey`). On the menu pages `up` / `down` turn pages; on the home page they change the channel. ESC/CLR is `clear`, ENT `enter` on both.

`fnc_menuKey` gives the key to the current page first (`GVAR(menuPage)`, a function in `GVAR(menuPages)`); a page returns whether it used it. Otherwise `next` / `prev` / `home` / `last` move through `GVAR(menuOrder)` and `clear` goes home. A page takes `["render"]` and returns the LCD fields as a hashmap, or `["key", action, digit]`. The home page uses the LCD's home layout; all other pages share the menu layout (`m3trs_page = "menu"` controls: `title`, `number` (filled in by `renderGui`, e.g. `2/8`), `line1`, `line2`, `hint`). `GVAR(menuInput)` holds typed digits (cleared on page change and when the window opens), `GVAR(menuMessage)` a one-off message shown as the hint until the next key. The LCD texts are the radio's own wording, not translated.

| Page | Function | Keys |
|---|---|---|
| HOME | `fnc_menuHome` | `up` / `down`: channel (MR3000P) |
| CHAN | `fnc_menuChannel` | digits, `enter` switches channel, `clear` deletes a digit |
| FREQ | `fnc_menuFrequency` | six digits (`###.###` MHz), `enter` sets the current channel's frequency, `clear` deletes a digit |
| TONE | `fnc_menuTone` | four digits (`###.#` Hz) or `0` for off, `enter` sets the current channel's CTCSS tone (one of `CTCSS_TONES`), `clear` deletes a digit |
| AUDIO | `fnc_menuAudio` | `enter` switches between headset and loudspeaker: synced radio state `speaker`, read by `fnc_isExternalAudio` |
| BAT | `fnc_menuBattery` | none: charge and time left, or vehicle power |
| ANT | `fnc_menuAntenna` | none: fitted antenna, none, the rack's, or the ground spike antenna |
| GPS | `fnc_menuGps` | none: grid and altitude from `fnc_getGpsPosition`, or no fix |
| LINK | `fnc_menuLink` | none: transmit power, received or last signal in dBm (`handleMultipleTransmissions` keeps it as scratch `signal`), grid of the last heard station (scratch `heardPosition`: `fnc_getGpsPosition` of the transmitting radio, taken when reception of a new transmitter starts, `[]` without a fix) |

**Frequencies and tones.** FREQ only accepts frequencies in the radio's band (`m3trs_frequencyMin` / `m3trs_frequencyMax`, MHz), TONE only the standard CTCSS tones (`CTCSS_TONES`, stored as the list's own value so it compares equal with ACRE2's radios). Channel hashes can't be sent over the network, so the changes are the radio states `frequencies` (`[channel index, MHz]`) and `tones` (`[channel index, Hz]`, 0 = off), set with `setState`, so every machine and JIP get them. `fnc_applyTransmitPower` gives the channel a local copy with that frequency (TX and RX) and tone (`CTCSSTx` and `CTCSSRx`), like it does for rack power. Presets have no tone; ACRE2's own radios send and require 250.3 Hz by default, so talking to them needs that tone set on TONE. ACRE2's `setChannelData` stays unsupported.

Knobs turn by swapping pictures: each knob has a picture control (`IDC_CHANNEL_PICTURE`, `IDC_VOLUME_PICTURE`, `IDC_POWER_PICTURE`) under its invisible button, and `renderGui` shows the frame for the current state: channel index, `round (volume / 0.2)` and the mode switch (0 OFF, 1 RX, 2 RX-TX). The frames come from the `gui` step of `tools/build_models.py`, which also fixes the positions' angles. `renderGui` runs on every change from the window and on the LCD refresh, so changes made elsewhere (keybinds, API) show too.

**Battery animation** (MR3000P, like ACRE2's AN/PRC-343 handle). The window picture is rendered without the battery; a picture control (`IDC_BATTERY_PICTURE`) shows it, and `renderGui` hides it while no battery is in. `fnc_changeBattery`, called by the batteries addon's ACE3 actions and by the battery button, opens the window and flips that picture through `m3trs_batteryFrames` frames (`battery_<n>` in the knob pictures) with a PFH: the battery slides down and fades out (fading uncovers the picture without battery), the code that changes the battery runs, and if a battery is in afterwards it slides back on (`BATTERY_SLIDE_TIME`, `BATTERY_SWAP_PAUSE`). `GVAR(batteryAnimating)` keeps `renderGui` off the picture meanwhile. If the window closes early, the battery is still changed. Radios whose dialog has no frames (the manpacks, whose battery doesn't show in their window) change it straight away.

A battery button (`IDC_BATTERY`) calls `fnc_onBattery`; the dialog's `m3trs_batteryButton` says what it does. `"slot"` (MR3000P: an invisible button on `GUI_BATTERY_VISIBLE`, where the battery shows, from a mask render): left click takes the battery out, or without one puts in the fullest the player carries. `"swap"` (manpacks: a panel button, its window doesn't show the battery): always puts in the fullest, swapping the one in it, and clicks. It works while the radio is off, unlike the keys, so a dead radio can get a new battery. Like the ACE3 entries, only with batteries enabled and for carried radios; `renderGui` hides the button otherwise and sets its tooltip.

Connector buttons call `fnc_onConnector`, so antennas work without ACE3: `IDC_ANTENNA` over the antenna connector (`GUI_ANTENNA_BUTTON`, both radios) takes the fitted antenna off, or fits the first M3TRS antenna the player carries; `IDC_GPS` over the manpacks' GPS socket (`GUI_GPS_BUTTON`) unplugs the GPS antenna or plugs in the radio's. Both work on the radios and antennas of `acre_player`, the unit whose window is open, so also under Zeus remote control. Their regions come from the build's `buttons` (the connector objects; the window is rendered without antenna or GPS antenna). Only for carried radios, a racked one uses the rack's antenna; `renderGui` hides them otherwise and sets their tooltips. Dialogs with `IDC_ANTENNA_PICTURE` (both radios) / `IDC_GPS_PICTURE` (the manpacks) show those pictures while an antenna (radio state `antenna`; no state means the radio's own) or GPS antenna (`gpsAntenna`) is connected.

### Vehicle racks

- A rack is a `CfgAcreComponents` class inheriting `m3trs_common_rackBase` plus a `CfgVehicles` class (base `ACRE_BaseRack`) with `M3TRS_RADIO_IDS`, named `ACRE_M3TRS_<RADIO>_VEHICLE`. It sets `connectors[]` (`{"Antenna", ...}`, `{"Radio", CONNECTOR_M3TRS_RACK}` at index 1), a default antenna and a `m3trs_radios` class with one class per radio it takes (named after the radio): `transmitPower` and optionally `m3trs_dialog` / `m3trs_knobImages` for that radio's window while mounted.
- Radios have a `{"Vehicle", CONNECTOR_M3TRS_RACK}` connector at index 2. `CONNECTOR_M3TRS_RACK` (100; M3TR Radio Suite 100, Russian Radio Suite 101, ER-315 Radio 102, Western Radio Suite 103: each mod has its own) is our own type: ACRE2 only connects equal types, so our radios and ACRE2's racks never mix.
- State, initialisation and antenna handling are ACRE2's rack functions, wired in `m3trs_common_rackBase` like ACRE2's VRC racks. ACRE2 attaches a rack's antennas only from the vehicle's `AcreRacks` entry (`defaultComponents[]`) or `acre_api_fnc_addRackToVehicle`'s components, never from the rack's own `CfgAcreComponents` class, so `fnc_rackInitialize` hands ACRE2's `initializeRack` the rack's own `defaultComponents[]` (the vehicle antenna) when the entry gives none. ACRE2 looks for a mounted radio's antennas through the rack (`acre_sys_components_fnc_findAntenna`) and takes the best signal of all of them, so the radio's own antenna counts too. `fnc_rackMountableRadio`, `fnc_rackMountRadio` and `fnc_rackUnmountRadio` are ours: mounting connects the rack's radio connector to the radio (so it transmits through the rack's antenna) and sets the radio's synced `rackPower` state; unmounting clears it. ACRE2 runs both events on every machine, but the radio states are synced, so only the machine where it happened stores the battery charge and sets `rackPower`.
- Power: ACRE2's signal code reads `power` from the channel data. The channel hashes are synced radio data and must stay as they are, so `fnc_applyTransmitPower` gives a mounted radio (and one without an antenna) local copies with the right power, cached per channel in scratch data. The cache must be an array (or ACRE2 hash): ACRE2's garbage collector deletes every ACRE2 hash it can't reach through `missionNamespace`, arrays and ACRE2 hashes, and it doesn't look inside a HashMap.
- Window: `fnc_openGui` opens the `m3trs_dialog` of the rack's entry for the mounted radio if it has one, otherwise the radio's own. So one rack can show a manpack in its vehicle mount and the MR3000P in its normal window. `GVAR(currentGuiConfig)` remembers which, for the knob pictures.
- No rack is added to any vehicle by default; vehicle configs (`AcreRacks`) and missions (`acre_api_fnc_addRackToVehicle`) add them. ACRE2's rack interaction needs ACE3's interaction menu; that's ACRE2's requirement, our code doesn't use ACE.

### Antennas

- Each radio's own antenna (`m3trs_antenna`) is a class that is both the inventory item (`CfgWeapons`) and an ACRE2 antenna component (`CfgAcreComponents`, `m3trs_isAntenna = 1`), and its default component on connector 0. Gain data is ACRE2's, referenced by path. All M3TRS antennas are TNC like the radios' antenna connectors, so any fits any radio.
- Radio data `antenna`: the fitted antenna, `""` when taken off. `fnc_attachAntenna` (item from inventory, force-attached to connector 0 with `attachSimpleComponent`) and `fnc_removeAntenna` (item back to the unit, or the ground via `fnc_giveItem`) change it. The swap actions live in the `antennas` addon.
- Without an antenna the ACRE2 component stays on the connector, because ACRE2's signal code needs one. Instead the radio transmits with `NO_ANTENNA_POWER` (`fnc_applyTransmitPower`) and its receiver loses `NO_ANTENNA_RX_PENALTY` dB (`fnc_handleMultipleTransmissions`): a very short range radio. A racked radio uses the rack's antenna and power, so a missing antenna doesn't matter there.
- ACRE2's ground spike antenna (VHF30108): the radios patch themselves into its antenna classes' `compatibleRadios[]` (`ACRE_243CM_VHF_TNC`, `ACRE_643CM_VHF_TNC`, in their `CfgAcreComponents.hpp`). ACRE2 then force-attaches its antenna to connector 0 and sets the radio state `externalAntennaConnected` (`[connected, antenna object]`). The cable goes on the antenna connector: `fnc_onGroundSpike` (server, after ACRE2's handler of `acre_sys_gsa_connectGsa`) checks ACRE2 really connected it and sends `m3trs_common_antennaRemovedForGroundSpike` to the connecting player, whose machine takes the fitted antenna off with `fnc_removeAntenna` (the item needs the unit local). While connected, the no-antenna penalties don't apply and `fnc_attachAntenna` refuses. On disconnecting, ACRE2 fits the radio's default component (its `disconnectServer` needs an antenna in `defaultComponents[]`, so it can't be left empty); the `antenna` state stays `""`, so the radio has no antenna, as after `fnc_removeAntenna`.

### Lit display

Objects can show their racked radio on their model: the M3TR radio station's display is lit while its radio is on. The object's config has a hidden selection 0 (`hiddenSelectionsTextures` / `hiddenSelectionsMaterials`: off) and `m3trs_displayLit[] = {texture, material}` (on). `fnc_updateDisplay` sets one or the other with the local `setObjectTexture` / `setObjectMaterial`. It runs from `setOnOffState` for a racked radio and from `fnc_rackMountRadio` / `fnc_rackUnmountRadio` (ACRE2 replays these events on every machine, so nothing extra is sent), and from `fnc_initDisplay` (client `InitPost`), which waits until the object's rack exists and, if it holds a radio, until that radio exists (`acre_api_fnc_getVehicleRacks`, `acre_api_fnc_getMountedRackRadio`, `acre_sys_radio_fnc_radioExists`), and shows its current state, for players there from the start and JIP. Objects without `m3trs_displayLit` are left alone.

Objects can also show whether their rack holds a radio: the object's `AcreRacks` entry names a user animation source, `m3trs_emptySource`, with phase 1 while the rack is empty (a `hide` animation on the radio's selection, which includes the display). `fnc_rackShowRadio` sets it on mounting and unmounting, on the machine where that happened; `animateSource` carries the phase to every machine, JIP included. ACRE2 keeps a rack's short name but not its config entry, so the entry is found by its `shortName`: an object's racks need different short names for this. Entries without the property are left alone. Used by the M3TR radio station; ported from Western Radio Suite's PRC-2080+ dock.

### GPS

- A radio's GPS has a fix if it is built in (`m3trs_gpsBuiltIn = 1`, the MR3000P), its GPS antenna is plugged in (radio state `gpsAntenna`: the item, or `""`), or it is in a rack (`rackPower`: the vehicle antenna has a GPS base, as on the real manpacks). `fnc_getGpsPosition` returns the radio object's position ASL then (carrier, vehicle or station), `[]` otherwise.
- `m3trs_gpsAntenna` names the item a radio takes (the manpacks: `m3trs_m3tr_gpsAntenna`). `fnc_attachGpsAntenna` and `fnc_removeGpsAntenna` move it between the unit's inventory and the radio state, like the antenna functions; the ACE3 entries are in the `antennas` addon. The state is synced radio data, so the antenna stays with the radio when it changes hands.

### ACRE2 internals used

ACRE2 has no public API for implementing radios; its own guide ("Creating New Radio") builds radios on these functions, all marked `Public: No`. This is a deliberate exception to the "public functions only" rule. Check them when updating ACRE2:

- `acre_sys_data_fnc_dataEvent`, `guiDataEvent`, `guiInteractEvent`, `getPresetData`, `registerRadioPreset`, `getScratchData`, `setScratchData`
- `acre_sys_radio_fnc_canOpenRadio`, `radioExists`, `setRadioOpenState`, `canUnitTransmit`, `canUnitReceive`, `playRadioSound`, `getRadioObject`
- `acre_sys_sounds_fnc_loadSound`, `playSound`; `acre_main_fnc_fastHashCreate`, `fastHashCopy`
- Antennas: `acre_sys_components_fnc_attachSimpleComponent`; gain files under `\idi\acre\addons\sys_antenna\binary\`
- Ground spike antenna: the CBA event `acre_sys_gsa_connectGsa` (server), the radio state `externalAntennaConnected`, and in config the antenna classes `ACRE_243CM_VHF_TNC` / `ACRE_643CM_VHF_TNC` with `compatibleRadios[]`
- Racks: `acre_sys_rack_fnc_getRackFromRadio`, `getMountedRadio`, `getVehicleFromRack`, and in config `getState`, `setState`, `initializeRack`, `attachComponent`; `acre_sys_components_fnc_attachComplexComponent`
- Settings `acre_sys_core_defaultRadioVolume`, `fullDuplex`, `interference`

The code is our own implementation of that interface. ACRE2 and this mod are both GPL-3.0; code adapted from ACRE2 keeps its original author in the function header.

### Batteries

- **Settings:** batteries are opt-in.
  - `m3trs_common_batteries` turns them on. It's global and needs a mission restart.
  - Each radio gets its own battery life setting, `m3trs_common_batteryLife_<radio class>`, in hours. They're added in `initSettings.inc.sqf`, with the radio's `m3trs_batteryLife` as the default.
  - `m3trs_common_rackChargeTime`: hours a vehicle rack takes to charge an empty battery (default 2, 0 off).
- **Radio config:** `m3trs_battery` (its battery item), `m3trs_batteryLife` (hours) and `m3trs_batteryTransmitFactor` (how many times faster transmitting drains).
- **Battery items:** a battery item is a magazine (`CfgMagazines`, `count = 100`) whose round count is its charge in percent. So each battery keeps its own charge in inventories and containers, and Arma syncs it.
- **Charge, without ticking:**
  - Radio data `battery` holds `[item, charge 0-1, CBA_missionTime]`, with the item `""` when the battery is taken out. The charge is the one at that time.
  - `fnc_getBatteryCharge` works out the current charge. A radio that is on, not in a rack (`rackPower`) and has a battery drains `1 / life` per second. A racked radio charges `1 / (3600 * m3trs_common_rackChargeTime)` per second up to full, on or off (0: no charging). Mounting and unmounting already store the charge up to then (`fnc_updateBattery`), so the switch between draining and charging needs nothing else.
  - `getState "batteryCharge"` returns that charge (-1 without a battery), so other code doesn't need the radio data.
- **Keeping machines in step:** ACRE2 replays data events on every machine, so the battery state is one value computed on the machine that changes it, sent with `setStateCritical`: ACRE2 holds plain `setState` changes back for up to 5 s, and other machines would mute a radio that just got a battery (ACRE2's receivers check the sender's radio with their own copy of its data) or miss a rack's power if the player who mounted it left meanwhile.
  - `fnc_updateBattery` stores the charge up to now before anything that changes whether the battery drains (mounting, unmounting).
  - It also runs after PTT up, where it subtracts the transmission's extra drain: `m3trs_batteryTransmitFactor - 1` times its length. `handlePTTUp` sends that drain with the CBA event `m3trs_common_transmitDrain` to the machine of the radio's holder (`acre_sys_radio_fnc_getRadioObject`), which stores it: on a radio used by someone else (ACRE2's external use) the transmitting machine's copy may not yet have the holder's last battery change, and writing the whole battery state from it would undo that change.
  - `setOnOffState` is itself an event that runs on every machine, so it updates the radio data directly.
- **Empty radios:** `getOnOffState` reports a switched-on radio as off while its charge is 0 or it has no battery, except in a rack (vehicle power). A radio class without `m3trs_battery` gets no `battery` state and no battery life setting, and ignores batteries. The power switch stays where the player put it: `onKnob` toggles it from the radio state `radioOn`, not `getOnOffState`, so an empty radio can still be switched off. The window's battery button works for radios carried by `acre_player`, the unit whose window is open, also under Zeus remote control.
  - So an empty radio goes off on every machine at the same time, without any network message.
  - Switching it on again does nothing until it gets a battery with charge left.
  - The LCD shows the charge as battery bars (MR3000P) or a battery gauge (manpacks), blinking below 10 %.
- **Notification:** `fnc_checkBatteries` runs every 10 s on clients while batteries are enabled. It notifies the player once when one of their radios (`acre_api_fnc_getCurrentRadioList`) runs empty while switched on.
- **Swapping:** `fnc_insertBattery` and `fnc_removeBattery` swap the radio's battery with one from the unit's inventory.
  - The swap actions live in the `batteries` addon.
  - To remove a magazine with a given round count, they use `addMagazineAmmoCargo` with -1 on the container that holds it.

## Known limits

- No channel programming on a radio in play; channels come from the preset.
- No encryption.
- Transmit drain is counted at PTT up, so a nearly empty radio finishes its transmission and switches off afterwards.
