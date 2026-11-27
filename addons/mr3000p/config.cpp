#include "script_component.hpp"
#include "\z\m3trs\addons\main\script_radio_ids.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/m3tr-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"m3trs_common"};
        units[] = {QGVAR(prop)};
        weapons[] = {QUOTE(RADIO_CLASS), QGVAR(antenna)};
        VERSION_CONFIG;
    };
};

#include "CfgAcreComponents.hpp"
#include "CfgMagazines.hpp"
#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
#include "RscRadioDialog.hpp"
