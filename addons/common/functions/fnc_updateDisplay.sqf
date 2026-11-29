#include "..\script_component.hpp"
/*
 * Author: Andx
 * Lights or darkens the display on an object's model (the M3TR radio station) for this machine
 * only: its hidden selection 0 gets the config's m3trs_displayLit[] {texture, material} while
 * on, its hiddenSelectionsTextures / hiddenSelectionsMaterials while off. Every machine runs it
 * from setOnOffState (ACRE2 replays that event everywhere) and from initDisplay, so nothing is
 * sent over the network.
 *
 * Arguments:
 * 0: Object with a lit display <OBJECT>
 * 1: Radio on <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, true] call m3trs_common_fnc_updateDisplay
 *
 * Public: No
 */

params ["_object", "_on"];

private _config = configOf _object;
private _lit = getArray (_config >> "m3trs_displayLit");
if (_lit isEqualTo []) exitWith {};

if (_on) then {
    _object setObjectTexture [0, _lit select 0];
    _object setObjectMaterial [0, _lit select 1];
} else {
    _object setObjectTexture [0, getArray (_config >> "hiddenSelectionsTextures") select 0];
    _object setObjectMaterial [0, getArray (_config >> "hiddenSelectionsMaterials") select 0];
};
