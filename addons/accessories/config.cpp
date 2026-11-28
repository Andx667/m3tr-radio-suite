#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/m3tr-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"m3trs_main"};
        units[] = {QGVAR(handset), QGVAR(speakerMic), QGVAR(headset), QGVAR(headsetStand)};
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#include "CfgVehicles.hpp"
