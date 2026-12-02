#include "gui_layout.hpp"

class RscPicture;
class EGVAR(common,LcdText);
class EGVAR(common,LcdSegment);
class EGVAR(common,LcdBar);
class EGVAR(common,KeyArea);
class EGVAR(common,KeyPressed);
class EGVAR(common,Knob);
class EGVAR(common,RadioDialog);

// Positions come from gui_layout.hpp (fractions of the picture box, see common's
// script_radio.hpp). The region names are written out: the preprocessor doesn't expand
// pasted macro names.
#define LCD_BOX_X BOX_X
#define LCD_BOX_Y BOX_Y
#define LCD_BOX_W BOX_W
#define LCD_BOX_H BOX_H
#define LCD_DISPLAY_X GUI_DISPLAY_X
#define LCD_DISPLAY_Y GUI_DISPLAY_Y
#define LCD_DISPLAY_W GUI_DISPLAY_W
#define LCD_DISPLAY_H GUI_DISPLAY_H

class GVAR(RadioDialog): EGVAR(common,RadioDialog) {
    m3trs_keys[] = GUI_KEYS;
    // The keys double as digits (CAL 1 ... SET 0); SEL and the arrows turn the menu pages (the
    // arrows step through the channels on the home page) and only type once something is typed,
    // ESC clears or goes home (see common's menuKey)
    m3trs_keyActions[] = {
        {"cal", "", "1"}, {"syn", "", "2"}, {"up", "up", "3"},
        {"aut", "", "4"}, {"sel", "next", "5"}, {"down", "down", "6"},
        {"alr", "", "7"}, {"pwr", "", "8"}, {"spc", "", "9"},
        {"esc", "clear", ""}, {"set", "", "0"}, {"ent", "enter", ""}
    };
    m3trs_batteryFrames = GUI_BATTERY_FRAMES;
    m3trs_batteryButton = "slot";
    class controlsBackground {
        class Radio: RscPicture {
            idc = -1;
            text = QPATHTOF(data\ui\m3trs_mr3000p_gui_ca.paa);
            x = QUOTE(BOX_X);
            y = QUOTE(BOX_Y);
            w = QUOTE(BOX_W);
            h = QUOTE(BOX_H);
        };
        // The background has no battery: this picture shows it, and its frames slide it off when
        // it is swapped (common's changeBattery). Its region reaches below the background.
        class Battery: RscPicture {
            idc = IDC_BATTERY_PICTURE;
            text = QPATHTOF(data\ui\knobs\battery_0_ca.paa);
            x = QUOTE(BOX_X + GUI_BATTERY_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_BATTERY_Y * BOX_H);
            w = QUOTE(GUI_BATTERY_W * BOX_W);
            h = QUOTE(GUI_BATTERY_H * BOX_H);
        };
    };

    class controls {
        // LCD, laid out like the original's home screen. The labels are the radio's own
        // markings. The build takes the fixed reading off the display picture.
        class LcdMode: EGVAR(common,LcdText) {LCD_POS(0.03,0.02,0.1,0.13); text = "C";};
        class LcdRxTx: EGVAR(common,LcdText) {LCD_POS(0.36,0.02,0.15,0.13); m3trs_field = "rxtx";};
        class LcdOwn: EGVAR(common,LcdText) {LCD_POS(0.6,0.02,0.37,0.13); style = 1; m3trs_field = "own"; m3trs_format = "OWN:%1";};
        class LcdChannelLabel: LcdMode {LCD_POS(0.03,0.16,0.12,0.12); text = "CH";};
        // Shows the channel name set by the mission instead, if there is one
        class LcdFrequencyLabel: LcdMode {LCD_POS(0.3,0.16,0.45,0.12); text = "FREQUENCY"; m3trs_field = "channelName";};
        class LcdUnit: LcdMode {LCD_POS(0.78,0.16,0.19,0.12); style = 1; text = "MHz";};
        // Two digits wide: the original shows one (9 presets), the mod has 16 channels
        class LcdChannel: EGVAR(common,LcdText) {LCD_POS(0.02,0.29,0.21,0.32); m3trs_field = "channel";};
        class LcdModulation: EGVAR(common,LcdText) {LCD_POS(0.23,0.29,0.1,0.15); m3trs_field = "modulation";};
        class LcdFrequency: EGVAR(common,LcdText) {LCD_POS(0.33,0.31,0.65,0.28); style = 1; m3trs_field = "frequency";};
        class LcdRule: LcdMode {LCD_POS(0.03,0.62,0.94,0.06); text = "-------------------------------";};
        class LcdBattery1: EGVAR(common,LcdSegment) {LCD_POS(0.04,0.72,0.035,0.11); m3trs_field = "batteryBars"; m3trs_segment = 1;};
        class LcdBattery2: LcdBattery1 {LCD_POS(0.085,0.72,0.035,0.11); m3trs_segment = 2;};
        class LcdBattery3: LcdBattery1 {LCD_POS(0.13,0.72,0.035,0.11); m3trs_segment = 3;};
        class LcdBattery4: LcdBattery1 {LCD_POS(0.175,0.72,0.035,0.11); m3trs_segment = 4;};
        class LcdSignal: EGVAR(common,LcdText) {LCD_POS(0.27,0.71,0.17,0.13); style = 2; m3trs_field = "signal";};
        class LcdSecure: LcdSignal {LCD_POS(0.45,0.71,0.17,0.13); m3trs_field = "secure";};
        class LcdSquelch: LcdSignal {LCD_POS(0.62,0.71,0.15,0.13); m3trs_field = "squelch";};
        class LcdPower: LcdSignal {LCD_POS(0.78,0.71,0.19,0.13); style = 1; m3trs_field = "power";};
        class LcdBatteryLabel: LcdMode {LCD_POS(0.03,0.85,0.2,0.13); text = "BAT";};
        class LcdSignalLabel: LcdMode {LCD_POS(0.27,0.85,0.17,0.13); style = 2; text = "SIG";};
        class LcdSecureLabel: LcdSignalLabel {LCD_POS(0.45,0.85,0.17,0.13); text = "SEC";};
        class LcdSquelchLabel: LcdSignalLabel {LCD_POS(0.62,0.85,0.15,0.13); text = "SQ";};
        class LcdPowerLabel: LcdSignalLabel {LCD_POS(0.78,0.85,0.19,0.13); style = 1; text = "PWR";};

        // Menu pages (CHAN, FREQ, BAT, ANT, LINK): title and page number, a large line, a small
        // line and a hint
        class MenuTitle: EGVAR(common,LcdText) {LCD_POS(0.03,0.03,0.6,0.15); m3trs_page = "menu"; m3trs_field = "title";};
        class MenuNumber: MenuTitle {LCD_POS(0.63,0.03,0.34,0.15); style = 1; m3trs_field = "number";};
        class MenuLine1: MenuTitle {LCD_POS(0.03,0.24,0.94,0.3); m3trs_field = "line1";};
        class MenuLine2: MenuTitle {LCD_POS(0.03,0.59,0.94,0.15); m3trs_field = "line2";};
        class MenuHint: MenuTitle {LCD_POS(0.03,0.82,0.94,0.14); m3trs_field = "hint";};

        // Boot screen: the logo, then its name and a progress bar
        class BootLogo: EGVAR(common,LcdText) {LCD_POS(0.03,0.3,0.94,0.4); style = 2; m3trs_page = "logo"; text = "M3TR";};
        class BootName: EGVAR(common,LcdText) {LCD_POS(0.03,0.1,0.94,0.28); style = 2; m3trs_page = "boot"; m3trs_field = "name";};
        class BootStatus: BootName {LCD_POS(0.03,0.47,0.94,0.15); m3trs_field = ""; text = "INITIALIZING";};
        class BootProgress: EGVAR(common,LcdBar) {LCD_POS(0.1,0.74,0.8,0.11); m3trs_page = "boot"; m3trs_field = "progress";};

        // Keys: the shade under the invisible key area over the keypad
        class KeyPressed: EGVAR(common,KeyPressed) {};
        class Keys: EGVAR(common,KeyArea) {
            x = QUOTE(BOX_X + GUI_KEYPAD_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_KEYPAD_Y * BOX_H);
            w = QUOTE(GUI_KEYPAD_W * BOX_W);
            h = QUOTE(GUI_KEYPAD_H * BOX_H);
        };

        // The background shows the connector free: this shows the antenna on it while fitted,
        // running out of the top of the window (common's renderGui)
        class AntennaPicture: RscPicture {
            idc = IDC_ANTENNA_PICTURE;
            text = QPATHTOF(data\ui\knobs\antenna_overlay_0_ca.paa);
            x = QUOTE(BOX_X + GUI_ANTENNA_OVERLAY_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_ANTENNA_OVERLAY_Y * BOX_H);
            w = QUOTE(GUI_ANTENNA_OVERLAY_W * BOX_W);
            h = QUOTE(GUI_ANTENNA_OVERLAY_H * BOX_H);
        };

        // Knob pictures (one per position, set by renderGui) under the invisible knob buttons
        class ChannelPicture: RscPicture {
            idc = IDC_CHANNEL_PICTURE;
            text = QPATHTOF(data\ui\knobs\channel_0_ca.paa);
            x = QUOTE(BOX_X + GUI_CHANNEL_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_CHANNEL_Y * BOX_H);
            w = QUOTE(GUI_CHANNEL_W * BOX_W);
            h = QUOTE(GUI_CHANNEL_H * BOX_H);
        };
        class VolumePicture: RscPicture {
            idc = IDC_VOLUME_PICTURE;
            text = QPATHTOF(data\ui\knobs\volume_4_ca.paa);
            x = QUOTE(BOX_X + GUI_VOLUME_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_VOLUME_Y * BOX_H);
            w = QUOTE(GUI_VOLUME_W * BOX_W);
            h = QUOTE(GUI_VOLUME_H * BOX_H);
        };

        // Click the battery to take it out, or the empty slot to put the fullest spare in
        // (common's onBattery)
        class BatteryButton: EGVAR(common,Knob) {
            idc = IDC_BATTERY;
            x = QUOTE(BOX_X + GUI_BATTERY_VISIBLE_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_BATTERY_VISIBLE_Y * BOX_H);
            w = QUOTE(GUI_BATTERY_VISIBLE_W * BOX_W);
            h = QUOTE(GUI_BATTERY_VISIBLE_H * BOX_H);
            onMouseButtonUp = QUOTE(_this call EFUNC(common,onBattery));
        };
        // Antenna connector on top: take the antenna off or fit one (common's onConnector). Its
        // region touches the volume knob's; defined before the knobs, so they keep the overlap
        class AntennaButton: EGVAR(common,Knob) {
            idc = IDC_ANTENNA;
            x = QUOTE(BOX_X + GUI_ANTENNA_BUTTON_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_ANTENNA_BUTTON_Y * BOX_H);
            w = QUOTE(GUI_ANTENNA_BUTTON_W * BOX_W);
            h = QUOTE(GUI_ANTENNA_BUTTON_H * BOX_H);
            onMouseButtonUp = QUOTE(_this call EFUNC(common,onConnector));
        };
        class ChannelKnob: EGVAR(common,Knob) {
            idc = IDC_CHANNEL;
            x = QUOTE(BOX_X + GUI_CHANNEL_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_CHANNEL_Y * BOX_H);
            w = QUOTE(GUI_CHANNEL_W * BOX_W);
            h = QUOTE(GUI_CHANNEL_H * BOX_H);
            onMouseButtonUp = QUOTE([ARR_2('channel',_this select 1)] call EFUNC(common,onKnob));
        };
        class VolumeKnob: EGVAR(common,Knob) {
            idc = IDC_VOLUME;
            x = QUOTE(BOX_X + GUI_VOLUME_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_VOLUME_Y * BOX_H);
            w = QUOTE(GUI_VOLUME_W * BOX_W);
            h = QUOTE(GUI_VOLUME_H * BOX_H);
            onMouseButtonUp = QUOTE([ARR_2('volume',_this select 1)] call EFUNC(common,onKnob));
        };
    };
};

#undef LCD_BOX_X
#undef LCD_BOX_Y
#undef LCD_BOX_W
#undef LCD_BOX_H
#undef LCD_DISPLAY_X
#undef LCD_DISPLAY_Y
#undef LCD_DISPLAY_W
#undef LCD_DISPLAY_H
