#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns how long a full battery lasts in a radio that is switched on, from its CBA setting.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Battery life in seconds <NUMBER>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1"] call m3trs_common_fnc_getBatteryLife
 *
 * Public: No
 */

params ["_radioId"];

private _config = [_radioId] call FUNC(getRadioConfig);
3600 * (missionNamespace getVariable [format [QGVAR(batteryLife_%1), configName _config], getNumber (_config >> "m3trs_batteryLife")])
