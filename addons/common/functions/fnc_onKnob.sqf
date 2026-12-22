#include "..\script_component.hpp"
/*
 * Author: Andx
 * Turns a knob on the radio dialog: left click turns it up, right click down. The power knob
 * (mode switch) steps OFF, RX (receive only, radio state rxOnly) and RX-TX. On radios with
 * m3trs_volumeIsPower, volume all the way down switches the radio off. Switching on boots it
 * (startBoot).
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
            // Only a change counts, so turning the volume further up doesn't restart the boot.
            private _on = _new > VOLUME_STEP / 2;
            private _wasOn = ([_radioId, "getState", "radioOn"] call acre_sys_data_fnc_dataEvent) > 0;
            if (_on isEqualTo _wasOn) exitWith {};
            if (_on) then {
                [_radioId] call FUNC(startBoot);
            } else {
                ["setOnOffState", 0] call acre_sys_data_fnc_guiDataEvent;
            };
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
        // OFF, RX (receive only), RX-TX. Switching on from OFF passes RX first, like the real switch.
        // radioOn, not getOnOffState: a radio with an empty battery reports off but is switched on.
        private _on = ([_radioId, "getState", "radioOn"] call acre_sys_data_fnc_dataEvent) > 0;
        private _rxOnly = [_radioId, "getState", "rxOnly"] call acre_sys_data_fnc_dataEvent;
        private _position = [0, [2, 1] select (!isNil "_rxOnly" && {_rxOnly})] select _on;
        private _new = ((_position + _step) max 0) min 2;
        if (_new == _position) exitWith {};
        if (_new > 0) then {[_radioId, "setState", ["rxOnly", _new == 1]] call acre_sys_data_fnc_dataEvent};
        if (_new == 0) then {["setOnOffState", 0] call acre_sys_data_fnc_guiDataEvent};
        if (_new > 0 && {!_on}) then {[_radioId] call FUNC(startBoot)};
        ["Acre_GenericClick", [0, 0, 0], [0, 0, 0], 1, false] call acre_sys_sounds_fnc_playSound;
    };
};

[] call FUNC(renderGui);
