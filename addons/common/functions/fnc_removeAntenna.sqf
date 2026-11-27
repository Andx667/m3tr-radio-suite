#include "..\script_component.hpp"
/*
 * Author: Andx
 * Takes the antenna off a unit's M3TRS radio and gives it to the unit (or drops it if there is no room). The radio then only works at very short range. Run where the unit is local.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Unit <OBJECT>
 *
 * Return Value:
 * Removed <BOOL>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1", player] call m3trs_common_fnc_removeAntenna
 *
 * Public: No
 */

params ["_radioId", "_unit"];

private _antenna = [_radioId, "getState", "antenna"] call acre_sys_data_fnc_dataEvent;
if (isNil "_antenna" || {_antenna == ""}) exitWith {false};

// The ACRE2 antenna component stays on the connector: ACRE2's signal code needs one. The radio's
// antenna state makes it a very short range radio instead (see applyTransmitPower).
[_radioId, "setState", ["antenna", ""]] call acre_sys_data_fnc_dataEvent;
[_unit, _antenna] call FUNC(giveItem);
true
