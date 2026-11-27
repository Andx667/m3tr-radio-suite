#include "..\script_component.hpp"
/*
 * Author: Andx
 * Turns a knob on the radio dialog: left click turns it up, right click down. Volume all the way down switches the radio off.
 *
 * Arguments:
 * 0: Knob, "channel" or "volume" <STRING>
 * 1: Mouse button <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["volume", 0] call trs_mr3000p_fnc_onKnob
 *
 * Public: No
 */

params ["_knob", "_button"];

private _step = [1, -1] select (_button == 1);
private _radioId = GVAR(currentRadioId);

if (_knob == "volume") then {
    private _volume = [_radioId, "getState", "volume"] call acre_sys_data_fnc_dataEvent;
    // Snap to whole knob steps, so a default volume between steps can't land just above off
    private _new = (((round (_volume / VOLUME_STEP) + _step) * VOLUME_STEP) max 0) min 1;
    if (_new == _volume) exitWith {};
    ["setVolume", _new] call acre_sys_data_fnc_guiDataEvent;
    // Allow for float rounding: anything below half a step is the off position
    ["setOnOffState", parseNumber (_new > VOLUME_STEP / 2)] call acre_sys_data_fnc_guiDataEvent;
    ["Acre_GenericClick", [0, 0, 0], [0, 0, 0], _new ^ 3, false] call acre_sys_sounds_fnc_playSound;
} else {
    private _channel = [_radioId, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
    private _new = ((_channel + _step) max 0) min (CHANNEL_COUNT - 1);
    if (_new == _channel) exitWith {};
    ["setCurrentChannel", _new] call acre_sys_data_fnc_guiDataEvent;
    ["Acre_GenericClick", [0, 0, 0], [0, 0, 0], 1, false] call acre_sys_sounds_fnc_playSound;
};

[] call FUNC(renderGui);
