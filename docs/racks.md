# Vehicle Racks

Vehicle racks let crews use an MR3000P or M3TR mounted in a vehicle: more transmit power and the vehicle's antenna. They use ACRE2's rack system, so mounting, seats, intercom and transmitting work like ACRE2's own racks.

!!! note "In development"
    The racks are new and not yet tested in multiplayer.

!!! info "Requirements"
    ACRE2's rack interaction (mounting and unmounting radios, using a rack from a seat) needs the [ACE3](https://github.com/acemod/ACE3) interaction menu.

## Racks

| Rack classname | Takes | Transmit power | Radio window |
|---|---|---|---|
| `ACRE_TRS_M3TR_VEHICLE` | M3TR (`ACRE_TRS_M3TR`) | 50 W | The M3TR in its vehicle installation, next to the amplifier |
| `ACRE_TRS_MR3000P_VEHICLE` | MR3000P (`ACRE_TRS_MR3000P`) | 10 W | The MR3000P's normal window |

Both use ACRE2's vehicle antenna. A radio taken out of the rack goes back to its own power (M3TR 20 W, MR3000P 5 W) and antenna.

The rack classnames start with `ACRE` because ACRE2 only tracks racks and radios with that prefix.

## Adding racks to vehicles

This mod adds no racks to any vehicle; ACRE2's own racks stay as they are. Vehicle mods and missions add ours.

### In a vehicle's config

ACRE2 reads racks from the vehicle's `AcreRacks` class. See [ACRE2's vehicle rack documentation](https://acre2.idi-systems.com/wiki/frameworks/vehicle-racks) for all entries and seat names.

```cpp
class CfgVehicles {
    class Car_F;
    class MyVehicle: Car_F {
        class AcreRacks {
            class Rack_1 {
                displayName = "Dash";                      // Shown in the interaction menu
                shortName = "Dash";                        // Shown on the HUD, max. 5 characters
                componentName = "ACRE_TRS_M3TR_VEHICLE";
                allowedPositions[] = {"driver", "commander"};
                mountedRadio = "ACRE_TRS_M3TR";            // Mounted from the start; "" for an empty rack
                isRadioRemovable = 1;
                intercom[] = {"intercom_1"};
            };
        };
    };
};
```

Add `"trs_m3tr"` or `"trs_mr3000p"` (the addon of the rack you use) to your `requiredAddons[]`. Use a compat addon if this mod is optional for yours.

### In a mission

ACRE2's API adds racks at mission time. Run it on the server. The third argument forces the vehicle's rack initialisation: ACRE2 otherwise initialises racks only when someone gets in, and refuses to add racks to a vehicle before that.

```sqf
// An M3TR installation with the radio mounted, for driver and commander
[_vehicle, ["ACRE_TRS_M3TR_VEHICLE", "Radio", "Rad", false, ["driver", "commander"], [], "ACRE_TRS_M3TR", [], ["intercom_1"]], true] call acre_api_fnc_addRackToVehicle;
```

The initialisation isn't finished right away. To add more racks to the same vehicle, wait for it instead of forcing it again; a rack added before it is finished is refused:

```sqf
// A second rack: an empty MR3000P adapter for the driver and front passenger
[{
    [_this] call acre_api_fnc_areVehicleRacksInitialized
}, {
    [_this, ["ACRE_TRS_MR3000P_VEHICLE", "Dash", "Dash", true, ["driver", ["cargo", 0]], [], "", [], []], false] call acre_api_fnc_addRackToVehicle;
}, _vehicle] call CBA_fnc_waitUntilAndExecute;
```

The rack arguments are ACRE2's: rack class, name, short name, radio removable, allowed positions, disabled positions, mounted radio, components, intercoms.

## Using a rack

- Mount and unmount radios through ACE3's interaction menu, as with ACRE2's racks.
- From an allowed seat, use the rack's radio like your own: select it, open it with ACRE2's *Open radio* key and talk with PTT.
- The M3TR opens a wide window showing it in its vehicle installation. Its knobs work like in the M3TR window.
