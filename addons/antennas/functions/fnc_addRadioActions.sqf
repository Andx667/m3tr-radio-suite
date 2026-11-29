#include "..\script_component.hpp"
/*
 * Author: Andx
 * Adds the antenna entry (and the GPS entry, for radios that take a GPS antenna) to ACRE2's radio
 * menu for each M3TRS radio a unit carries and doesn't have one yet. Entries are never removed (ACE has no public function for that); an entry only
 * shows while its radio is carried, so a radio that was dropped or mounted in a rack hides it.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call m3trs_antennas_fnc_addRadioActions
 *
 * Public: No
 */

params ["_unit"];

if (isNull _unit) exitWith {};

private _added = _unit getVariable [QGVAR(radios), []];
{
    private _action = [
        QGVAR(antenna),
        LLSTRING(Antenna),
        "",
        {},
        {(_this select 2) in ([_this select 1] call EFUNC(common,getCarriedRadios))},
        {[_this select 2] call FUNC(antennaActions)},
        _x,
        {[0, 0, 0]},
        2,
        [false, false, false, false, false],
        {
            // Show the fitted antenna in the entry: "Antenna: MR3000P Antenna" / "Antenna: none"
            params ["", "", "_radioId", "_actionData"];
            private _fitted = [_radioId, "getState", "antenna"] call acre_sys_data_fnc_dataEvent;
            private _name = [LLSTRING(NoAntenna), getText (configFile >> "CfgWeapons" >> _fitted >> "displayName")] select (!isNil "_fitted" && {_fitted != ""});
            _actionData set [1, format [LLSTRING(Antenna), _name]];
        }
    ] call ace_interact_menu_fnc_createAction;
    [_unit, 1, ["ACE_SelfActions", "ACRE_Interact", _x], _action] call ace_interact_menu_fnc_addActionToObject;

    // Radios that take a GPS antenna (m3trs_gpsAntenna) also get a GPS entry: "GPS: M3TR GPS Antenna" / "GPS: none"
    if (getText (([_x] call EFUNC(common,getRadioConfig)) >> "m3trs_gpsAntenna") != "") then {
        private _gps = [
            QGVAR(gps),
            LLSTRING(Gps),
            "",
            {},
            {(_this select 2) in ([_this select 1] call EFUNC(common,getCarriedRadios))},
            {[_this select 2] call FUNC(gpsActions)},
            _x,
            {[0, 0, 0]},
            2,
            [false, false, false, false, false],
            {
                params ["", "", "_radioId", "_actionData"];
                private _attached = [_radioId, "getState", "gpsAntenna"] call acre_sys_data_fnc_dataEvent;
                private _name = [LLSTRING(NoAntenna), getText (configFile >> "CfgWeapons" >> _attached >> "displayName")] select (!isNil "_attached" && {_attached != ""});
                _actionData set [1, format [LLSTRING(Gps), _name]];
            }
        ] call ace_interact_menu_fnc_createAction;
        [_unit, 1, ["ACE_SelfActions", "ACRE_Interact", _x], _gps] call ace_interact_menu_fnc_addActionToObject;
    };
    _added pushBack _x;
} forEach (([_unit] call EFUNC(common,getCarriedRadios)) - _added);
_unit setVariable [QGVAR(radios), _added];
