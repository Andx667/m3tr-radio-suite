#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/m3tr-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"m3trs_mr3000p", "m3trs_m3tr", "azm_satcom"};
        // Only loaded with "[AZM-9GU] Satcom for ACRE2"
        skipWhenMissingDependencies = 1;
        units[] = {};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#include "CfgAcreComponents.hpp"
