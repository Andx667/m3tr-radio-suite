#include "..\script_component.hpp"
/*
 * Author: Andx
 * Unmounts a radio from a M3TRS rack: the radio goes back to its own transmit power, and the rack object's model stops showing it (fnc_rackShowRadio, fnc_updateDisplay). ACRE2 rack interface.
 *
 * Arguments:
 * 0: Rack ID <STRING>
 * 1: Event name <STRING>
 * 2: Radio ID <STRING>
 * 3: Rack data <HASH>
 * 4: Event came from another machine <BOOL> (default: false)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_m3trs_m3tr_vehicle_id_1", "unmountRadio", "acre_m3trs_m3tr_id_1"] call m3trs_common_fnc_rackUnmountRadio
 *
 * Public: No
 */

params ["_rackId", "", "_radioId", "", ["_remote", false]];

// The object's model may show the radio (the radio station): its display goes dark locally on every
// machine (this event runs on each), animateSource is global
if (hasInterface) then {
    private _object = [_rackId] call acre_sys_rack_fnc_getVehicleFromRack;
    if (!isNull _object) then {[_object, false] call FUNC(updateDisplay)};
};

// ACRE2 runs this event on every machine; radio states are synced, so only the machine where
// the radio was unmounted sets them.
if (_remote) exitWith {};

[_rackId, false] call FUNC(rackShowRadio);

// Back on its battery from now on
[_radioId] call FUNC(updateBattery);
[_radioId, "setStateCritical", ["rackPower", 0]] call acre_sys_data_fnc_dataEvent;
