#include "..\script_component.hpp"
/*
 * Author: Andx
 * Home page of the radio menu. Menu pages (GVAR(menuPages), page name -> function, in the order
 * of GVAR(menuOrder)) take an event: "render" returns the LCD fields (field name -> value, see
 * RscRadioDialog.hpp), "key" gets a key's action and digit (see menuKey) and returns whether the
 * page used it; menuKey handles the rest. The home page uses the home layout of the LCD, the other
 * pages the menu layout (title, number, line1, line2, hint).
 *
 * Arguments:
 * 0: Event, "render" or "key" <STRING>
 * 1: Action, for "key" <STRING>
 * 2: Digit, for "key" <STRING>
 *
 * Return Value:
 * LCD fields for "render" <HASHMAP>, whether the key was used for "key" <BOOL>
 *
 * Example:
 * ["render"] call m3trs_common_fnc_menuHome
 *
 * Public: No
 */

params ["_event", ["_action", ""], ["_digit", ""]];

private _radioId = GVAR(currentRadioId);

// Up and down (the MR3000P's arrow keys) step through the channels like the channel knob
if (_event == "key") exitWith {
    if !(_action in ["up", "down"]) exitWith {false};
    ["channel", parseNumber (_action == "down")] call FUNC(onKnob);
    true
};

private _channel = [_radioId, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
private _channelData = [_radioId, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent;
private _power = _channelData getVariable ["power", 0];
// Channel name set by the mission (see registerPresets), cut to the space on the displays
private _nameIndex = ["label", "name", "description"] findIf {(_channelData getVariable [_x, ""]) != ""};
private _channelName = ["", (_channelData getVariable (["label", "name", "description"] select (_nameIndex max 0))) select [0, CHANNEL_NAME_LENGTH]] select (_nameIndex != -1);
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
    ["channelName", _channelName],
    ["frequency", (_channelData getVariable ["frequencyRX", 0]) toFixed 3],
    ["modulation", "FM"],
    ["rxtx", ["RX", "TX"] select _transmitting],
    // The radio's number from its ACRE2 ID ("acre_m3trs_mr3000p_id_3" -> "03")
    ["own", (["", "0"] select (count ((_radioId splitString "_") select -1) < 2)) + ((_radioId splitString "_") select -1)],
    ["signal", ["NO", "RX"] select _receiving],
    ["signalLevel", parseNumber _receiving],
    ["secure", "NO"],
    // Tone squelch: the CTCSS tone in whole Hz (the field is narrow), or OFF
    ["squelch", [(_channelData getVariable ["CTCSSRx", 0]) toFixed 0, "OFF"] select ((_channelData getVariable ["CTCSSRx", 0]) == 0)],
    // Power in watts; LO below 1 W (no antenna fitted)
    ["power", ["LO", format ["%1W", round (_power / 1000)]] select (_power >= 1000)],
    ["battery", _charge],
    ["batteryBars", ceil (_charge * 4)]
]
