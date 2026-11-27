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

if (hasInterface) then {
    GVAR(currentRadioId) = "";
    GVAR(lcdControls) = [];
    // Radio menu pages, see fnc_menuHome
    GVAR(menuPages) = createHashMapFromArray [["home", FUNC(menuHome)]];
    GVAR(menuPage) = "home";
};

ADDON = true;
