#include "..\script_component.hpp"
/*
 * Author: Andx
 * Mounts a radio in a M3TRS rack: connects the rack's radio connector to the radio's vehicle connector, so the radio uses the rack's antenna, and sets the radio's rackPower state to the transmit power in the rack's entry for that radio. ACRE2 rack interface.
 *
 * Arguments:
 * 0: Rack ID <STRING>
 * 1: Event name <STRING>
 * 2: Radio ID <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_m3trs_m3tr_vehicle_id_1", "mountRadio", "acre_m3trs_m3tr_id_1"] call m3trs_common_fnc_rackMountRadio
 *
 * Public: No
 */

params ["_rackId", "", "_radioId"];

[_rackId, RACK_CONNECTOR_RADIO, _radioId, RADIO_CONNECTOR_RACK, call acre_main_fnc_fastHashCreate, false] call acre_sys_components_fnc_attachComplexComponent;

private _radioClass = configName ([_radioId] call FUNC(getRadioConfig));
private _power = getNumber (([_rackId] call FUNC(getRadioConfig)) >> "m3trs_radios" >> _radioClass >> "transmitPower");
// A racked radio runs on vehicle power: store the battery charge up to now
[_radioId] call FUNC(updateBattery);
[_radioId, "setState", ["rackPower", _power]] call acre_sys_data_fnc_dataEvent;
