#include "..\script_component.hpp"
/*
 * Author: Andx
 * BAT status page of the radio menu: the battery's charge and how long it lasts switched on (not
 * counting transmissions), or in a rack vehicle power and the battery charging. See menuHome for the events.
 *
 * Arguments:
 * 0: Event, "render" or "key" <STRING>
 *
 * Return Value:
 * LCD fields for "render" <HASHMAP>, false for "key" (uses no keys) <BOOL>
 *
 * Example:
 * ["render"] call m3trs_common_fnc_menuBattery
 *
 * Public: No
 */

params ["_event"];

if (_event == "key") exitWith {false};

private _radioId = GVAR(currentRadioId);
private _rackPower = [_radioId, "getState", "rackPower"] call acre_sys_data_fnc_dataEvent;
private _charge = [_radioId, "getState", "batteryCharge"] call acre_sys_data_fnc_dataEvent;

private _lines = switch (true) do {
    case (!isNil "_rackPower" && {_rackPower > 0}): {
        switch (true) do {
            case (!GVAR(batteries) || {_charge < 0}): {["EXT", "VEHICLE POWER"]};
            case (_charge >= 1): {["EXT", "BATTERY FULL"]};
            case (GVAR(rackChargeTime) <= 0): {["EXT", format ["BATTERY %1%2", round (_charge * 100), "%"]]};
            default {["EXT", format ["CHARGING %1%2", floor (_charge * 100), "%"]]};
        }
    };
    case (!GVAR(batteries)): {["---", "NOT IN USE"]};
    case (_charge < 0): {["NONE", "NO BATTERY"]};
    default {
        private _minutes = floor (_charge * ([_radioId] call FUNC(getBatteryLife)) / 60);
        [
            format ["%1%2", round (_charge * 100), "%"],
            format ["%1:%2%3 LEFT", floor (_minutes / 60), ["", "0"] select (_minutes % 60 < 10), _minutes % 60]
        ]
    };
};

createHashMapFromArray [
    ["title", "BATTERY"],
    ["line1", _lines select 0],
    ["line2", _lines select 1],
    ["hint", ""]
]
