#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/m3tr-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"m3trs_common", "m3trs_mr3000p", "m3trs_m3tr", "ace_interact_menu"};
        // Battery swapping uses ACE3 interaction; without ACE3 this addon isn't loaded
        skipWhenMissingDependencies = 1;
        units[] = {};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
