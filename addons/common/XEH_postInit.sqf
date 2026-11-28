#include "script_component.hpp"

// ACRE2's ground spike antenna connects and disconnects on the server and refits the radio's
// default antenna; onGroundSpike puts the fitted one back. ACRE2's own events (see README), whose
// handlers ACRE2 adds in its preInit, so these run after them.
if (isServer) then {
    ["acre_sys_gsa_connectGsa", {["connected", _this] call FUNC(onGroundSpike)}] call CBA_fnc_addEventHandler;
    ["acre_sys_gsa_disconnectGsa", {["disconnected", _this] call FUNC(onGroundSpike)}] call CBA_fnc_addEventHandler;
};

if (!hasInterface) exitWith {};

// ACRE2's generic radio sounds, used for PTT, reception and knob clicks
{
    [_x] call acre_sys_sounds_fnc_loadSound;
} forEach ["Acre_GenericBeep", "Acre_GenericClick", "Acre_GenericClickOn", "Acre_GenericClickOff"];

// Tells the player when a radio's battery runs empty. The charge is worked out from the radio data
// when needed (see fnc_getBatteryCharge), so nothing fires at that moment: check every few seconds.
["CBA_settingsInitialized", {
    if (!GVAR(batteries)) exitWith {};
    GVAR(emptyRadios) = [];
    [FUNC(checkBatteries), BATTERY_CHECK_INTERVAL] call CBA_fnc_addPerFrameHandler;
}] call CBA_fnc_addEventHandler;
