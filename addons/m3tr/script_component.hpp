#define COMPONENT m3tr
#define COMPONENT_BEAUTIFIED M3TR
#include "\z\m3trs\addons\main\script_mod.hpp"
#include "\z\m3trs\addons\main\script_macros.hpp"
#include "\z\m3trs\addons\common\script_radio.hpp"

// The radio item and ACRE2 component. ACRE2 only looks at inventory items whose classname
// starts with "ACRE", so the radio can't use the m3trs_ prefix. Battery, antenna and prop keep it.
#define RADIO_CLASS ACRE_M3TRS_M3TR
// The vehicle rack, for both radios. It lives here because the M3TR has the vehicle mount
// window; the MR3000P addon is a dependency already. Racks follow the radios' prefix rule.
#define RACK_CLASS ACRE_M3TRS_VEHICLE
