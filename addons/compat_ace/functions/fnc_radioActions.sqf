#include "..\script_component.hpp"
/*
 * Author: Andx
 * Children of the Radio Antennas action: one entry per carried TRS radio.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Child actions <ARRAY>
 *
 * Example:
 * call trs_compat_ace_fnc_radioActions
 *
 * Public: No
 */

(call FUNC(getCarriedRadios)) apply {
    private _config = configFile >> "CfgWeapons" >> _x;
    private _name = format ["%1 (%2)", getText (_config >> "displayName"), getNumber (_config >> "acre_uniqueId")];
    private _action = [_x, _name, getText (_config >> "picture"), {}, {true}, {
        params ["", "", "_radioId"];
        [_radioId] call FUNC(antennaActions)
    }, _x] call ace_interact_menu_fnc_createAction;
    [_action, [], ACE_player]
}
