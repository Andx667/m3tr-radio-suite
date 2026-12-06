# Antennas

Each radio comes with its own antenna fitted. Antennas can be taken off and swapped, and the antenna changes how far the radio reaches.

!!! info "Requirements"
    Antennas are swapped in the radio window, or through the [ACE3](https://github.com/acemod/ACE3) interaction menu, which also lets you pick which antenna.

| Antenna | Classname | Range like | Fitted to |
|---|---|---|---|
| MR3000P Antenna | `m3trs_mr3000p_antenna` | a 0.4 m whip | MR3000P |
| M3TR Antenna | `m3trs_m3tr_antenna` | ACRE2's AN/PRC-117F whip (1.23 m) | MR3000U, MR3000H |

Both antennas fit all radios. The longer M3TR antenna gives an MR3000P more range; the short antenna gives a manpack less.

## Swapping

In the radio window, click the antenna connector (the MR3000P's on top, the manpacks' ANT socket at the left): it takes the fitted antenna off and puts it in your inventory, or, without one, fits the first antenna you carry. The tooltip shows what a click does.

With ACE3, open self interaction (default <kbd>Ctrl</kbd>+<kbd>Win</kbd>) > *Radios* (ACRE2's radio menu) > your radio > *Antenna: ...*. It shows the fitted antenna, and inside:

- *Remove ...* takes the fitted antenna off and puts it in your inventory (on the ground if you have no room).
- *Attach ...* / *Swap to ...* fits an antenna you carry. A fitted antenna goes back to your inventory.

Spare antennas are ordinary items: carry them in your inventory, crates or the Arsenal.

## Without an antenna

A radio without an antenna still works, but only at very short range: it transmits with a few milliwatts and only hears strong, close signals.

A radio mounted in a [vehicle rack](racks.md) uses the vehicle's antenna, so its own antenna doesn't matter while it is mounted.

## GPS antenna

The manpacks (MR3000U, MR3000H) have a GPS receiver with its own socket next to the antenna socket. It needs the M3TR GPS Antenna (`m3trs_m3tr_gpsAntenna`) plugged in to get a fix; the radio then shows its grid and altitude on the GPS menu page. The MR3000P has GPS built in and needs nothing. In a vehicle rack or radio station the manpacks use the vehicle antenna's GPS.

In the manpack's radio window, click the GPS socket (the large round socket at the left, above the antenna connector) to plug in the GPS antenna you carry, or to unplug it. With [ACE3](https://github.com/acemod/ACE3): self interaction > *Radios* > your manpack > *GPS: ...* shows whether the GPS antenna is plugged in. Inside, *Attach M3TR GPS Antenna* plugs in one you carry, *Remove M3TR GPS Antenna* puts it back in your inventory (on the ground if you have no room). It stays on the radio when the radio is dropped or handed over. Radios come without one.

```sqf
player addItem "m3trs_m3tr_gpsAntenna";
```

## Ground spike antenna

All radios connect to ACRE2's [ground spike antenna](https://acre2.idi-systems.com/wiki/user/ground-spike-antenna) (VHF30108, with or without its mast), like ACRE2's own handhelds and manpacks: place the antenna, then ACE3 interaction on it > connect your radio. The radio then transmits and receives from the antenna, higher up and with its gain, which gives a fixed post more range without a vehicle. It keeps its own transmit power (MR3000P 5 W, MR3000U and MR3000H 10 W).

- Connecting takes the radio's antenna off, because the cable goes on the antenna connector: the antenna goes into your inventory (or on the ground if there's no room).
- While connected, no antenna can be attached.
- When the cable comes off (disconnected, picked up, or walked away too far), the radio has no antenna. Attach one again (*Radios* > the radio > *Antenna: none*, see above).

### SATCOM antennas from other mods

The radios also connect to these mods' antennas, which work like the ground spike antenna (connect, disconnect and the points above are the same). Nothing to set up: the compatibility is loaded only when the mod is.

| Mod | Antenna |
|---|---|
| [[AZM-9GU] Satcom for ACRE2](https://steamcommunity.com/sharedfiles/filedetails/?id=3670774478) | [AZM-9GU] SatCom ACRE |
| [CTB ACRE UHF SATCOM Antenna](https://steamcommunity.com/sharedfiles/filedetails/?id=3733192126) | CTB Portable UHF SATCOM Antenna |

How far a radio reaches on them is set by those mods.
