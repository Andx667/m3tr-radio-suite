#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/tactical-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        // trs_mr3000p provides the whip antenna textures
        requiredAddons[] = {"trs_main", "trs_mr3000p"};
        units[] = {QGVAR(prop)};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#include "CfgVehicles.hpp"
