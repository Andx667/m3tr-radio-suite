#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

GVAR(radioConfigs) = createHashMap;

// Every machine needs the presets: ACRE2 initialises radios from them.
{
    [configName _x, getNumber (_x >> "trs_transmitPower")] call FUNC(registerPresets);
} forEach ((configProperties [configFile >> "CfgAcreComponents", "isClass _x && {getNumber (_x >> 'trs_isRadio') == 1}", true]) select {
    configName _x != QGVAR(radioBase)
});

if (hasInterface) then {
    GVAR(currentRadioId) = "";
};

ADDON = true;
