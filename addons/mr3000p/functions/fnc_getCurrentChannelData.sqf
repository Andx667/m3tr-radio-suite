#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns the data of the selected channel. ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data <ANY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * Channel data <HASH>
 *
 * Example:
 * ["acre_trs_mr3000p_id_1", "getCurrentChannelData", nil, _radioData] call trs_mr3000p_fnc_getCurrentChannelData
 *
 * Public: No
 */

params ["", "", "", "_radioData"];

(_radioData getVariable ["channels", []]) param [_radioData getVariable ["currentChannel", 0]]
