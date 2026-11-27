#include "..\script_component.hpp"
/*
 * Author: Andx
 * TRS radios have no loudspeaker mode yet. ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data <ANY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * false <BOOL>
 *
 * Example:
 * ["acre_trs_mr3000p_id_1", "isExternalAudio", nil, _radioData] call trs_common_fnc_isExternalAudio
 *
 * Public: No
 */

false
