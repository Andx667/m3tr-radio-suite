// M3TR LCD, shared by the radio and vehicle mount windows (they define LCD_BOX_* and
// LCD_DISPLAY_* first, see common's script_radio.hpp). Four lines like the original's home
// screen: channel, signal and battery; frequency and RX/TX; modulation and power; mode and
// encryption. The build takes the fixed reading off the display picture.
class LcdChannel: EGVAR(common,LcdText) {LCD_POS(0.04,0.07,0.28,0.19); m3trs_field = "channel2"; m3trs_format = "CH%1";};
class LcdSignalLabel: EGVAR(common,LcdText) {LCD_POS(0.33,0.07,0.06,0.19); text = "S";};
class LcdSignal: EGVAR(common,LcdBar) {LCD_POS(0.4,0.1,0.32,0.13); m3trs_field = "signalLevel";};
class LcdBattery: EGVAR(common,LcdBar) {LCD_POS(0.8,0.09,0.13,0.15); m3trs_field = "battery";};
class LcdBatteryTip: EGVAR(common,LcdSegment) {LCD_POS(0.93,0.13,0.015,0.07);};
class LcdFrequency: EGVAR(common,LcdText) {LCD_POS(0.04,0.31,0.62,0.19); m3trs_field = "frequency"; m3trs_format = "%1 MHz";};
class LcdRxTx: EGVAR(common,LcdText) {LCD_POS(0.7,0.31,0.26,0.19); style = 1; m3trs_field = "rxtx";};
class LcdModulation: EGVAR(common,LcdText) {LCD_POS(0.04,0.54,0.15,0.19); m3trs_field = "modulation";};
class LcdPower: EGVAR(common,LcdText) {LCD_POS(0.24,0.54,0.3,0.19); m3trs_field = "power";};
// Channel name set by the mission, in the free space after the power; empty without one
class LcdChannelName: EGVAR(common,LcdText) {LCD_POS(0.52,0.54,0.44,0.19); style = 1; m3trs_field = "channelName";};
class LcdMode: EGVAR(common,LcdText) {LCD_POS(0.04,0.77,0.3,0.19); text = "PLAIN";};
class LcdSecure: EGVAR(common,LcdText) {LCD_POS(0.4,0.77,0.56,0.19); style = 1; m3trs_field = "secure"; m3trs_format = "SEC %1";};

// Menu pages (CHAN, FREQ, BAT, ANT, LINK): title and page number, two lines and a hint
class MenuTitle: EGVAR(common,LcdText) {LCD_POS(0.04,0.07,0.6,0.19); m3trs_page = "menu"; m3trs_field = "title";};
class MenuNumber: MenuTitle {LCD_POS(0.66,0.07,0.3,0.19); style = 1; m3trs_field = "number";};
class MenuLine1: MenuTitle {LCD_POS(0.04,0.31,0.92,0.19); m3trs_field = "line1";};
class MenuLine2: MenuTitle {LCD_POS(0.04,0.54,0.92,0.19); m3trs_field = "line2";};
class MenuHint: MenuTitle {LCD_POS(0.04,0.77,0.92,0.19); m3trs_field = "hint";};

// Boot screen: the logo, then its name and a progress bar
class BootLogo: EGVAR(common,LcdText) {LCD_POS(0.04,0.3,0.92,0.4); style = 2; m3trs_page = "logo"; text = "M3TR";};
class BootName: EGVAR(common,LcdText) {LCD_POS(0.04,0.07,0.92,0.28); style = 2; m3trs_page = "boot"; m3trs_field = "name";};
class BootStatus: BootName {LCD_POS(0.04,0.45,0.92,0.19); m3trs_field = ""; text = "INITIALIZING";};
class BootProgress: EGVAR(common,LcdBar) {LCD_POS(0.1,0.75,0.8,0.13); m3trs_page = "boot"; m3trs_field = "progress";};
