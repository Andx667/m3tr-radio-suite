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
// Characters of a channel name the radio displays show (menuHome); ACRE2's hints show it all
#define CHANNEL_NAME_LENGTH 7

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

// Switching a radio on (startBoot), timed like ACRE2's AN/PRC-152: its on/off state while it boots
// (ACRE2 only uses radios whose state is 1) and how long that takes (seconds), with the logo on
// the LCD. After that the radio works, but the LCD shows a progress bar and the keys do nothing
// until BOOT_SCREEN_TIME (seconds from switching on).
#define RADIO_BOOTING 0.5
#define BOOT_TIME 3
#define BOOT_SCREEN_TIME 8.25

// Battery swap animation in the radio dialog (changeBattery): seconds per slide off or on, and
// the pause without battery between them
#define BATTERY_SLIDE_TIME 0.6
#define BATTERY_SWAP_PAUSE 0.3

// The 50 standard CTCSS tones (Hz) the TONE menu page accepts
#define CTCSS_TONES [67, 69.3, 71.9, 74.4, 77, 79.7, 82.5, 85.4, 88.5, 91.5, 94.8, 97.4, 100, 103.5, 107.2, 110.9, 114.8, 118.8, 123, 127.3, 131.8, 136.5, 141.3, 146.2, 151.4, 156.7, 159.8, 162.2, 165.5, 167.9, 171.3, 173.8, 177.3, 179.9, 183.5, 186.2, 189.9, 192.8, 196.6, 199.5, 203.5, 206.5, 210.7, 218.1, 225.7, 229.1, 233.6, 241.8, 250.3, 254.1]

// Volume knob step; five steps from off to full
#define VOLUME_STEP 0.2
