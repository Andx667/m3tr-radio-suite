#include "..\script_component.hpp"
/*
 * Author: Andx
 * Home page of the radio menu. Menu pages (GVAR(menuPages), page name -> function) take an
 * event: "render" returns the LCD fields (field name -> value, see RscRadioDialog.hpp), "key"
 * handles a pressed key (key names from the dialog's m3trs_keys[], e.g. "up", "ent", "esc", "1").
 * A page changes to another by setting GVAR(menuPage).
 *
 * Arguments:
 * 0: Event, "render" or "key" <STRING>
 * 1: Key, for "key" <STRING>
 *
 * Return Value:
 * LCD fields for "render" <HASHMAP>, otherwise nothing
 *
 * Example:
 * ["render"] call m3trs_common_fnc_menuHome
 *
 * Public: No
 */

params ["_event", ["_key", ""]];

private _radioId = GVAR(currentRadioId);

if (_event == "key") exitWith {
    // Up and down step through the channels like the channel knob
    switch (_key) do {
        case "up": {["channel", 0] call FUNC(onKnob)};
        case "down": {["channel", 1] call FUNC(onKnob)};
    };
};

private _channel = [_radioId, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
private _channelData = [_radioId, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent;
private _power = _channelData getVariable ["power", 0];
private _receiving = [_radioId, "receiving", false] call acre_sys_data_fnc_getScratchData;
private _transmitting = [_radioId, "PTTDown", false] call acre_sys_data_fnc_getScratchData;

// Full without batteries; below BATTERY_LOW the battery blinks
private _charge = 1;
if (GVAR(batteries)) then {
    _charge = ([_radioId, "getState", "batteryCharge"] call acre_sys_data_fnc_dataEvent) max 0;
    if (_charge < BATTERY_LOW && {diag_tickTime % 1 < 0.5}) then {_charge = 0};
};

createHashMapFromArray [
    ["channel", str (_channel + 1)],
    ["channel2", (["", "0"] select (_channel < 9)) + str (_channel + 1)],
    ["frequency", (_channelData getVariable ["frequencyRX", 0]) toFixed 3],
    ["modulation", "FM"],
    ["rxtx", ["RX", "TX"] select _transmitting],
    // The radio's number from its ACRE2 ID ("acre_m3trs_mr3000p_id_3" -> "03")
    ["own", (["", "0"] select (count ((_radioId splitString "_") select -1) < 2)) + ((_radioId splitString "_") select -1)],
    ["signal", ["NO", "RX"] select _receiving],
    ["signalLevel", parseNumber _receiving],
    ["secure", "NO"],
    ["squelch", "ON"],
    // Power in watts; LO below 1 W (no antenna fitted)
    ["power", ["LO", format ["%1W", round (_power / 1000)]] select (_power >= 1000)],
    ["battery", _charge],
    ["batteryBars", ceil (_charge * 4)]
]
