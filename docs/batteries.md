# Batteries

Each radio comes with a full battery. With batteries enabled, the battery drains while the radio is switched on, and an empty radio switches off until its battery is swapped.

!!! info "Requirements"
    Batteries are off by default: enable them in the CBA settings. Batteries can be swapped in the radio window, or through the [ACE3](https://github.com/acemod/ACE3) interaction menu, which also lets you pick which battery.

| Battery | Classname | Fits | Battery life (default) |
|---|---|---|---|
| MR3000P Battery | `m3trs_mr3000p_battery` | MR3000P | 10 hours |
| M3TR Battery | `m3trs_m3tr_battery` | MR3000U, MR3000H | 12 hours |

Each radio only takes its own battery.

## Settings

*Options > Addon Options > M3TR Radio Suite > Batteries*:

| Setting | Default | |
|---|---|---|
| Batteries | off | Turns batteries on. Changing it needs a mission restart. |
| MR3000P battery life (hours) | 10 | How long a full battery lasts in a radio that is switched on and only receiving. |
| MR3000U battery life (hours) | 12 | The same for the MR3000U. |
| MR3000H battery life (hours) | 12 | The same for the MR3000H. |
| Charge time in a vehicle rack (hours) | 2 | How long a vehicle rack takes to charge an empty battery to full. 0: racks don't charge. |

The defaults are about the real radios'. Most missions are shorter: lower the battery life to make batteries matter.

!!! note "Accelerated time of day"
    Battery life and charge time count mission time, not the time of day. If the mission speeds up the day (`setTimeMultiplier`, e.g. the server's time acceleration), a battery still lasts the set hours of real time. With ×10 acceleration, a 10-hour battery lasts 100 in-game hours. To get a battery life in in-game hours, divide by the multiplier: about 1 hour for 10 in-game hours at ×10. `skipTime` doesn't drain or charge batteries either.

## How batteries drain

- A battery drains while its radio is switched on.
- Transmitting drains it faster: the MR3000P 5 times and the higher-power manpacks 8 times as fast as receiving.
- A radio that is switched off doesn't drain.
- A radio mounted in a [vehicle rack](racks.md) runs on vehicle power and doesn't drain either.

The charge shows on the radio's display: battery bars on the MR3000P, a battery gauge on the manpacks. Below 10% it blinks. When a battery runs empty, the radio switches off and you get a notification. It stays off until it gets a battery with charge left.

A radio left switched on boots again after its battery is put in or swapped, and so does an empty one when mounted in a vehicle rack. It can send and receive after 3 seconds; the loading screen lasts about 8 seconds.

## Charging in a vehicle rack

A radio mounted in a vehicle rack charges its battery, engine running or not: with the default setting, an empty battery is full after 2 hours, a half-empty one after 1. The battery bars on the display fill up, and the BAT menu page shows `CHARGING` and the charge, then `BATTERY FULL`. Batteries can only be swapped on carried radios: to charge a spare, put it in a radio, mount that, and take the radio out again once it's charged.

## Swapping

Open ACE3 self interaction (default <kbd>Ctrl</kbd>+<kbd>Win</kbd>) > *Radios* (ACRE2's radio menu) > your radio > *Battery: ...*. It shows the charge, and inside:

- *Remove battery* takes the battery out and puts it in your inventory (on the ground if you have no room). Without a battery the radio is off.
- *Insert battery* / *Swap to battery* puts in a battery you carry, one entry per charge level, fullest first. A battery already in the radio goes back to your inventory with its charge.

On the MR3000P, these open the radio window and you see the battery slide off and the new one slide on. Closing the window early still swaps the battery.

### In the radio window

- **MR3000P:** click the battery (the black block at the bottom) to take it out. Click the empty space where it was to put in the fullest battery you carry.
- **MR3000U, MR3000H:** the window doesn't show the battery. The round button left of the rotary switch (channel selector) is a quick change: it puts in the fullest battery you carry, also when the radio is off with an empty battery.

The tooltip shows what a click does. To put in a particular battery, use the ACE3 entries above.

## Spare batteries

A battery is a magazine: its round count is its charge in percent, and it keeps its charge when it is taken out, handed over or put in a crate. The inventory shows it like a partly used magazine.

```sqf
player addMagazine "m3trs_mr3000p_battery";            // full
player addMagazine ["m3trs_mr3000p_battery", 50];      // half charged
_crate addMagazineCargoGlobal ["m3trs_m3tr_battery", 4];
```

Spare batteries are charged in a radio mounted in a vehicle rack, see above.
