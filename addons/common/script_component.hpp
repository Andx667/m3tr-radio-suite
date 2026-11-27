#define COMPONENT common
#define COMPONENT_BEAUTIFIED Common
#include "\z\m3trs\addons\main\script_mod.hpp"
#include "\z\m3trs\addons\main\script_macros.hpp"
#include "script_radio.hpp"

// Channel plan shared by all radios, so they are in the same net by default: 16 VHF FM
// channels per preset, 0.5 MHz apart. The four presets are 8 MHz apart so they don't share
// frequencies: default 40.000-47.500, default2 48.000-55.500 and so on.
#define CHANNEL_COUNT 16
#define PRESET_BASE_FREQUENCY 40
#define PRESET_SPACING 8
#define CHANNEL_SPACING 0.5

// Without an antenna the radio works only at very short range: it transmits with this power
// (mW) and its receiver is this much (dB) less sensitive. Racked radios use the rack's antenna.
#define NO_ANTENNA_POWER 5
#define NO_ANTENNA_RX_PENALTY 40

// Battery charge (0-1) below which the battery on the LCD blinks
#define BATTERY_LOW 0.1

// How often (seconds) a player's radios are checked for an empty battery, for the hint
#define BATTERY_CHECK_INTERVAL 10

// How often (seconds) the open radio dialog's LCD is updated
#define LCD_REFRESH_INTERVAL 0.25

// Volume knob step; five steps from off to full
#define VOLUME_STEP 0.2
