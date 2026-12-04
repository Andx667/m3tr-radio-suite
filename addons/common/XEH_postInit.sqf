#include "script_component.hpp"

// ACRE2's ground spike antenna connects on the server; onGroundSpike takes the fitted antenna off.
// ACRE2's own event (see README), whose handler ACRE2 adds in its preInit, so this runs after it.
if (isServer) then {
    ["acre_sys_gsa_connectGsa", {_this call FUNC(onGroundSpike)}] call CBA_fnc_addEventHandler;
};

if (!hasInterface) exitWith {};

// Deprecated radio items become their successor before ACRE2 looks at them (replaceDeprecatedItems)
["loadout", {
    params ["_unit"];
    [_unit] call FUNC(replaceDeprecatedItems);
}] call CBA_fnc_addPlayerEventHandler;
["unit", {
    params ["_unit"];
    [_unit] call FUNC(replaceDeprecatedItems);
}, true] call CBA_fnc_addPlayerEventHandler;

// On the machine of the player who connected the ground spike antenna, where the antenna item goes
[QGVAR(antennaRemovedForGroundSpike), {
    params ["_radioId", "_unit"];
    private _antenna = [_radioId, "getState", "antenna"] call acre_sys_data_fnc_dataEvent;
    if !([_radioId, _unit] call FUNC(removeAntenna)) exitWith {};
    [format [LLSTRING(AntennaRemovedForGroundSpike), getText (configFile >> "CfgWeapons" >> _antenna >> "displayName")]] call CBA_fnc_notify;
}] call CBA_fnc_addEventHandler;

// ACRE2's generic radio sounds, used for PTT, reception and knob clicks
{
    [_x] call acre_sys_sounds_fnc_loadSound;
} forEach ["Acre_GenericBeep", "Acre_GenericBeepLow", "Acre_GenericClick", "Acre_GenericClickOn", "Acre_GenericClickOff"];

// Tells the player when a radio's battery runs empty. The charge is worked out from the radio data
// when needed (see fnc_getBatteryCharge), so nothing fires at that moment: check every few seconds.
["CBA_settingsInitialized", {
    if (!GVAR(batteries)) exitWith {};
    GVAR(emptyRadios) = [];
    [FUNC(checkBatteries), BATTERY_CHECK_INTERVAL] call CBA_fnc_addPerFrameHandler;
}] call CBA_fnc_addEventHandler;
