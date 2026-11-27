#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns the CfgAcreComponents class of a radio, from its unique radio ID. Cached per ID,
 * because reception asks for it many times a second.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Radio component config <CONFIG>
 *
 * Example:
 * ["acre_trs_mr3000p_id_1"] call trs_common_fnc_getRadioConfig
 *
 * Public: No
 */

params ["_radioId"];

GVAR(radioConfigs) getOrDefaultCall [_radioId, {
    configFile >> "CfgAcreComponents" >> getText (configFile >> "CfgWeapons" >> _radioId >> "acre_baseClass")
}, true]
