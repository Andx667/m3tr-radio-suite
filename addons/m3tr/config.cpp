#include "script_component.hpp"
#include "\z\m3trs\addons\main\script_radio_ids.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        url = "https://github.com/Andx667/m3tr-radio-suite";
        requiredVersion = REQUIRED_VERSION;
        // m3trs_mr3000p provides the whip antenna textures
        requiredAddons[] = {"m3trs_common", "m3trs_mr3000p"};
        units[] = {QGVAR(prop), QGVAR(station), QGVAR(station_empty)};
        weapons[] = {QUOTE(RADIO_CLASS), QUOTE(RADIO_CLASS_H), QUOTE(RADIO_CLASS_OLD), QGVAR(antenna), QGVAR(gpsAntenna)};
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
