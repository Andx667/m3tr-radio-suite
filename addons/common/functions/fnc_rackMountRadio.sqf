#include "..\script_component.hpp"
/*
 * Author: Andx
 * Mounts a radio in a M3TRS rack: connects the rack's radio connector to the radio's vehicle connector, so the radio uses the rack's antenna, sets the radio's rackPower state to the transmit power in the rack's entry for that radio, and shows the radio on the rack object's model (fnc_rackShowRadio, fnc_updateDisplay). ACRE2 rack interface.
 *
 * Arguments:
 * 0: Rack ID <STRING>
 * 1: Event name <STRING>
 * 2: Radio ID <STRING>
 * 3: Rack data <HASH>
 * 4: Event came from another machine <BOOL> (default: false)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_m3trs_m3tr_vehicle_id_1", "mountRadio", "acre_m3trs_m3tr_id_1"] call m3trs_common_fnc_rackMountRadio
 *
 * Public: No
 */

params ["_rackId", "", "_radioId", "", ["_remote", false]];

[_rackId, RACK_CONNECTOR_RADIO, _radioId, RADIO_CONNECTOR_RACK, call acre_main_fnc_fastHashCreate, false] call acre_sys_components_fnc_attachComplexComponent;

private _radioClass = configName ([_radioId] call FUNC(getRadioConfig));
private _power = getNumber (([_rackId] call FUNC(getRadioConfig)) >> "m3trs_radios" >> _radioClass >> "transmitPower");
// Switched on, but without a charged battery: vehicle power brings it back on. ACRE2 runs this
// event on every machine, so only the one where the radio was mounted starts the boot. A new
// rack's radio may have no data yet.
private _radioOn = [_radioId, "getState", "radioOn"] call acre_sys_data_fnc_dataEvent;
private _boot = !_remote && {!isNil "_radioOn"} && {_radioOn > 0}
    && {([_radioId, "getOnOffState"] call acre_sys_data_fnc_dataEvent) == 0};
// A racked radio runs on vehicle power: store the battery charge up to now. Radio states are
// synced, so only the machine where the radio was mounted sets them.
if (!_remote) then {
    [_radioId] call FUNC(updateBattery);
    [_radioId, "setStateCritical", ["rackPower", _power]] call acre_sys_data_fnc_dataEvent;
};
if (_boot) then {[_radioId] call FUNC(startBoot)};

// The object's model may show the radio (the radio station): animateSource is global, the display
// is lit locally on every machine (this event runs on each). A radio that boots now lights it
// through setOnOffState.
if (!_remote) then {[_rackId, true] call FUNC(rackShowRadio)};
if (hasInterface) then {
    private _object = [_rackId] call acre_sys_rack_fnc_getVehicleFromRack;
    if (!isNull _object) then {[_object, !isNil "_radioOn" && {_radioOn > 0}] call FUNC(updateDisplay)};
};
