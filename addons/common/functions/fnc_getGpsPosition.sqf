#include "..\script_component.hpp"
/*
 * Author: Andx
 * The position a radio's GPS reports: its own GPS is built in (m3trs_gpsBuiltIn), its GPS antenna
 * is plugged in (attachGpsAntenna), or it is in a rack and uses the vehicle antenna's GPS, as the
 * real manpacks do. Otherwise it has no fix. The position is the radio's object: its carrier, the
 * vehicle or the radio station.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Position ASL, [] without a fix <ARRAY>
 *
 * Example:
 * ["acre_m3trs_mr3000u_id_1"] call m3trs_common_fnc_getGpsPosition
 *
 * Public: No
 */

params ["_radioId"];

private _config = [_radioId] call FUNC(getRadioConfig);
private _fix = getNumber (_config >> "m3trs_gpsBuiltIn") == 1 || {
    private _attached = [_radioId, "getState", "gpsAntenna"] call acre_sys_data_fnc_dataEvent;
    !isNil "_attached" && {_attached != ""}
} || {
    private _rackPower = [_radioId, "getState", "rackPower"] call acre_sys_data_fnc_dataEvent;
    !isNil "_rackPower" && {_rackPower > 0}
};
if (!_fix) exitWith {[]};

private _object = [_radioId] call acre_sys_radio_fnc_getRadioObject;
if (isNull _object) exitWith {[]};
getPosASL _object
