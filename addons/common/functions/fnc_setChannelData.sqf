#include "..\script_component.hpp"
/*
 * Author: Andx
 * Channel programming isn't supported: M3TRS radios use their preset channels. ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data <ANY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1", "setChannelData", nil, _radioData] call m3trs_common_fnc_setChannelData
 *
 * Public: No
 */

TRACE_1("setChannelData ignored",_this);
