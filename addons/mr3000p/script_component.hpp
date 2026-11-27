#define COMPONENT mr3000p
#define COMPONENT_BEAUTIFIED MR3000P
#include "\z\m3trs\addons\main\script_mod.hpp"
#include "\z\m3trs\addons\main\script_macros.hpp"
#include "\z\m3trs\addons\common\script_radio.hpp"

// The radio item and ACRE2 component. ACRE2 only looks at inventory items whose classname
// starts with "ACRE" (sys_core getGear, sys_server masterIdTracker), so the radio can't use
// the m3trs_ prefix. Battery, antenna and prop keep it.
#define RADIO_CLASS ACRE_M3TRS_MR3000P
