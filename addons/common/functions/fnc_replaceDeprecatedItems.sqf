#include "..\script_component.hpp"
/*
 * Author: Andx
 * Replaces deprecated radio items in a unit's inventory with their successor, in the same
 * container. A deprecated radio item (m3trs_replacedBy in its CfgWeapons class) is not an ACRE2
 * radio (acre_hasUnique = 0): ACRE2 only takes a radio item once it gave it an ID and finds the
 * ID's base class in the inventory, so the item itself has to be swapped. Racks don't need this:
 * ACRE2 resolves their mountedRadio through acre_baseClass.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call m3trs_common_fnc_replaceDeprecatedItems
 *
 * Public: No
 */

params ["_unit"];

if (GVAR(replacedItems) isEqualTo []) exitWith {};
private _items = items _unit;

{
    _x params ["_old", "_new"];
    if !(_old in _items) then {continue};
    for "_i" from 1 to ({_x == _old} count uniformItems _unit) do {
        _unit removeItemFromUniform _old;
        _unit addItemToUniform _new;
    };
    for "_i" from 1 to ({_x == _old} count vestItems _unit) do {
        _unit removeItemFromVest _old;
        _unit addItemToVest _new;
    };
    for "_i" from 1 to ({_x == _old} count backpackItems _unit) do {
        _unit removeItemFromBackpack _old;
        _unit addItemToBackpack _new;
    };
    WARNING_2("Deprecated radio %1 replaced with %2, use the new classname",_old,_new);
} forEach GVAR(replacedItems);
