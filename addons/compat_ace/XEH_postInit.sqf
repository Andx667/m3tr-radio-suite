#include "script_component.hpp"

if (!hasInterface) exitWith {};

// Self interaction > Equipment > Radio Antennas > <radio> > remove / attach
private _action = [
    QGVAR(antennas),
    LLSTRING(Antennas),
    "",
    {},
    {(call FUNC(getCarriedRadios)) isNotEqualTo []},
    {call FUNC(radioActions)}
] call ace_interact_menu_fnc_createAction;
["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _action, true] call ace_interact_menu_fnc_addActionToClass;
