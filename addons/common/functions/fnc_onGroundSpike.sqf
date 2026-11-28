#include "..\script_component.hpp"
/*
 * Author: Andx
 * Keeps an M3TRS radio's antenna right around ACRE2's ground spike antenna (VHF30108). ACRE2
 * connects and disconnects it on the server; on disconnecting it fits the radio's default antenna,
 * not the one that was fitted. So this remembers which radio a ground spike antenna was connected
 * to and fits the radio's own antenna again afterwards (none taken off: the default component
 * stays, see removeAntenna). Runs after ACRE2's handlers of its events (acre_sys_gsa_connectGsa,
 * acre_sys_gsa_disconnectGsa), on the server.
 *
 * Arguments:
 * 0: "connected" or "disconnected" <STRING>
 * 1: ACRE2's event arguments: ground spike antenna, then for "connected" the radio ID <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["connected", [_gsa, "acre_m3trs_m3tr_id_1", player]] call m3trs_common_fnc_onGroundSpike
 *
 * Public: No
 */

params ["_event", "_args"];
_args params ["_gsa", ["_radioId", ""]];

if (_event == "connected") exitWith {
    // Only M3TRS radios, and only when ACRE2 connected it (it refuses a second connection)
    if (getNumber (([_radioId] call FUNC(getRadioConfig)) >> "m3trs_isRadio") != 1) exitWith {};
    private _state = [_radioId, "getState", "externalAntennaConnected"] call acre_sys_data_fnc_dataEvent;
    if (isNil "_state" || {!((_state select 0) && {(_state select 1) isEqualTo _gsa})}) exitWith {};
    _gsa setVariable [QGVAR(groundSpikeRadio), _radioId];
};

// ACRE2's disconnect doesn't pass the radio and has cleared it on the antenna by now
_radioId = _gsa getVariable [QGVAR(groundSpikeRadio), ""];
if (_radioId == "") exitWith {};
private _state = [_radioId, "getState", "externalAntennaConnected"] call acre_sys_data_fnc_dataEvent;
// Still connected: ACRE2 didn't disconnect (e.g. radio gone); keep watching
if (isNil "_state" || {_state select 0}) exitWith {};
_gsa setVariable [QGVAR(groundSpikeRadio), nil];

private _antenna = [_radioId, "getState", "antenna"] call acre_sys_data_fnc_dataEvent;
if (isNil "_antenna" || {_antenna == ""}) exitWith {};
[_radioId, 0, _antenna, call acre_main_fnc_fastHashCreate, true] call acre_sys_components_fnc_attachSimpleComponent;
