#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

GVAR(radioConfigs) = createHashMap;
GVAR(radioClasses) = (configProperties [configFile >> "CfgAcreComponents", "isClass _x && {getNumber (_x >> 'm3trs_isRadio') == 1}", true]) select {
    configName _x != QGVAR(radioBase)
};

// Every machine needs the presets: ACRE2 initialises radios from them.
{
    [configName _x, getNumber (_x >> "m3trs_transmitPower")] call FUNC(registerPresets);
} forEach GVAR(radioClasses);

#include "initSettings.inc.sqf"

// A transmission's extra battery drain, stored on the machine of the radio's holder (handlePTTUp)
[QGVAR(transmitDrain), {
    params ["_radioId", "_extra"];
    [_radioId, _extra] call FUNC(updateBattery);
}] call CBA_fnc_addEventHandler;

if (hasInterface) then {
    GVAR(currentRadioId) = "";
    GVAR(batteryAnimating) = false;
    GVAR(bootScreen) = false;
    GVAR(lcdControls) = [];
    // Radio menu pages, see fnc_menuHome; the order is the order of the pages on the radio
    GVAR(menuOrder) = ["home", "channel", "frequency", "tone", "audio", "battery", "antenna", "gps", "link"];
    GVAR(menuPages) = createHashMapFromArray [
        ["home", FUNC(menuHome)],
        ["channel", FUNC(menuChannel)],
        ["frequency", FUNC(menuFrequency)],
        ["tone", FUNC(menuTone)],
        ["audio", FUNC(menuAudio)],
        ["battery", FUNC(menuBattery)],
        ["antenna", FUNC(menuAntenna)],
        ["gps", FUNC(menuGps)],
        ["link", FUNC(menuLink)]
    ];
    GVAR(menuPage) = "home";
    GVAR(menuInput) = "";
    GVAR(menuMessage) = "";
};

ADDON = true;
