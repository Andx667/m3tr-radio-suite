#include "..\script_component.hpp"
/*
 * Author: Andx
 * ANT status page of the radio menu: the fitted antenna, none (very short range), the vehicle's
 * antenna in a rack, or ACRE2's ground spike antenna. See menuHome for the events.
 *
 * Arguments:
 * 0: Event, "render" or "key" <STRING>
 *
 * Return Value:
 * LCD fields for "render" <HASHMAP>, false for "key" (uses no keys) <BOOL>
 *
 * Example:
 * ["render"] call m3trs_common_fnc_menuAntenna
 *
 * Public: No
 */

params ["_event"];

if (_event == "key") exitWith {false};

private _radioId = GVAR(currentRadioId);
private _rackPower = [_radioId, "getState", "rackPower"] call acre_sys_data_fnc_dataEvent;
private _antenna = [_radioId, "getState", "antenna"] call acre_sys_data_fnc_dataEvent;
// Without the state the radio still has its own antenna
if (isNil "_antenna") then {_antenna = getText (([_radioId] call FUNC(getRadioConfig)) >> "m3trs_antenna")};
// The radio's own antenna is off while ACRE2's ground spike antenna is connected (see onGroundSpike)
private _groundSpike = [_radioId, "getState", "externalAntennaConnected"] call acre_sys_data_fnc_dataEvent;

private _lines = switch (true) do {
    case (!isNil "_rackPower" && {_rackPower > 0}): {["RACK", "VEHICLE ANTENNA"]};
    case (!isNil "_groundSpike" && {_groundSpike select 0}): {["EXTERNAL", "GROUND SPIKE"]};
    case (_antenna == ""): {["NONE", "SHORT RANGE ONLY"]};
    default {["FITTED", toUpper getText (configFile >> "CfgWeapons" >> _antenna >> "displayName")]};
};

createHashMapFromArray [
    ["title", "ANTENNA"],
    ["line1", _lines select 0],
    ["line2", _lines select 1],
    ["hint", ""]
]
