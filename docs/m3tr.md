# M3TR

A military manpack VHF/UHF transceiver on its battery, with a long antenna, working as an ACRE2 radio.

## Using the radio

The M3TR works like the ACRE2 radios: pick it up, select it with the ACRE2 radio keys and talk with your PTT key. Open it with ACRE2's *Open radio* key. As a manpack radio, other players next to you can use it through ACRE2's external radio use.

In the radio window (the control panel seen from above):

![The M3TR radio window with its controls](images/m3tr_controls.png#only-light)
![The M3TR radio window with its controls](images/m3tr_controls_dark.png#only-dark)

| Control | Left click | Right click |
|---|---|---|
| Volume control (VOL, top) | Volume up | Volume down |
| Mode switch (OFF / RX / RX-TX, middle) | Switch on | Switch off |
| Rotary switch (channel selector, bottom) | Next channel | Previous channel |
| Round button left of the rotary switch | Battery quick change: puts in the fullest battery you carry | |

The rotary switch points at 1 to 9 for channels 1 to 9 and at MORE for channels 10 to 16; the display always shows the exact channel.

The display looks like the real radio's: the channel, a signal bar (full while receiving) and the battery, the frequency with RX or TX, the transmit power, and the mode. It is blank when the radio is off. All keys can be clicked; see *Menu* below.

It transmits with 20 W, more than the MR3000P's 5 W.

## Menu

Besides the home screen, the radio has seven menu pages. The page number shows top right (for example `2/8`).

| Page | What it does |
|---|---|
| CHAN | Type a channel number and press ENT to switch to it. |
| FREQ | Type a new frequency for the current channel as six digits (MHz with three decimals, for example `045500` for 45.500 MHz) and press ENT. The radio then sends and receives on it on that channel for the rest of the mission, for everyone who uses this radio. Other radios keep their frequency, so set it on every radio of the net. Only frequencies in the radio's band are accepted (30 to 512 MHz). |
| TONE | The current channel's CTCSS tone: type it as four digits (Hz with one decimal, for example `2503` for 250.3 Hz) or `0` for off, and press ENT. Only the 50 standard CTCSS tones are accepted. With a tone the radio sends it and only hears transmissions that carry the same tone. Off by default. |
| AUDIO | Headset or loudspeaker: press ENT to switch. On the loudspeaker, everyone nearby hears what the radio receives, at the radio's position: from the carrier, a vehicle with the radio in its rack, or a radio station. Walls and closed vehicles muffle it. Headset by default. |
| BAT | Battery charge and how long it lasts. In a rack: vehicle power and the battery charging. |
| ANT | The fitted antenna, or none (very short range only). In a rack: the vehicle antenna. On the ground spike antenna: GROUND SPIKE. |
| LINK | The power the radio transmits with and the strength of the signal it receives (or last heard). |

| Key | Action |
|---|---|
| ◀ ▶ (four-way pad) | Previous / next page |
| ▲ | Home screen (first page) |
| ▼ | Last page (LINK) |
| CLR/ESC | Delete the last digit, or back to the home screen |
| ENT | Confirm |
| 0-9 | Type on CHAN, FREQ and TONE |

### Talking to ACRE2's radios

The radios talk to ACRE2's own FM radios (AN/PRC-152, AN/PRC-148, AN/PRC-117F) when both are on the same frequency without encryption. Those radios send and require a CTCSS tone of 250.3 Hz by default. So on FREQ set their frequency, and on TONE type `2503` (250.3 Hz). Without the tone you still hear them, but they don't hear you.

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

Presets are per radio type: change the MR3000P's too if both should stay in the same net. In game, players change a channel's frequency and tone on the FREQ and TONE menu pages. Changing the channels of a radio that is already in play by script isn't supported.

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
