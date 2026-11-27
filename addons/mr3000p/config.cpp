#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/tactical-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"trs_main"};
        units[] = {QGVAR(prop)};
        weapons[] = {QUOTE(ADDON), QGVAR(battery), QGVAR(antenna)};
        VERSION_CONFIG;
    };
};

#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
