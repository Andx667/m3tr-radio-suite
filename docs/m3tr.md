# M3TR

A military manpack transceiver on its battery, with a long whip antenna.

!!! note "In development"
    The M3TR is currently an inventory item and a decoration object. It doesn't work as a radio yet.

## Inventory items

| Classname | Name | Mass |
|---|---|---|
| `trs_m3tr` | M3TR | 120 |
| `trs_m3tr_battery` | M3TR Battery | 40 |
| `trs_m3tr_antenna` | M3TR Whip Antenna | 5 |

They are available in the Arsenal and can be added to units and containers by script:

```sqf
player addItem "trs_m3tr";
_crate addItemCargoGlobal ["trs_m3tr_battery", 4];
```

The battery and antenna are separate items for now. Fitting them to the radio comes later.

## Placing it

| Classname | Where to find it |
|---|---|
| `trs_m3tr_prop` | Eden and Zeus: *Things > Electronics > M3TR* |

It can also be created by script:

```sqf
private _radio = createVehicle ["trs_m3tr_prop", getPosATL player, [], 0, "CAN_COLLIDE"];
```

The object is a physics item. It falls and tumbles like other small vanilla items.
