#include "..\script_component.hpp"
/*
 * Author: Andx
 * Children of a radio in the Radio Antennas action: remove the fitted antenna, and fit each kind of M3TRS antenna the player carries (swapping out the fitted one).
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Child actions <ARRAY>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1"] call m3trs_antennas_fnc_antennaActions
 *
 * Public: No
 */

params ["_radioId"];

// The cable of ACRE2's ground spike antenna is on the antenna connector (see common's onGroundSpike)
private _groundSpike = [_radioId, "getState", "externalAntennaConnected"] call acre_sys_data_fnc_dataEvent;
if (!isNil "_groundSpike" && {_groundSpike select 0}) exitWith {[]};

private _fitted = [_radioId, "getState", "antenna"] call acre_sys_data_fnc_dataEvent;
if (isNil "_fitted") then {_fitted = ""};
private _actions = [];

if (_fitted != "") then {
    private _name = format [LLSTRING(RemoveAntenna), getText (configFile >> "CfgWeapons" >> _fitted >> "displayName")];
    private _action = [QGVAR(remove), _name, getText (configFile >> "CfgWeapons" >> _fitted >> "picture"), {
        params ["", "", "_radioId"];
        [_radioId, ACE_player] call EFUNC(common,removeAntenna);
    }, {true}, {}, _radioId] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], ACE_player];
};

private _carried = (items ACE_player) arrayIntersect (items ACE_player);
{
    private _config = configFile >> "CfgWeapons" >> _x;
    private _text = [LLSTRING(AttachAntenna), LLSTRING(SwapAntenna)] select (_fitted != "");
    private _action = [format [QGVAR(attach_%1), _x], format [_text, getText (_config >> "displayName")], getText (_config >> "picture"), {
        params ["", "", "_params"];
        _params params ["_radioId", "_antenna"];
        [_radioId, ACE_player, _antenna] call EFUNC(common,attachAntenna);
    }, {true}, {}, [_radioId, _x]] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], ACE_player];
} forEach (_carried select {getNumber (configFile >> "CfgAcreComponents" >> _x >> "m3trs_isAntenna") == 1});

_actions
