#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

GVAR(radioConfigs) = createHashMap;
GVAR(radioClasses) = (configProperties [configFile >> "CfgAcreComponents", "isClass _x && {getNumber (_x >> 'm3trs_isRadio') == 1}", true]) select {
    configName _x != QGVAR(radioBase)
};

// Deprecated radio items and their successors (m3trs_replacedBy), swapped in players' inventories
GVAR(replacedItems) = ("getText (_x >> 'm3trs_replacedBy') != '' && {getNumber (_x >> 'acre_isUnique') != 1}" configClasses (configFile >> "CfgWeapons")) apply {
    [configName _x, getText (_x >> "m3trs_replacedBy")]
};

// Every machine needs the presets: ACRE2 initialises radios from them.
{
    [configName _x, getNumber (_x >> "m3trs_transmitPower")] call FUNC(registerPresets);
} forEach GVAR(radioClasses);

#include "initSettings.inc.sqf"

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
