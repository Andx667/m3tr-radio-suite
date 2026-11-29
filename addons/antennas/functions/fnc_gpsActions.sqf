#include "..\script_component.hpp"
/*
 * Author: Andx
 * Child actions of a radio's GPS entry: remove the plugged-in GPS antenna, or plug in the one the
 * radio takes (m3trs_gpsAntenna) if the player carries it.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * ACE3 child actions <ARRAY>
 *
 * Example:
 * ["acre_m3trs_mr3000u_id_1"] call m3trs_antennas_fnc_gpsActions
 *
 * Public: No
 */

params ["_radioId"];

private _attached = [_radioId, "getState", "gpsAntenna"] call acre_sys_data_fnc_dataEvent;
if (isNil "_attached") then {_attached = ""};
private _item = [_attached, getText (([_radioId] call EFUNC(common,getRadioConfig)) >> "m3trs_gpsAntenna")] select (_attached == "");
private _config = configFile >> "CfgWeapons" >> _item;

if (_attached != "") exitWith {
    private _action = [QGVAR(removeGps), format [LLSTRING(RemoveAntenna), getText (_config >> "displayName")], getText (_config >> "picture"), {
        params ["", "", "_radioId"];
        [_radioId, ACE_player] call EFUNC(common,removeGpsAntenna);
    }, {true}, {}, _radioId] call ace_interact_menu_fnc_createAction;
    [[_action, [], ACE_player]]
};
if !(_item in (items ACE_player)) exitWith {[]};

private _action = [QGVAR(attachGps), format [LLSTRING(AttachAntenna), getText (_config >> "displayName")], getText (_config >> "picture"), {
    params ["", "", "_radioId"];
    [_radioId, ACE_player] call EFUNC(common,attachGpsAntenna);
}, {true}, {}, _radioId] call ace_interact_menu_fnc_createAction;
[[_action, [], ACE_player]]
