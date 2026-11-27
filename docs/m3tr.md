# M3TR

A military manpack VHF transceiver on its battery, with a long antenna, working as an ACRE2 radio.

!!! note "In development"
    The M3TR works as an ACRE2 radio with preset channels. Channel programming comes later.

## Using the radio

The M3TR works like the ACRE2 radios: pick it up, select it with the ACRE2 radio keys and talk with your PTT key. Open it with ACRE2's *Open radio* key. As a manpack radio, other players next to you can use it through ACRE2's external radio use.

In the radio window (the control panel seen from above):

| Control | Left click | Right click |
|---|---|---|
| VOL knob (top left) | Volume up | Volume down |
| OFF / RX / RX-TX switch (middle) | Switch on | Switch off |
| Channel selector (bottom) | Next channel | Previous channel |

The channel selector points at 1 to 9 for channels 1 to 9 and at MORE for channels 10 to 16; the display always shows the exact channel.

The display looks like the real radio's: the channel, a signal bar (full while receiving) and the battery, the frequency with RX or TX, the transmit power, and the mode. It is blank when the radio is off. The keys can be clicked: up and down on the four-way pad change the channel. The other keys don't do anything yet; menus follow in later versions.

It transmits with 20 W, more than the MR3000P's 5 W.

## Channels and presets

The M3TR has the same channels as the [MR3000P](mr3000p.md), so both are in the same net by default: 16 channels, 0.5 MHz apart, FM and unencrypted.

| Preset | Channel 1 | Channel 16 |
|---|---|---|
| `default` | 40.000 MHz | 47.500 MHz |
| `default2` | 48.000 MHz | 55.500 MHz |
| `default3` | 56.000 MHz | 63.500 MHz |
| `default4` | 64.000 MHz | 71.500 MHz |

Missions use ACRE2's own functions, for example:

```sqf
// Give the BLUFOR preset to every M3TR (run on all machines, before radios are handed out)
["ACRE_M3TRS_M3TR", "default3"] call acre_api_fnc_setPreset;

// Select channel 5 on the player's M3TR
private _radio = ["ACRE_M3TRS_M3TR"] call acre_api_fnc_getRadioByType;
[_radio, 5] call acre_api_fnc_setRadioChannel;

// Channel 1 of the default preset on 45.125 MHz (before radios are handed out)
["ACRE_M3TRS_M3TR", "default", 1, "frequencyTX", 45.125] call acre_api_fnc_setPresetChannelField;
["ACRE_M3TRS_M3TR", "default", 1, "frequencyRX", 45.125] call acre_api_fnc_setPresetChannelField;
```

Presets are per radio type: change the MR3000P's too if both should stay in the same net. Changing the channels of a radio that is already in play isn't supported yet.

## Inventory items

| Classname | Name | Mass |
|---|---|---|
| `ACRE_M3TRS_M3TR` | M3TR | 120 |
| `m3trs_m3tr_battery` | M3TR Battery | 40 |
| `m3trs_m3tr_antenna` | M3TR Antenna | 5 |

The radio's classname starts with `ACRE` because ACRE2 only recognises radios with that prefix.

They are available in the Arsenal and can be added to units and containers by script:

```sqf
player addItem "ACRE_M3TRS_M3TR";
_crate addMagazineCargoGlobal ["m3trs_m3tr_battery", 4];
player addMagazine ["m3trs_m3tr_battery", 50]; // a half-charged battery
```

The radio comes with its antenna fitted; spare antennas can be swapped in with ACE3, see [Antennas](antennas.md). It also comes with a full battery; batteries only drain when enabled in the settings, see [Batteries](batteries.md). A battery is a magazine whose round count is its charge in percent.

## Placing it

| Classname | Where to find it |
|---|---|
| `m3trs_m3tr_prop` | Eden and Zeus: *Things > Electronics > M3TR* |
| `m3trs_m3tr_station` | Eden and Zeus: *Things > Electronics > M3TR Radio Station*, a usable radio, see [Radio station](racks.md#radio-station) |

It can also be created by script:

```sqf
private _radio = createVehicle ["m3trs_m3tr_prop", getPosATL player, [], 0, "CAN_COLLIDE"];
```

The object is a physics item. It falls and tumbles like other small vanilla items. It is a decoration only, not a working radio.
