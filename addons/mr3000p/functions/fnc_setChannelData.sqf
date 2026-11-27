#include "..\script_component.hpp"
/*
 * Author: Andx
 * Channel programming isn't supported: the MR3000P uses its preset channels. ACRE2 radio interface.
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
 * ["acre_trs_mr3000p_id_1", "setChannelData", nil, _radioData] call trs_mr3000p_fnc_setChannelData
 *
 * Public: No
 */

TRACE_1("setChannelData ignored",_this);
