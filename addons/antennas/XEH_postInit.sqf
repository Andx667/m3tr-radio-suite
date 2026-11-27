#include "script_component.hpp"

if (!hasInterface) exitWith {};

// The antenna entries sit in ACRE2's radio menu (self interaction > Radios > <radio>). ACRE2 builds
// that menu dynamically and names each radio's entry after its ID, so each carried radio gets an
// object action on the player at that path. Added when the inventory or the player unit changes.
["loadout", {
    params ["_unit"];
    [_unit] call FUNC(addRadioActions);
}] call CBA_fnc_addPlayerEventHandler;

["unit", {
    params ["_unit"];
    [_unit] call FUNC(addRadioActions);
}, true] call CBA_fnc_addPlayerEventHandler;
