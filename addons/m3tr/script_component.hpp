#define COMPONENT m3tr
#define COMPONENT_BEAUTIFIED M3TR
#include "\z\m3trs\addons\main\script_mod.hpp"
#include "\z\m3trs\addons\main\script_macros.hpp"
#include "\z\m3trs\addons\common\script_radio.hpp"

// The radio items and ACRE2 components: the two M3TR family manpacks, VHF/UHF (MR3000U) and
// HF/VHF (MR3000H). ACRE2 only looks at inventory items whose classname starts with "ACRE", so
// the radios can't use the m3trs_ prefix. Battery, antenna and prop keep it.
#define RADIO_CLASS ACRE_M3TRS_MR3000U
#define RADIO_CLASS_H ACRE_M3TRS_MR3000H
// Deprecated: the manpack's classname before it came in two versions. Kept as an item whose radios
// are MR3000Us (CfgWeapons.hpp), so missions using it still work. Deprecated in 1.0.0, remove in 2.0.0.
#define RADIO_CLASS_OLD ACRE_M3TRS_M3TR
// The vehicle rack, for both radios. It lives here because the M3TR has the vehicle mount
// window; the MR3000P addon is a dependency already. Racks follow the radios' prefix rule.
#define RACK_CLASS ACRE_M3TRS_VEHICLE

// Keys of both M3TR windows, as on the real radio: the four-way pad turns the menu pages (left
// and right previous and next, up the first, down the last), CLR/ESC clears or goes home, the
// number keys type (see common's menuKey)
#define KEY_ACTIONS { \
    {"left", "prev", ""}, {"right", "next", ""}, {"up", "home", ""}, {"down", "last", ""}, \
    {"esc", "clear", ""}, {"ent", "enter", ""}, \
    {"1", "", "1"}, {"2", "", "2"}, {"3", "", "3"}, {"4", "", "4"}, {"5", "", "5"}, \
    {"6", "", "6"}, {"7", "", "7"}, {"8", "", "8"}, {"9", "", "9"}, {"0", "", "0"} \
}
