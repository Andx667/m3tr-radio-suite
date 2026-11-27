#include "..\script_component.hpp"
/*
 * Author: Andx
 * Turns a knob on the radio dialog: left click turns it up, right click down. The power knob
 * switches on with left click and off with right click. On radios with m3trs_volumeIsPower,
 * volume all the way down switches the radio off.
 *
 * Arguments:
 * 0: Knob, "channel", "volume" or "power" <STRING>
 * 1: Mouse button <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["volume", 0] call m3trs_common_fnc_onKnob
 *
 * Public: No
 */

params ["_knob", "_button"];

private _step = [1, -1] select (_button == 1);
private _radioId = GVAR(currentRadioId);

switch (_knob) do {
    case "volume": {
        private _volume = [_radioId, "getState", "volume"] call acre_sys_data_fnc_dataEvent;
        // Snap to whole knob steps, so a default volume between steps can't land just above off
        private _new = (((round (_volume / VOLUME_STEP) + _step) * VOLUME_STEP) max 0) min 1;
        if (_new == _volume) exitWith {};
        ["setVolume", _new] call acre_sys_data_fnc_guiDataEvent;
        if (getNumber (([_radioId] call FUNC(getRadioConfig)) >> "m3trs_volumeIsPower") == 1) then {
            // Allow for float rounding: anything below half a step is the off position
            ["setOnOffState", parseNumber (_new > VOLUME_STEP / 2)] call acre_sys_data_fnc_guiDataEvent;
        };
        ["Acre_GenericClick", [0, 0, 0], [0, 0, 0], _new ^ 3, false] call acre_sys_sounds_fnc_playSound;
    };
    case "channel": {
        private _channel = [_radioId, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
        private _last = count ([_radioId, "getState", "channels"] call acre_sys_data_fnc_dataEvent) - 1;
        private _new = ((_channel + _step) max 0) min _last;
        if (_new == _channel) exitWith {};
        ["setCurrentChannel", _new] call acre_sys_data_fnc_guiDataEvent;
        ["Acre_GenericClick", [0, 0, 0], [0, 0, 0], 1, false] call acre_sys_sounds_fnc_playSound;
    };
    case "power": {
        private _on = parseNumber (_step > 0);
        if (_on == ([_radioId, "getOnOffState"] call acre_sys_data_fnc_dataEvent)) exitWith {};
        ["setOnOffState", _on] call acre_sys_data_fnc_guiDataEvent;
        ["Acre_GenericClick", [0, 0, 0], [0, 0, 0], 1, false] call acre_sys_sounds_fnc_playSound;
    };
};

[] call FUNC(renderGui);
