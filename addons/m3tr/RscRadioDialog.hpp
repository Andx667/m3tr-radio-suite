#include "gui_layout.hpp"

class RscPicture;
class EGVAR(common,DisplayLine);
class EGVAR(common,Knob);
class EGVAR(common,RadioDialog);

// Positions come from gui_layout.hpp (fractions of the picture box, see common's
// script_radio.hpp). The region names are written out: the preprocessor doesn't expand
// pasted macro names.
class GVAR(RadioDialog): EGVAR(common,RadioDialog) {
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
        // The LCD covers the display texture, which has a fixed reading baked in.
        class DisplayChannel: EGVAR(common,DisplayLine) {
            idc = IDC_DISPLAY_CHANNEL;
            x = QUOTE(BOX_X + GUI_DISPLAY_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_DISPLAY_Y * BOX_H);
            w = QUOTE(GUI_DISPLAY_W * BOX_W);
            h = QUOTE(GUI_DISPLAY_H * BOX_H / 2);
            sizeEx = QUOTE(GUI_DISPLAY_H * BOX_H * 0.42);
            colorBackground[] = {0.741, 0.89, 0.937, 1}; // the LCD in the render
        };
        class DisplayFrequency: DisplayChannel {
            idc = IDC_DISPLAY_FREQUENCY;
            y = QUOTE(BOX_Y + (GUI_DISPLAY_Y + GUI_DISPLAY_H / 2) * BOX_H);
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
            text = QPATHTOF(data\ui\knobs\power_1_ca.paa);
            x = QUOTE(BOX_X + GUI_POWER_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_POWER_Y * BOX_H);
            w = QUOTE(GUI_POWER_W * BOX_W);
            h = QUOTE(GUI_POWER_H * BOX_H);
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
