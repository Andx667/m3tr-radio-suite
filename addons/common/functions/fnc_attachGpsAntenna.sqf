#include "..\script_component.hpp"
/*
 * Author: Andx
 * Plugs the radio's GPS antenna (m3trs_gpsAntenna in its config) from a unit's inventory into its
 * GPS socket. The radio's GPS then has a fix (getGpsPosition). Run where the unit is local.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Unit <OBJECT>
 *
 * Return Value:
 * Attached <BOOL>
 *
 * Example:
 * ["acre_m3trs_mr3000u_id_1", player] call m3trs_common_fnc_attachGpsAntenna
 *
 * Public: No
 */

params ["_radioId", "_unit"];

private _item = getText (([_radioId] call FUNC(getRadioConfig)) >> "m3trs_gpsAntenna");
if (_item == "" || {!(_item in (items _unit))}) exitWith {false};
private _attached = [_radioId, "getState", "gpsAntenna"] call acre_sys_data_fnc_dataEvent;
if (!isNil "_attached" && {_attached != ""}) exitWith {false};

_unit removeItem _item;
[_radioId, "setState", ["gpsAntenna", _item]] call acre_sys_data_fnc_dataEvent;
true
