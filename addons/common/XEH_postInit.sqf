#include "script_component.hpp"

if (!hasInterface) exitWith {};

// ACRE2's generic radio sounds, used for PTT, reception and knob clicks
{
    [_x] call acre_sys_sounds_fnc_loadSound;
} forEach ["Acre_GenericBeep", "Acre_GenericClick", "Acre_GenericClickOn", "Acre_GenericClickOff"];
