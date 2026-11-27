#include "script_component.hpp"
#include "\z\trs\addons\main\script_radio_ids.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/tactical-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        // trs_mr3000p provides the whip antenna textures
        requiredAddons[] = {"trs_common", "trs_mr3000p"};
        units[] = {QGVAR(prop), QGVAR(station)};
        weapons[] = {QUOTE(RADIO_CLASS), QGVAR(antenna)};
        VERSION_CONFIG;
    };
};

#include "CfgAcreComponents.hpp"
#include "CfgEventHandlers.hpp"
#include "CfgMagazines.hpp"
#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
#include "RscRadioDialog.hpp"
#include "RscVehicleDialog.hpp"
