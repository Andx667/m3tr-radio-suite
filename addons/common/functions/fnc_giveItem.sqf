#include "..\script_component.hpp"
/*
 * Author: Andx
 * Gives an item to a unit, or drops it at the unit's feet if there is no room.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Item <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "trs_mr3000p_antenna"] call trs_common_fnc_giveItem
 *
 * Public: No
 */

params ["_unit", "_item"];

if (_unit canAdd _item) exitWith {
    _unit addItem _item;
};

private _holder = createVehicle ["GroundWeaponHolder", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_holder setPosATL getPosATL _unit;
_holder addItemCargoGlobal [_item, 1];
