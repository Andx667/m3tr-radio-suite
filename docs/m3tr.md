# MR3000U and MR3000H

The manpack radios of the R&S M3TR family, on their battery and with a long antenna, working as ACRE2 radios. They come in two versions that look and work the same and only differ in their band:

| Radio | Classname | Band |
|---|---|---|
| MR3000U | `ACRE_M3TRS_MR3000U` | VHF/UHF, 25 to 512 MHz |
| MR3000H | `ACRE_M3TRS_MR3000H` | HF/VHF, 1.5 to 108 MHz |

ACRE2 doesn't model HF propagation, so on the MR3000H frequencies below 30 MHz behave like VHF. M3TR is the name of the whole radio family (with the [MR3000P](mr3000p.md) handheld); battery, antenna and radio station keep that name.

## Using the radio

The manpacks work like the ACRE2 radios: pick it up, select it with the ACRE2 radio keys and talk with your PTT key. Open it with ACRE2's *Open radio* key. As a manpack radio, other players next to you can use it through ACRE2's external radio use.

In the radio window (the control panel seen from above):

![The manpack radio window with its controls](images/m3tr_controls.png#only-light)
![The manpack radio window with its controls](images/m3tr_controls_dark.png#only-dark)

| Control | Left click | Right click |
|---|---|---|
| Volume control (VOL, top) | Volume up | Volume down |
| Mode switch (OFF / RX / RX-TX, middle) | One position up: OFF → RX → RX-TX | One position down |
| Rotary switch (channel selector, bottom) | Next channel | Previous channel |
| Round button left of the rotary switch | Battery quick change: puts in the fullest battery you carry | |
| Antenna connector (ANT, small socket at the left) | Take the antenna off; without one, fit the first antenna you carry, see [Antennas](antennas.md) | |
| GPS socket (large socket above it) | Unplug the GPS antenna, or plug in the one you carry, see [GPS antenna](antennas.md#gps-antenna) | |

On RX the radio is on and receives, but doesn't transmit: pressing PTT gives a low beep. Use it to listen in on a net without keying it by accident. Switching on from OFF goes to RX first, so turn it once more for RX-TX. The setting stays with the radio, also in a vehicle rack or radio station.

After switching on, the radio can receive (and on RX-TX send) after 3 seconds, and its display shows a loading screen for about 8 seconds, like ACRE2's AN/PRC-152. The keys work once the loading screen is gone; the knobs and the mode switch work right away.

The rotary switch points at 1 to 9 for channels 1 to 9 and at MORE for channels 10 to 16; the display always shows the exact channel.

The window shows the antenna (seen from above, its foot) and the GPS antenna on their sockets while they are connected, and the bare sockets otherwise.

The display looks like the real radio's: the channel, a signal bar (full while receiving) and the battery, the frequency with RX or TX, the transmit power, and the modulation (FM). It is blank when the radio is off. All keys can be clicked; see *Menu* below.

It transmits with 10 W, the real radio's maximum, more than the MR3000P's 5 W.

## Menu

Besides the home screen, the radio has eight menu pages. The page number shows top right (for example `2/9`).

| Page | What it does |
|---|---|
| CHAN | Type a channel number and press ENT to switch to it. |
| FREQ | Type a new frequency for the current channel as six digits (MHz with three decimals, for example `045500` for 45.500 MHz) and press ENT. The radio then sends and receives on it on that channel for the rest of the mission, for everyone who uses this radio. Other radios keep their frequency, so set it on every radio of the net. Only frequencies in the radio's band are accepted (MR3000U 25 to 512 MHz, MR3000H 1.5 to 108 MHz, typed as `001500` for 1.5 MHz). |
| TONE | The current channel's CTCSS tone: type it as four digits (Hz with one decimal, for example `2503` for 250.3 Hz) or `0` for off, and press ENT. Only the 50 standard CTCSS tones are accepted. With a tone the radio sends it and only hears transmissions that carry the same tone. Off by default. |
| AUDIO | Headset or loudspeaker: press ENT to switch. On the loudspeaker, everyone nearby hears what the radio receives, at the radio's position: from the carrier, a vehicle with the radio in its rack, or a radio station. Walls and closed vehicles muffle it. Headset by default. |
| BAT | Battery charge and how long it lasts. In a rack: vehicle power and the battery charging. |
| ANT | The fitted antenna, or none (very short range only). In a rack: the vehicle antenna. On the ground spike antenna: GROUND SPIKE. |
| GPS | The radio's grid and altitude. The manpack has a GPS receiver but needs the [GPS antenna](antennas.md#gps-antenna) plugged in for a fix; without it the page shows NO FIX. In a rack or radio station it uses the vehicle antenna's GPS. |
| LINK | The power the radio transmits with (RACK when mounted), the strength of the signal it receives (or last heard), and where the last heard station was: its radios send their GPS position at the start of each transmission, shown as FROM GRID 041087, or FROM NO GPS if that radio had no GPS fix (or isn't an M3TR radio). |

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

Both manpacks have the same channels as the [MR3000P](mr3000p.md), so all three are in the same net by default: 16 channels, 0.5 MHz apart, FM and unencrypted.

| Preset | Channel 1 | Channel 16 |
|---|---|---|
| `default` | 40.000 MHz | 47.500 MHz |
| `default2` | 48.000 MHz | 55.500 MHz |
| `default3` | 56.000 MHz | 63.500 MHz |
| `default4` | 64.000 MHz | 71.500 MHz |

Missions use ACRE2's own functions, for example:

```sqf
// Give the BLUFOR preset to every MR3000U (run on all machines, before radios are handed out)
["ACRE_M3TRS_MR3000U", "default3"] call acre_api_fnc_setPreset;

// Select channel 5 on the player's MR3000U
private _radio = ["ACRE_M3TRS_MR3000U"] call acre_api_fnc_getRadioByType;
[_radio, 5] call acre_api_fnc_setRadioChannel;

// Channel 1 of the default preset on 45.125 MHz (before radios are handed out)
["ACRE_M3TRS_MR3000U", "default", 1, "frequencyTX", 45.125] call acre_api_fnc_setPresetChannelField;
["ACRE_M3TRS_MR3000U", "default", 1, "frequencyRX", 45.125] call acre_api_fnc_setPresetChannelField;

// Name channel 1, shown on the radio's screen and in ACRE2's radio list, channel switch hint
// and interaction menu
["ACRE_M3TRS_MR3000U", "default", 1, "label", "PLT NET"] call acre_api_fnc_setPresetChannelField;
```

Presets are per radio type: change the other radios' too (MR3000H, MR3000P) if they should stay in the same net. In game, players change a channel's frequency and tone on the FREQ and TONE menu pages. Changing the channels of a radio that is already in play by script isn't supported.

Channel names work with the field names ACRE2's radios use (`label`, `name` or `description`) and with ACRE2's Name Channels module. A channel without a name shows as "Channel 1" and so on. The radio's screen shows the first 7 characters of the name on its third line, after the power.

### Notes for ACRE2 mission setups

- ACRE2's Basic Mission Setup module gives each side its own preset for ACRE2's radios only. With it, set the presets of the M3TRS radios yourself with `acre_api_fnc_setPreset` (BLUFOR `default3`, OPFOR `default2`, Independent `default4`, Civilian `default`), or all sides share the same frequencies.
- ACRE2's speaker functions (`acre_api_fnc_setRadioSpeaker`, `acre_api_fnc_isRadioSpeaker`, `acre_api_fnc_setRadioAudioSource`, `acre_api_fnc_getRadioAudioSource`) only know ACRE2's own radios and do nothing for the M3TRS radios. Players switch to the loudspeaker on the AUDIO menu page.

## Inventory items

| Classname | Name | Mass |
|---|---|---|
| `ACRE_M3TRS_MR3000U` | MR3000U | 120 |
| `ACRE_M3TRS_MR3000H` | MR3000H | 120 |
| `m3trs_m3tr_battery` | M3TR Battery | 40 |
| `m3trs_m3tr_antenna` | M3TR Antenna | 5 |
| `m3trs_m3tr_gpsAntenna` | M3TR GPS Antenna | 4 |

The radios' classnames start with `ACRE` because ACRE2 only recognises radios with that prefix.

They are available in the Arsenal and can be added to units and containers by script:

```sqf
player addItem "ACRE_M3TRS_MR3000U";
_crate addMagazineCargoGlobal ["m3trs_m3tr_battery", 4];
player addMagazine ["m3trs_m3tr_battery", 50]; // a half-charged battery
```

The radio comes with its antenna fitted; spare antennas can be swapped in the radio window or with ACE3, see [Antennas](antennas.md). It also comes with a full battery; batteries only drain when enabled in the settings, see [Batteries](batteries.md). A battery is a magazine whose round count is its charge in percent.

## Placing it

| Classname | Where to find it |
|---|---|
| `m3trs_m3tr_prop` | Eden and Zeus: *Things > Electronics > MR3000U* |
| `m3trs_m3tr_station` | Eden and Zeus: *Things > Electronics > M3TR Radio Station*, a usable radio, see [Radio station](racks.md#radio-station) |
| `m3trs_m3tr_station_empty` | Eden and Zeus: *Things > Electronics > M3TR Radio Station (Empty)*, the station without a radio, see [Radio station](racks.md#radio-station) |

It can also be created by script:

```sqf
private _radio = createVehicle ["m3trs_m3tr_prop", getPosATL player, [], 0, "CAN_COLLIDE"];
```

The object is a physics item. It falls and tumbles like other small vanilla items. It is a decoration only, not a working radio.

## Old classname

Before version 1.0.0 the manpack was one radio, `ACRE_M3TRS_M3TR`. That classname is deprecated and will be removed in version 2.0.0:

- Units, crates, saved loadouts and vehicle racks (`mountedRadio`) with `ACRE_M3TRS_M3TR` still work: a player's old radio is swapped for an MR3000U as soon as it is in their inventory (with a warning in the RPT), and racks get an MR3000U. It no longer shows in the Arsenal or Zeus.
- Scripts that address radios by type need the new classname: `acre_api_fnc_setPreset`, `acre_api_fnc_setPresetChannelField` and `acre_api_fnc_getRadioByType` with `ACRE_M3TRS_M3TR` don't reach them. Use `ACRE_M3TRS_MR3000U`.
- The battery life setting is now per version (*MR3000U battery life*, *MR3000H battery life*); a value set for the old *M3TR battery life* no longer applies.
