#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/m3tr-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"m3trs_mr3000p", "m3trs_m3tr", "ctb_satcom"};
        // Only loaded with "CTB ACRE UHF SATCOM Antenna"
        skipWhenMissingDependencies = 1;
        units[] = {};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#include "CfgAcreComponents.hpp"
