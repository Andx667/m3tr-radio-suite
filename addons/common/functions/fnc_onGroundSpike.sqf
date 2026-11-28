#include "..\script_component.hpp"
/*
 * Author: Andx
 * Takes the fitted antenna off an M3TRS radio that was connected to ACRE2's ground spike antenna
 * (VHF30108): the cable goes on the antenna connector. The antenna goes to the player who connected
 * it, on their machine. ACRE2 fits the radio's default component when the cable comes off; the
 * radio's antenna state stays "", so it counts as having no antenna (see removeAntenna). Runs after
 * ACRE2's handler of its event acre_sys_gsa_connectGsa, on the server.
 *
 * Arguments:
 * 0: Ground spike antenna <OBJECT>
 * 1: Radio ID <STRING>
 * 2: Player who connected it <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_gsa, "acre_m3trs_m3tr_id_1", player] call m3trs_common_fnc_onGroundSpike
 *
 * Public: No
 */

params ["_gsa", ["_radioId", ""], ["_player", objNull]];

// Only M3TRS radios, and only when ACRE2 connected it (it refuses a second connection)
if (getNumber (([_radioId] call FUNC(getRadioConfig)) >> "m3trs_isRadio") != 1) exitWith {};
private _state = [_radioId, "getState", "externalAntennaConnected"] call acre_sys_data_fnc_dataEvent;
if (isNil "_state" || {!((_state select 0) && {(_state select 1) isEqualTo _gsa})}) exitWith {};

private _antenna = [_radioId, "getState", "antenna"] call acre_sys_data_fnc_dataEvent;
if (isNil "_antenna" || {_antenna == ""} || {isNull _player}) exitWith {};
[QGVAR(antennaRemovedForGroundSpike), [_radioId, _player], _player] call CBA_fnc_targetEvent;
