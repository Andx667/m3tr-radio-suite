#include "gui_layout_vehicle.hpp"

// Window of an M3TR mounted in its vehicle installation (ACRE_TRS_M3TR_VEHICLE): the radio in the
// VT3050C mount with the amplifier, seen from the front. The picture is twice as wide as high;
// the box is as large as fits 85 % of the screen height and 95 % of its width.
#define VBOX_H ((0.85 * safeZoneH) min (0.95 * safeZoneW * pixelH / pixelW / 2))
#define VBOX_W (VBOX_H * 2 * pixelW / pixelH)
#define VBOX_X (0.5 - VBOX_W / 2)
#define VBOX_Y (0.5 - VBOX_H / 2)

class GVAR(VehicleDialog): EGVAR(common,RadioDialog) {
    class controlsBackground {
        class Radio: RscPicture {
            idc = -1;
            text = QPATHTOF(data\ui\trs_m3tr_vehicle_gui_ca.paa);
            x = QUOTE(VBOX_X);
            y = QUOTE(VBOX_Y);
            w = QUOTE(VBOX_W);
            h = QUOTE(VBOX_H);
        };
    };

    class controls {
        // The LCD covers the display texture, which has a fixed reading baked in.
        class DisplayChannel: EGVAR(common,DisplayLine) {
            idc = IDC_DISPLAY_CHANNEL;
            x = QUOTE(VBOX_X + GUI_VEHICLE_DISPLAY_X * VBOX_W);
            y = QUOTE(VBOX_Y + GUI_VEHICLE_DISPLAY_Y * VBOX_H);
            w = QUOTE(GUI_VEHICLE_DISPLAY_W * VBOX_W);
            h = QUOTE(GUI_VEHICLE_DISPLAY_H * VBOX_H / 2);
            sizeEx = QUOTE(GUI_VEHICLE_DISPLAY_H * VBOX_H * 0.42);
            colorBackground[] = {0.741, 0.89, 0.937, 1}; // the LCD in the render
        };
        class DisplayFrequency: DisplayChannel {
            idc = IDC_DISPLAY_FREQUENCY;
            y = QUOTE(VBOX_Y + (GUI_VEHICLE_DISPLAY_Y + GUI_VEHICLE_DISPLAY_H / 2) * VBOX_H);
        };

        // Knob pictures (one per position, set by renderGui) under the invisible knob buttons
        class ChannelPicture: RscPicture {
            idc = IDC_CHANNEL_PICTURE;
            text = QPATHTOF(data\ui\knobs_vehicle\channel_0_ca.paa);
            x = QUOTE(VBOX_X + GUI_VEHICLE_CHANNEL_X * VBOX_W);
            y = QUOTE(VBOX_Y + GUI_VEHICLE_CHANNEL_Y * VBOX_H);
            w = QUOTE(GUI_VEHICLE_CHANNEL_W * VBOX_W);
            h = QUOTE(GUI_VEHICLE_CHANNEL_H * VBOX_H);
        };
        class VolumePicture: RscPicture {
            idc = IDC_VOLUME_PICTURE;
            text = QPATHTOF(data\ui\knobs_vehicle\volume_4_ca.paa);
            x = QUOTE(VBOX_X + GUI_VEHICLE_VOLUME_X * VBOX_W);
            y = QUOTE(VBOX_Y + GUI_VEHICLE_VOLUME_Y * VBOX_H);
            w = QUOTE(GUI_VEHICLE_VOLUME_W * VBOX_W);
            h = QUOTE(GUI_VEHICLE_VOLUME_H * VBOX_H);
        };
        class PowerPicture: RscPicture {
            idc = IDC_POWER_PICTURE;
            text = QPATHTOF(data\ui\knobs_vehicle\power_1_ca.paa);
            x = QUOTE(VBOX_X + GUI_VEHICLE_POWER_X * VBOX_W);
            y = QUOTE(VBOX_Y + GUI_VEHICLE_POWER_Y * VBOX_H);
            w = QUOTE(GUI_VEHICLE_POWER_W * VBOX_W);
            h = QUOTE(GUI_VEHICLE_POWER_H * VBOX_H);
        };

        class ChannelKnob: EGVAR(common,Knob) {
            idc = IDC_CHANNEL;
            x = QUOTE(VBOX_X + GUI_VEHICLE_CHANNEL_X * VBOX_W);
            y = QUOTE(VBOX_Y + GUI_VEHICLE_CHANNEL_Y * VBOX_H);
            w = QUOTE(GUI_VEHICLE_CHANNEL_W * VBOX_W);
            h = QUOTE(GUI_VEHICLE_CHANNEL_H * VBOX_H);
            onMouseButtonUp = QUOTE([ARR_2('channel',_this select 1)] call EFUNC(common,onKnob));
        };
        class VolumeKnob: EGVAR(common,Knob) {
            idc = IDC_VOLUME;
            x = QUOTE(VBOX_X + GUI_VEHICLE_VOLUME_X * VBOX_W);
            y = QUOTE(VBOX_Y + GUI_VEHICLE_VOLUME_Y * VBOX_H);
            w = QUOTE(GUI_VEHICLE_VOLUME_W * VBOX_W);
            h = QUOTE(GUI_VEHICLE_VOLUME_H * VBOX_H);
            onMouseButtonUp = QUOTE([ARR_2('volume',_this select 1)] call EFUNC(common,onKnob));
        };
        class PowerKnob: EGVAR(common,Knob) {
            idc = IDC_POWER;
            x = QUOTE(VBOX_X + GUI_VEHICLE_POWER_X * VBOX_W);
            y = QUOTE(VBOX_Y + GUI_VEHICLE_POWER_Y * VBOX_H);
            w = QUOTE(GUI_VEHICLE_POWER_W * VBOX_W);
            h = QUOTE(GUI_VEHICLE_POWER_H * VBOX_H);
            onMouseButtonUp = QUOTE([ARR_2('power',_this select 1)] call EFUNC(common,onKnob));
        };
    };
};
