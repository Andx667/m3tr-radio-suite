#include "..\script_component.hpp"
/*
 * Author: Andx
 * GPS page of the radio menu: the grid and altitude the radio's GPS reports (getGpsPosition), or
 * that it has no fix because the GPS antenna isn't plugged in. No keys. See menuHome for the events.
 *
 * Arguments:
 * 0: Event, "render" or "key" <STRING>
 *
 * Return Value:
 * LCD fields for "render" <HASHMAP>, whether the key was used for "key" <BOOL>
 *
 * Example:
 * ["render"] call m3trs_common_fnc_menuGps
 *
 * Public: No
 */

params ["_event"];

if (_event == "key") exitWith {false};

private _position = [GVAR(currentRadioId)] call FUNC(getGpsPosition);
private _lines = if (_position isEqualTo []) then {
    ["NO FIX", "NO GPS ANTENNA"]
} else {
    ["GRID " + mapGridPosition ASLToAGL _position, format ["ALT %1 M", round (_position select 2)]]
};

createHashMapFromArray [
    ["title", "GPS"],
    ["line1", _lines select 0],
    ["line2", _lines select 1],
    ["hint", ""]
]
