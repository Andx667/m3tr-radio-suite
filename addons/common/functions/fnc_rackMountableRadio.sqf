#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns whether a radio can be mounted in a M3TRS rack: the rack is empty and has an entry for the radio in its m3trs_radios class. ACRE2 rack interface.
 *
 * Arguments:
 * 0: Rack ID <STRING>
 * 1: Event name <STRING>
 * 2: Radio ID <STRING>
 *
 * Return Value:
 * Mountable <BOOL>
 *
 * Example:
 * ["acre_m3trs_m3tr_vehicle_id_1", "mountableRadio", "acre_m3trs_m3tr_id_1"] call m3trs_common_fnc_rackMountableRadio
 *
 * Public: No
 */

params ["_rackId", "", "_radioId"];

if (([_rackId] call acre_sys_rack_fnc_getMountedRadio) != "") exitWith {false};

// A radio ID, or a radio class when a rack is set up with its radio already mounted
private _baseClass = getText (configFile >> "CfgWeapons" >> _radioId >> "acre_baseClass");
if (_baseClass == "") then {_baseClass = _radioId};

isClass (([_rackId] call FUNC(getRadioConfig)) >> "m3trs_radios" >> _baseClass)
