#include "..\script_component.hpp"
/*
 * Author: Andx
 * Switches the radio on or off, or starts its boot (use startBoot for that). A racked
 * radio also lights or darkens its object's display (updateDisplay). ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data 1 for on, RADIO_BOOTING for booting, 0 for off <NUMBER>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1", "setOnOffState", nil, _radioData] call m3trs_common_fnc_setOnOffState
 *
 * Public: No
 */

params ["_radioId", "", "_eventData", "_radioData"];

// The battery drains only while on: store its charge up to now. ACRE2 runs this event on every
// machine, so this writes the radio data directly instead of sending another event.
if (GVAR(batteries)) then {
    private _battery = _radioData getVariable ["battery", ["", 0, 0]];
    if ((_battery select 0) != "") then {
        _radioData setVariable ["battery", [_battery select 0, [_radioId, _radioData] call FUNC(getBatteryCharge), CBA_missionTime]];
    };
};
_radioData setVariable ["radioOn", _eventData];
if (_eventData == RADIO_BOOTING) then {_radioData setVariable ["bootStart", CBA_missionTime]};

// A racked radio's object may show it on its model (the radio station's display)
if (hasInterface && {(_radioData getVariable ["rackPower", 0]) > 0}) then {
    private _rackId = [_radioId] call acre_sys_rack_fnc_getRackFromRadio;
    private _object = [_rackId] call acre_sys_rack_fnc_getVehicleFromRack;
    if (!isNull _object) then {[_object, _eventData > 0] call FUNC(updateDisplay)};
};
