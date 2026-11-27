#include "..\script_component.hpp"
/*
 * Author: Andx
 * Switches the radio on or off. ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data 1 for on, 0 for off <NUMBER>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_trs_mr3000p_id_1", "setOnOffState", nil, _radioData] call trs_mr3000p_fnc_setOnOffState
 *
 * Public: No
 */

params ["", "", "_eventData", "_radioData"];

_radioData setVariable ["radioOn", _eventData];
