#include "..\script_component.hpp"
/*
 * Author: Andx
 * Updates the radio dialog: LCD (fields from the current menu page, see menuHome), knob
 * positions and knob tooltips.
 *
 * Arguments:
 * 0: Radio dialog <DISPLAY> (default: the open radio dialog)
 *
 * Return Value:
 * None
 *
 * Example:
 * [findDisplay 17300] call m3trs_common_fnc_renderGui
 *
 * Public: No
 */

params [["_display", findDisplay IDD_RADIO, [displayNull]]];

if (isNull _display) exitWith {};

private _radioId = GVAR(currentRadioId);
private _on = ([_radioId, "getOnOffState"] call acre_sys_data_fnc_dataEvent) == 1;
private _channel = [_radioId, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
private _volume = [_radioId, "getState", "volume"] call acre_sys_data_fnc_dataEvent;

// The dialog's LCD controls, looked up once per dialog (openGui clears the list)
if (GVAR(lcdControls) isEqualTo []) then {
    private _dialog = configFile >> getText (GVAR(currentGuiConfig) >> "m3trs_dialog") >> "controls";
    {
        private _config = _dialog >> ctrlClassName _x;
        if (getNumber (_config >> "m3trs_lcd") == 1) then {
            private _format = getText (_config >> "m3trs_format");
            GVAR(lcdControls) pushBack [_x, getText (_config >> "m3trs_field"), [_format, "%1"] select (_format == ""), getNumber (_config >> "m3trs_segment")];
        };
    } forEach allControls _display;
};
private _fields = if (_on) then {["render"] call (GVAR(menuPages) get GVAR(menuPage))} else {createHashMap};
{
    _x params ["_ctrl", "_field", "_format", "_segment"];
    _ctrl ctrlShow _on;
    if (_on && {_field != ""}) then {
        private _value = _fields getOrDefault [_field, ""];
        switch (true) do {
            case (_segment > 0): {_ctrl ctrlShow (_value >= _segment)};
            case (ctrlType _ctrl == 8): {_ctrl progressSetPosition _value}; // CT_PROGRESS
            default {_ctrl ctrlSetText format [_format, _value]};
        };
    };
} forEach GVAR(lcdControls);

(_display displayCtrl IDC_CHANNEL) ctrlSetTooltip format ["%1: %2", LLSTRING(ChangeChannel), _channel + 1];
(_display displayCtrl IDC_VOLUME) ctrlSetTooltip format ["%1: %2%3", LLSTRING(ChangeVolume), round (_volume * 100), "%"];
// Knob pictures, one per position (tools/build_models.py gui step). Only radios with a
// separate power switch have the power controls; displayCtrl returns null otherwise.
private _knobImages = getText (GVAR(currentGuiConfig) >> "m3trs_knobImages");
if (_knobImages != "") then {
    {
        _x params ["_idc", "_knob", "_position"];
        (_display displayCtrl _idc) ctrlSetText format [_knobImages, _knob, _position];
    } forEach [
        [IDC_CHANNEL_PICTURE, "channel", _channel],
        [IDC_VOLUME_PICTURE, "volume", round (_volume / VOLUME_STEP)],
        [IDC_POWER_PICTURE, "power", parseNumber _on]
    ];
};
(_display displayCtrl IDC_POWER) ctrlSetTooltip format ["%1: %2", LLSTRING(Power), [LLSTRING(Off), LLSTRING(On)] select _on];
