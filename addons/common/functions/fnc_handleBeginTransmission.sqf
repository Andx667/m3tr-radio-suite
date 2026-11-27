#include "..\script_component.hpp"
/*
 * Author: Andx
 * Called when another radio starts transmitting on this radio's frequency. ACRE2 radio interface.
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
 * ["acre_m3trs_mr3000p_id_1", "handleBeginTransmission", nil, _radioData] call m3trs_common_fnc_handleBeginTransmission
 *
 * Public: No
 */

true
