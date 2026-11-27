#include "..\script_component.hpp"
/*
 * Author: Andx
 * Called when the radio dialog closes. ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data <ANY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * true <BOOL>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1", "closeGui", nil, _radioData] call m3trs_common_fnc_closeGui
 *
 * Public: No
 */

params ["_radioId"];

[_radioId, false] call acre_sys_radio_fnc_setRadioOpenState;
GVAR(currentRadioId) = "";
true
