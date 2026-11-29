#include "..\script_component.hpp"
/*
 * Author: Andx
 * Unplugs the GPS antenna from a radio's GPS socket and gives it to a unit (or the ground, see
 * giveItem). The radio's GPS then has no fix, unless it is in a rack. Run where the unit is local.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Unit <OBJECT>
 *
 * Return Value:
 * Removed <BOOL>
 *
 * Example:
 * ["acre_m3trs_mr3000u_id_1", player] call m3trs_common_fnc_removeGpsAntenna
 *
 * Public: No
 */

params ["_radioId", "_unit"];

private _attached = [_radioId, "getState", "gpsAntenna"] call acre_sys_data_fnc_dataEvent;
if (isNil "_attached" || {_attached == ""}) exitWith {false};

[_radioId, "setState", ["gpsAntenna", ""]] call acre_sys_data_fnc_dataEvent;
[_unit, _attached] call FUNC(giveItem);
true
