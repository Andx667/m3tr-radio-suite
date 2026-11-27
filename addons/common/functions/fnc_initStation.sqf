#include "..\script_component.hpp"
/*
 * Author: Andx
 * Sets up the ACRE2 racks of a radio station object (its AcreRacks config). ACRE2 only does that
 * by itself for vehicles, and its API hands the work to a player, so this waits until there is
 * one (a dedicated server starts without players). Run on the server, from the object's InitPost.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call m3trs_common_fnc_initStation
 *
 * Public: No
 */

params [["_station", objNull, [objNull]]];

if (!isServer || {isNull _station}) exitWith {};

[{
    params ["_station"];
    isNull _station || {([] call CBA_fnc_players) isNotEqualTo []}
}, {
    params ["_station"];
    if (isNull _station || {[_station] call acre_api_fnc_areVehicleRacksInitialized}) exitWith {};
    // The condition picks the player that sets the rack up; any will do (the default {} logs a warning)
    [_station, {true}] call acre_api_fnc_initVehicleRacks;
}, [_station]] call CBA_fnc_waitUntilAndExecute;
