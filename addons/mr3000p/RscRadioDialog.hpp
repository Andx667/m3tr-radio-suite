#include "gui_layout.hpp"

class RscText;
class RscPicture;
class RscButton;

// The radio picture is a square box, 85 % of the screen height, centred. pixelW / pixelH keeps
// it square on every aspect ratio. Regions from gui_layout.hpp are fractions of that box.
// (The region names are written out: the preprocessor doesn't expand pasted macro names.)
#define BOX_H (0.85 * safeZoneH)
#define BOX_W (BOX_H * pixelW / pixelH)
#define BOX_X (0.5 - BOX_W / 2)
#define BOX_Y (0.5 - BOX_H / 2)

class GVAR(DisplayLine): RscText {
    style = 2; // ST_CENTER
    font = "EtelkaMonospacePro";
    sizeEx = QUOTE(GUI_DISPLAY_H * BOX_H * 0.36);
    colorText[] = {0.15, 0.18, 0.25, 1};
    colorBackground[] = {0.58, 0.714, 0.71, 1}; // the LCD in the render
    shadow = 0;
};

class GVAR(Knob): RscButton {
    text = "";
    colorText[] = {0, 0, 0, 0};
    colorDisabled[] = {0, 0, 0, 0};
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
    colorBackgroundActive[] = {1, 1, 1, 0.08};
    colorFocused[] = {0, 0, 0, 0};
    colorShadow[] = {0, 0, 0, 0};
    colorBorder[] = {0, 0, 0, 0};
    shadow = 0;
};

class GVAR(RadioDialog) {
    idd = IDD_RADIO;
    movingEnable = 0;
    onLoad = QUOTE(_this call FUNC(renderGui));
    onUnload = "['closeGui'] call acre_sys_data_fnc_guiInteractEvent";

    class controlsBackground {
        class Radio: RscPicture {
            idc = -1;
            text = QPATHTOF(data\ui\trs_mr3000p_gui_ca.paa);
            x = QUOTE(BOX_X);
            y = QUOTE(BOX_Y);
            w = QUOTE(BOX_W);
            h = QUOTE(BOX_H);
        };
    };

    class controls {
        // The LCD covers the display texture, which has a fixed reading baked in.
        class DisplayChannel: GVAR(DisplayLine) {
            idc = IDC_DISPLAY_CHANNEL;
            x = QUOTE(BOX_X + GUI_DISPLAY_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_DISPLAY_Y * BOX_H);
            w = QUOTE(GUI_DISPLAY_W * BOX_W);
            h = QUOTE(GUI_DISPLAY_H * BOX_H / 2);
        };
        class DisplayFrequency: DisplayChannel {
            idc = IDC_DISPLAY_FREQUENCY;
            y = QUOTE(BOX_Y + (GUI_DISPLAY_Y + GUI_DISPLAY_H / 2) * BOX_H);
        };

        class ChannelKnob: GVAR(Knob) {
            idc = IDC_CHANNEL;
            x = QUOTE(BOX_X + GUI_CHANNEL_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_CHANNEL_Y * BOX_H);
            w = QUOTE(GUI_CHANNEL_W * BOX_W);
            h = QUOTE(GUI_CHANNEL_H * BOX_H);
            tooltip = CSTRING(ChangeChannel);
            onMouseButtonUp = QUOTE([ARR_2('channel',_this select 1)] call FUNC(onKnob));
        };
        class VolumeKnob: GVAR(Knob) {
            idc = IDC_VOLUME;
            x = QUOTE(BOX_X + GUI_VOLUME_X * BOX_W);
            y = QUOTE(BOX_Y + GUI_VOLUME_Y * BOX_H);
            w = QUOTE(GUI_VOLUME_W * BOX_W);
            h = QUOTE(GUI_VOLUME_H * BOX_H);
            tooltip = CSTRING(ChangeVolume);
            onMouseButtonUp = QUOTE([ARR_2('volume',_this select 1)] call FUNC(onKnob));
        };
    };
};
