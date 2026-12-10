# Vehicle Racks

Vehicle racks let crews use an MR3000P, MR3000U or MR3000H mounted in a vehicle: more transmit power and the vehicle's antenna. They use ACRE2's rack system, so mounting, seats, intercom and transmitting work like ACRE2's own racks.

!!! info "Requirements"
    ACRE2's rack interaction (mounting and unmounting radios, using a rack from a seat) needs the [ACE3](https://github.com/acemod/ACE3) interaction menu.

## Racks

One rack, `ACRE_M3TRS_VEHICLE` ("Vehicle Radio Rack"), takes all three radios:

| Mounted radio | Transmit power | Radio window |
|---|---|---|
| MR3000U, MR3000H (`ACRE_M3TRS_MR3000U`, `ACRE_M3TRS_MR3000H`), in the rack's mount with amplifier | 50 W | The radio in its vehicle mount, next to the amplifier |
| MR3000P (`ACRE_M3TRS_MR3000P`), in a vehicle adapter | 10 W | The MR3000P's normal window |

The manpacks' mode switch in the vehicle mount works as on the carried radio, including the receive-only RX position, see [MR3000U and MR3000H](m3tr.md).

The rack uses ACRE2's vehicle antenna (2.7 m vehicle whip), unless the vehicle's rack entry gives other antennas (`defaultComponents[]` in `AcreRacks`, or the components argument of `acre_api_fnc_addRackToVehicle`). A radio taken out of the rack goes back to its own power (MR3000U and MR3000H 10 W, MR3000P 5 W) and antenna.

With [batteries](batteries.md) enabled, a mounted radio runs on vehicle power and the rack charges its battery (2 hours from empty by default, a CBA setting).

The rack classname starts with `ACRE` because ACRE2 only tracks racks and radios with that prefix.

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
                componentName = "ACRE_M3TRS_VEHICLE";
                allowedPositions[] = {"driver", "commander"};
                mountedRadio = "ACRE_M3TRS_MR3000U";            // Mounted from the start; "" for an empty rack
                isRadioRemovable = 1;
                intercom[] = {"intercom_1"};
            };
        };
    };
};
```

Add `"m3trs_m3tr"` (the addon with the rack) to your `requiredAddons[]`. Use a compat addon if this mod is optional for yours.

### In a mission

ACRE2's API adds racks at mission time. Run it on the server. The third argument forces the vehicle's rack initialisation: ACRE2 otherwise initialises racks only when someone gets in, and refuses to add racks to a vehicle before that. The fourth argument picks the player who sets the rack up; `{true}` takes any. Without it ACRE2 logs a warning in the RPT for every rack on vehicles without a rack preset.

```sqf
// A rack with an MR3000U mounted, for driver and commander
[_vehicle, ["ACRE_M3TRS_VEHICLE", "Radio", "Rad", false, ["driver", "commander"], [], "ACRE_M3TRS_MR3000U", [], ["intercom_1"]], true, {true}] call acre_api_fnc_addRackToVehicle;
```

The initialisation isn't finished right away. To add more racks to the same vehicle, wait for it instead of forcing it again; a rack added before it is finished is refused:

```sqf
// A second, empty rack for the driver and front passenger
[{
    [_this] call acre_api_fnc_areVehicleRacksInitialized
}, {
    [_this, ["ACRE_M3TRS_VEHICLE", "Dash", "Dash", true, ["driver", ["cargo", 0]], [], "", [], []], false, {true}] call acre_api_fnc_addRackToVehicle;
}, _vehicle] call CBA_fnc_waitUntilAndExecute;
```

The rack arguments are ACRE2's: rack class, name, short name, radio removable, allowed positions, disabled positions, mounted radio, components, intercoms.

## Radio station

The radio station is a placeable M3TR vehicle mount, for a command post, a base or a checkpoint. Find it in Eden and Zeus under *Things > Electronics*:

| Classname | Name | Radio |
|---|---|---|
| `m3trs_m3tr_station` | M3TR Radio Station | An MR3000U mounted |
| `m3trs_m3tr_station_empty` | M3TR Radio Station (Empty) | None: players mount their own |

Or create it by script:

```sqf
private _station = createVehicle ["m3trs_m3tr_station", getPosATL player, [], 0, "CAN_COLLIDE"];
```

- It has one vehicle rack (*Mount*): a mounted radio gets the vehicle antenna and the rack's power, like in a vehicle (manpacks 50 W, MR3000P 10 W).
- Anyone on foot within 10 m can use it: ACE3 interaction on the station > *Racks*, then use the radio like a vehicle's.
- The radio can be taken out, and any M3TR radio can be mounted, through the same *Racks* menu. The model shows the manpack in the mount while one is mounted; the MR3000P goes in a vehicle adapter that isn't shown, so the mount looks empty while it works.
- Switch its radio to the loudspeaker on the AUDIO menu page so everyone at the station hears the net.
- Its rack sets itself up once the first player is in the mission. Its channels come from that player's preset, like a vehicle's racks.
- Its display is lit while its radio is on, so you can see from a distance whether the station is switched on.

## Using a rack

- Mount and unmount radios through ACE3's interaction menu, as with ACRE2's racks.
- From an allowed seat, use the rack's radio like your own: select it, open it with ACRE2's *Open radio* key and talk with PTT.
- The MR3000U and MR3000H open a wide window showing them in the rack's vehicle mount. Their knobs, keys and display work like in their own window.
