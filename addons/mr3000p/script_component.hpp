#define COMPONENT mr3000p
#define COMPONENT_BEAUTIFIED MR3000P
#include "\z\trs\addons\main\script_mod.hpp"
#include "\z\trs\addons\main\script_macros.hpp"

// The radio item and ACRE2 component. ACRE2 only looks at inventory items whose classname
// starts with "ACRE" (sys_core getGear, sys_server masterIdTracker), so the radio can't use
// the trs_ prefix. Battery, antenna and prop keep it.
#define RADIO_CLASS ACRE_TRS_MR3000P

#define IDD_RADIO 17300
#define IDC_DISPLAY_CHANNEL 101
#define IDC_DISPLAY_FREQUENCY 102
#define IDC_CHANNEL 201
#define IDC_VOLUME 202

// Presets: 16 VHF FM channels per preset, 0.5 MHz apart. The four presets are 8 MHz apart so
// they don't share frequencies: default 40.000-47.500, default2 48.000-55.500 and so on.
#define CHANNEL_COUNT 16
#define PRESET_BASE_FREQUENCY 40
#define PRESET_SPACING 8
#define CHANNEL_SPACING 0.5
#define TRANSMIT_POWER_MW 5000

// Weakest signal the receiver hears, in dBm (also sensitivityMin in CfgAcreComponents)
#define SENSITIVITY_DBM -117

// Volume knob step; five steps from off to full
#define VOLUME_STEP 0.2

// ACRE2 component connector types (CfgAcreComponents)
#define CONNECTOR_TNC 1
#define CONNECTOR_U_283 3
