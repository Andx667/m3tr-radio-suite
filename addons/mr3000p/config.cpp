#include "script_component.hpp"
#include "\z\trs\addons\main\script_radio_ids.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/tactical-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"trs_main", "acre_sys_components", "acre_sys_data", "acre_sys_radio", "acre_sys_sounds"};
        units[] = {QGVAR(prop)};
        weapons[] = {QUOTE(RADIO_CLASS), QGVAR(battery), QGVAR(antenna)};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgAcreComponents.hpp"
#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
#include "RscRadioDialog.hpp"
