#include "..\script_component.hpp"
/*
 * Author: Andx
 * Updates the radio dialog: LCD reading, knob positions and knob tooltips.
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

private _radioId = GVAR(currentRadioId);
private _on = ([_radioId, "getOnOffState"] call acre_sys_data_fnc_dataEvent) == 1;
private _channel = [_radioId, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
private _volume = [_radioId, "getState", "volume"] call acre_sys_data_fnc_dataEvent;
private _frequency = ([_radioId, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent) getVariable ["frequencyRX", 0];

private _reading = format [LLSTRING(DisplayChannel), _channel + 1];
if (GVAR(batteries)) then {
    // Battery level next to the channel: "CH 3 74%", "CH 3 LOW" below 10 %
    private _charge = [_radioId, "getState", "batteryCharge"] call acre_sys_data_fnc_dataEvent;
    _reading = format ["%1 %2", _reading, [format ["%1%2", round (_charge * 100), "%"], LLSTRING(DisplayBatteryLow)] select (_charge < BATTERY_LOW)];
};
(_display displayCtrl IDC_DISPLAY_CHANNEL) ctrlSetText (["", _reading] select _on);
(_display displayCtrl IDC_DISPLAY_FREQUENCY) ctrlSetText (["", format ["%1 MHz", _frequency toFixed 3]] select _on);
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
