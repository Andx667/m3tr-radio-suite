#include "..\script_component.hpp"
/*
 * Author: Andx
 * Shows or hides a rack's radio on the model of the object the rack is in (the M3TR radio
 * station), when a radio is mounted or unmounted. The object's AcreRacks entry names a user
 * animation source (m3trs_emptySource) whose phase is 1 while the rack is empty; entries without
 * one are left alone. Run where the radio was mounted or unmounted; animateSource's effect is
 * global, JIP included.
 *
 * Arguments:
 * 0: Rack ID <STRING>
 * 1: Radio mounted <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_m3trs_vehicle_id_1", true] call m3trs_common_fnc_rackShowRadio
 *
 * Public: No
 */

params ["_rackId", "_mounted"];

private _object = [_rackId] call acre_sys_rack_fnc_getVehicleFromRack;
if (isNull _object) exitWith {};

// ACRE2 keeps the rack's short name, not its config entry, so the entry is found by that
private _shortName = [_rackId, "getState", "shortName"] call acre_sys_data_fnc_dataEvent;
private _entries = configProperties [configOf _object >> "AcreRacks", "isClass _x", true] select {getText (_x >> "shortName") == _shortName};
if (_entries isEqualTo []) exitWith {};

private _source = getText ((_entries select 0) >> "m3trs_emptySource");
if (_source == "") exitWith {};

_object animateSource [_source, parseNumber !_mounted, true];
