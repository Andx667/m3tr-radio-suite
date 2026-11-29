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
    m3trs_keyActions[] = KEY_ACTIONS;
    // The window doesn't show the battery: a panel button changes it
    m3trs_batteryButton = "swap";
    class controlsBackground {
        class Radio: RscPicture {
            idc = -1;
            text = QPATHTOF(data\ui\m3trs_m3tr_gui_ca.paa);
            x = QUOTE(BOX_X);
            y = QUOTE(BOX_Y);
            w = QUOTE(BOX_W);
            h = QUOTE(BOX_H);
        };
    };

    class controls {
        #include "lcd.hpp"

        // Keys: the shade under the invisible key area over the keypad
        class KeyPressed: EGVAR(common,KeyPressed) {};
        class Keys: EGVAR(common,KeyArea) {
            x = QUOTE(BOX_X + GUI_KEYPAD_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_KEYPAD_Y * BOX_H);
            w = QUOTE(GUI_KEYPAD_W * BOX_W);
            h = QUOTE(GUI_KEYPAD_H * BOX_H);
        };

        // The background shows the connectors free: these show the antenna (seen from above, its
        // foot) and the GPS antenna on them while they are connected (common's renderGui)
        class AntennaPicture: RscPicture {
            idc = IDC_ANTENNA_PICTURE;
            text = QPATHTOF(data\ui\knobs\antenna_overlay_0_ca.paa);
            x = QUOTE(BOX_X + GUI_ANTENNA_OVERLAY_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_ANTENNA_OVERLAY_Y * BOX_H);
            w = QUOTE(GUI_ANTENNA_OVERLAY_W * BOX_W);
            h = QUOTE(GUI_ANTENNA_OVERLAY_H * BOX_H);
        };
        class GpsPicture: RscPicture {
            idc = IDC_GPS_PICTURE;
            text = QPATHTOF(data\ui\knobs\gps_overlay_0_ca.paa);
            x = QUOTE(BOX_X + GUI_GPS_OVERLAY_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_GPS_OVERLAY_Y * BOX_H);
            w = QUOTE(GUI_GPS_OVERLAY_W * BOX_W);
            h = QUOTE(GUI_GPS_OVERLAY_H * BOX_H);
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
        class PowerPicture: RscPicture {
            idc = IDC_POWER_PICTURE;
            text = QPATHTOF(data\ui\knobs\power_2_ca.paa);
            x = QUOTE(BOX_X + GUI_POWER_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_POWER_Y * BOX_H);
            w = QUOTE(GUI_POWER_W * BOX_W);
            h = QUOTE(GUI_POWER_H * BOX_H);
        };

        // Battery quick change: puts the fullest spare in (common's onBattery)
        class BatteryButton: EGVAR(common,Knob) {
            idc = IDC_BATTERY;
            x = QUOTE(BOX_X + GUI_BATTERY_BUTTON_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_BATTERY_BUTTON_Y * BOX_H);
            w = QUOTE(GUI_BATTERY_BUTTON_W * BOX_W);
            h = QUOTE(GUI_BATTERY_BUTTON_H * BOX_H);
            onMouseButtonUp = QUOTE(_this call EFUNC(common,onBattery));
        };
        // Antenna connector and GPS socket: take off or fit the antenna / GPS antenna
        // (common's onConnector)
        class AntennaButton: EGVAR(common,Knob) {
            idc = IDC_ANTENNA;
            x = QUOTE(BOX_X + GUI_ANTENNA_BUTTON_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_ANTENNA_BUTTON_Y * BOX_H);
            w = QUOTE(GUI_ANTENNA_BUTTON_W * BOX_W);
            h = QUOTE(GUI_ANTENNA_BUTTON_H * BOX_H);
            onMouseButtonUp = QUOTE(_this call EFUNC(common,onConnector));
        };
        class GpsButton: AntennaButton {
            idc = IDC_GPS;
            x = QUOTE(BOX_X + GUI_GPS_BUTTON_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_GPS_BUTTON_Y * BOX_H);
            w = QUOTE(GUI_GPS_BUTTON_W * BOX_W);
            h = QUOTE(GUI_GPS_BUTTON_H * BOX_H);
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
        class PowerKnob: EGVAR(common,Knob) {
            idc = IDC_POWER;
            x = QUOTE(BOX_X + GUI_POWER_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_POWER_Y * BOX_H);
            w = QUOTE(GUI_POWER_W * BOX_W);
            h = QUOTE(GUI_POWER_H * BOX_H);
            onMouseButtonUp = QUOTE([ARR_2('power',_this select 1)] call EFUNC(common,onKnob));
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
