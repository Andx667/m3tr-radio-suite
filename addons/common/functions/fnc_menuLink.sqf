#include "..\script_component.hpp"
/*
 * Author: Andx
 * LINK status page of the radio menu: the power the radio transmits with (marked RACK when
 * mounted) and the strength of the signal it receives, or of the last one it heard
 * (handleMultipleTransmissions keeps it), and the grid the last heard station reported at the
 * start of its transmission, if its radio had a GPS fix. See menuHome for the events.
 *
 * Arguments:
 * 0: Event, "render" or "key" <STRING>
 *
 * Return Value:
 * LCD fields for "render" <HASHMAP>, false for "key" (uses no keys) <BOOL>
 *
 * Example:
 * ["render"] call m3trs_common_fnc_menuLink
 *
 * Public: No
 */

params ["_event"];

if (_event == "key") exitWith {false};

private _radioId = GVAR(currentRadioId);
private _power = ([_radioId, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent) getVariable ["power", 0];
private _rackPower = [_radioId, "getState", "rackPower"] call acre_sys_data_fnc_dataEvent;
private _signal = [_radioId, "signal"] call acre_sys_data_fnc_getScratchData;
private _receiving = [_radioId, "receiving", false] call acre_sys_data_fnc_getScratchData;
private _heardPosition = [_radioId, "heardPosition"] call acre_sys_data_fnc_getScratchData;

createHashMapFromArray [
    ["title", "LINK"],
    // Watts, or mW below 1 W (no antenna fitted)
    ["line1", (["PWR " + format ["%1mW", round _power], format ["PWR %1W", round (_power / 1000)]] select (_power >= 1000)) + (["", " RACK"] select (!isNil "_rackPower" && {_rackPower > 0}))],
    ["line2", if (isNil "_signal") then {"NO SIGNAL YET"} else {format ["%1 %2 dBm", ["LAST", "RX"] select _receiving, round _signal]}],
    ["hint", switch (true) do {
        case (isNil "_heardPosition"): {""};
        case (_heardPosition isEqualTo []): {"FROM NO GPS"};
        default {"FROM GRID " + mapGridPosition ASLToAGL _heardPosition};
    }]
]
