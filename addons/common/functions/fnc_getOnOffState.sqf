#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns whether the radio is on. ACRE2 radio interface. With batteries enabled, a radio that is
 * switched on is still off while its battery is empty or taken out.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data <ANY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * 1 if on, 0 if off <NUMBER>
 *
 * Example:
 * ["acre_trs_mr3000p_id_1", "getOnOffState", nil, _radioData] call trs_common_fnc_getOnOffState
 *
 * Public: No
 */

params ["_radioId", "", "", "_radioData"];

private _on = _radioData getVariable ["radioOn", 0];
if (_on == 0 || {!GVAR(batteries)}) exitWith {_on};
parseNumber (([_radioId, _radioData] call FUNC(getBatteryCharge)) > 0)
