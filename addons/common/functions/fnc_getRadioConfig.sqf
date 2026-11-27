#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns the CfgAcreComponents class of a radio or rack, from its unique ID (radio IDs are
 * CfgWeapons classes, rack IDs CfgVehicles classes). Cached per ID, because reception asks for
 * it many times a second.
 *
 * Arguments:
 * 0: Radio or rack ID <STRING>
 *
 * Return Value:
 * Radio or rack component config <CONFIG>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1"] call m3trs_common_fnc_getRadioConfig
 *
 * Public: No
 */

params ["_radioId"];

GVAR(radioConfigs) getOrDefaultCall [_radioId, {
    private _class = configFile >> "CfgWeapons" >> _radioId;
    if (!isClass _class) then {_class = configFile >> "CfgVehicles" >> _radioId};
    configFile >> "CfgAcreComponents" >> getText (_class >> "acre_baseClass")
}, true]
