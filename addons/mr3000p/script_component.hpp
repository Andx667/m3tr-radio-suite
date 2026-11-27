#define COMPONENT mr3000p
#define COMPONENT_BEAUTIFIED MR3000P
#include "\z\trs\addons\main\script_mod.hpp"
#include "\z\trs\addons\main\script_macros.hpp"
#include "\z\trs\addons\common\script_radio.hpp"

// The radio item and ACRE2 component. ACRE2 only looks at inventory items whose classname
// starts with "ACRE" (sys_core getGear, sys_server masterIdTracker), so the radio can't use
// the trs_ prefix. Battery, antenna and prop keep it.
#define RADIO_CLASS ACRE_TRS_MR3000P
// Vehicle rack for the radio. Racks are tracked like radios, so the same prefix rule applies.
#define RACK_CLASS ACRE_TRS_MR3000P_VEHICLE
