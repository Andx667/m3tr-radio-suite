# Antennas

Each radio comes with its own antenna fitted. Antennas can be taken off and swapped, and the antenna changes how far the radio reaches.

!!! info "Requirements"
    Swapping antennas is done through the [ACE3](https://github.com/acemod/ACE3) interaction menu. Without ACE3, radios keep their own antenna.

| Antenna | Classname | Length | Fitted to |
|---|---|---|---|
| MR3000P Antenna | `m3trs_mr3000p_antenna` | about 0.4 m | MR3000P |
| M3TR Antenna | `m3trs_m3tr_antenna` | about 0.75 m | MR3000U, MR3000H |

Both antennas fit all radios. The longer M3TR antenna gives an MR3000P more range; the short antenna gives a manpack less.

## Swapping

Open ACE3 self interaction (default <kbd>Ctrl</kbd>+<kbd>Win</kbd>) > *Radios* (ACRE2's radio menu) > your radio > *Antenna: ...*. It shows the fitted antenna, and inside:

- *Remove ...* takes the fitted antenna off and puts it in your inventory (on the ground if you have no room).
- *Attach ...* / *Swap to ...* fits an antenna you carry. A fitted antenna goes back to your inventory.

Spare antennas are ordinary items: carry them in your inventory, crates or the Arsenal.

## Without an antenna

A radio without an antenna still works, but only at very short range: it transmits with a few milliwatts and only hears strong, close signals.

A radio mounted in a [vehicle rack](racks.md) uses the vehicle's antenna, so its own antenna doesn't matter while it is mounted.

## Ground spike antenna

All radios connect to ACRE2's [ground spike antenna](https://acre2.idi-systems.com/wiki/user/ground-spike-antenna) (VHF30108, with or without its mast), like ACRE2's own handhelds and manpacks: place the antenna, then ACE3 interaction on it > connect your radio. The radio then transmits and receives from the antenna, higher up and with its gain, which gives a fixed post more range without a vehicle. It keeps its own transmit power (MR3000P 5 W, MR3000U and MR3000H 10 W).

- Connecting takes the radio's antenna off, because the cable goes on the antenna connector: the antenna goes into your inventory (or on the ground if there's no room).
- While connected, no antenna can be attached.
- When the cable comes off (disconnected, picked up, or walked away too far), the radio has no antenna. Attach one again (*Radios* > the radio > *Antenna: none*, see above).
