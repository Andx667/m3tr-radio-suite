#include "..\script_component.hpp"
/*
 * Author: Andx
 * Updates the radio dialog: LCD reading and knob tooltips.
 *
 * Arguments:
 * 0: Radio dialog <DISPLAY> (default: the open radio dialog)
 *
 * Return Value:
 * None
 *
 * Example:
 * [findDisplay 17300] call trs_common_fnc_renderGui
 *
 * Public: No
 */

params [["_display", findDisplay IDD_RADIO, [displayNull]]];

private _radioId = GVAR(currentRadioId);
private _on = ([_radioId, "getOnOffState"] call acre_sys_data_fnc_dataEvent) == 1;
private _channel = [_radioId, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
private _volume = [_radioId, "getState", "volume"] call acre_sys_data_fnc_dataEvent;
private _frequency = ([_radioId, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent) getVariable ["frequencyRX", 0];

(_display displayCtrl IDC_DISPLAY_CHANNEL) ctrlSetText (["", format [LLSTRING(DisplayChannel), _channel + 1]] select _on);
(_display displayCtrl IDC_DISPLAY_FREQUENCY) ctrlSetText (["", format ["%1 MHz", _frequency toFixed 3]] select _on);
(_display displayCtrl IDC_CHANNEL) ctrlSetTooltip format ["%1: %2", LLSTRING(ChangeChannel), _channel + 1];
(_display displayCtrl IDC_VOLUME) ctrlSetTooltip format ["%1: %2%3", LLSTRING(ChangeVolume), round (_volume * 100), "%"];
// Only radios with a separate power switch have this control; displayCtrl returns null otherwise
(_display displayCtrl IDC_POWER) ctrlSetTooltip format ["%1: %2", LLSTRING(Power), [LLSTRING(Off), LLSTRING(On)] select _on];
