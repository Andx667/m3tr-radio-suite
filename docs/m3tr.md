# M3TR

A military manpack transceiver on its battery, with a long whip antenna.

!!! note "In development"
    The M3TR is currently a decoration object only. It doesn't work as a radio yet.

## Placing it

| Classname | Where to find it |
|---|---|
| `trs_m3tr_prop` | Eden and Zeus: *Things > Electronics > M3TR* |

It can also be created by script:

```sqf
private _radio = createVehicle ["trs_m3tr_prop", getPosATL player, [], 0, "CAN_COLLIDE"];
```

The object is a physics item. It falls and tumbles like other small vanilla items.
