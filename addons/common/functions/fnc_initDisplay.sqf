#include "..\script_component.hpp"
/*
 * Author: Andx
 * Shows the current state on the lit display of an object with a rack (the M3TR radio station),
 * for players who were there when it was created and for JIP players: the radio only exists once
 * the server has set the rack up (initStation), and its on/off changes after that arrive through
 * setOnOffState, mounting and unmounting. An empty rack leaves the display dark. Run on clients,
 * from the object's InitPost.
 *
 * Arguments:
 * 0: Object with a lit display <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call m3trs_common_fnc_initDisplay
 *
 * Public: No
 */

params [["_object", objNull, [objNull]]];

if (!hasInterface || {isNull _object}) exitWith {};

[{
    params ["_object"];
    isNull _object || {
        private _racks = [_object] call acre_api_fnc_getVehicleRacks;
        _racks isNotEqualTo [] && {
            private _radioId = [_racks select 0] call acre_api_fnc_getMountedRackRadio;
            _radioId == "" || {[_radioId] call acre_sys_radio_fnc_radioExists}
        }
    }
}, {
    params ["_object"];
    if (isNull _object) exitWith {};
    private _radioId = [([_object] call acre_api_fnc_getVehicleRacks) select 0] call acre_api_fnc_getMountedRackRadio;
    // An empty rack: the display stays dark, hidden with the radio (rackShowRadio)
    if (_radioId == "") exitWith {};
    private _on = [_radioId, "getOnOffState"] call acre_sys_data_fnc_dataEvent;
    [_object, !isNil "_on" && {_on > 0}] call FUNC(updateDisplay);
}, [_object]] call CBA_fnc_waitUntilAndExecute;
