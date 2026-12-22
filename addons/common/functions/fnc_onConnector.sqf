#include "..\script_component.hpp"
/*
 * Author: Andx
 * Click on a connector in the radio window, without ACE3: the antenna connector (IDC_ANTENNA)
 * takes the fitted antenna off, or fits the first M3TRS antenna the player carries; the GPS socket
 * (IDC_GPS) unplugs the GPS antenna, or plugs in the radio's if carried. Only for carried radios,
 * like the battery button (renderGui hides the buttons otherwise and sets their tooltips).
 *
 * Arguments:
 * 0: Button control <CONTROL>
 * 1: Mouse button <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_ctrl, 0] call m3trs_common_fnc_onConnector
 *
 * Public: No
 */

params ["_ctrl", "_button"];

private _radioId = GVAR(currentRadioId);
if (_button != 0 || {!(_radioId in ([acre_player] call FUNC(getCarriedRadios)))}) exitWith {};

private _done = if (ctrlIDC _ctrl == IDC_GPS) then {
    [_radioId, acre_player] call FUNC(removeGpsAntenna) || {[_radioId, acre_player] call FUNC(attachGpsAntenna)}
} else {
    [_radioId, acre_player] call FUNC(removeAntenna) || {
        private _carried = (items acre_player) select {getNumber (configFile >> "CfgAcreComponents" >> _x >> "m3trs_isAntenna") == 1};
        _carried isNotEqualTo [] && {[_radioId, acre_player, _carried select 0] call FUNC(attachAntenna)}
    }
};
if (_done) then {
    ["Acre_GenericClick", [0, 0, 0], [0, 0, 0], 1, false] call acre_sys_sounds_fnc_playSound;
    [] call FUNC(renderGui);
};
