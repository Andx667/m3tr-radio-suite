#include "..\script_component.hpp"
/*
 * Author: Andx
 * Lets the radio change incoming signal data. M3TRS radios keep it unchanged. ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data Signal data <ARRAY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * Signal data <ARRAY>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1", "handleSignalData", nil, _radioData] call m3trs_common_fnc_handleSignalData
 *
 * Public: No
 */

params ["", "", "_eventData"];

_eventData
