class RscText;
class RscButton;

// Base controls for the radio dialogs. Each radio's dialog places them from its gui_layout.hpp.

class GVAR(DisplayLine): RscText {
    style = 2; // ST_CENTER
    font = "EtelkaMonospacePro";
    colorText[] = {0.15, 0.18, 0.25, 1};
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
};
