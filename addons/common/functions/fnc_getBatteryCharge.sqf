#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns the charge of the battery in a radio. The radio data only stores the charge at the
 * time of the last change ("battery": [item, charge, CBA_missionTime]); a radio that is on, not
 * in a rack and has a battery drains it from then on. So the charge never needs ticking or
 * syncing while nothing changes.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Radio data <HASH>
 *
 * Return Value:
 * Charge 0-1, -1 without a battery <NUMBER>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1", _radioData] call m3trs_common_fnc_getBatteryCharge
 *
 * Public: No
 */

params ["_radioId", "_radioData"];

(_radioData getVariable ["battery", ["", 0, 0]]) params ["_battery", "_charge", "_time"];
if (_battery == "") exitWith {-1};
if (!GVAR(batteries) || {(_radioData getVariable ["radioOn", 0]) == 0} || {(_radioData getVariable ["rackPower", 0]) > 0}) exitWith {_charge};

(_charge - (CBA_missionTime - _time) / ([_radioId] call FUNC(getBatteryLife))) max 0
