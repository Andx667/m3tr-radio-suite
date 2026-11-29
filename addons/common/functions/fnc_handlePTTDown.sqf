#include "..\script_component.hpp"
/*
 * Author: Andx
 * Called when the player presses PTT on this radio. Refused with a low beep while its mode switch
 * is on RX (radio state rxOnly, see onKnob). ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data <ANY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * Whether the radio transmits <BOOL>
 *
 * Example:
 * ["acre_m3trs_mr3000p_id_1", "handlePTTDown", nil, _radioData] call m3trs_common_fnc_handlePTTDown
 *
 * Public: No
 */

params ["_radioId"];

if !([_radioId] call acre_sys_radio_fnc_canUnitTransmit) exitWith {false};

private _volume = [_radioId, "getVolume"] call acre_sys_data_fnc_dataEvent;
private _rxOnly = [_radioId, "getState", "rxOnly"] call acre_sys_data_fnc_dataEvent;
if (!isNil "_rxOnly" && {_rxOnly}) exitWith {
    [_radioId, "Acre_GenericBeepLow", [0, 0, 0], [0, 1, 0], _volume] call acre_sys_radio_fnc_playRadioSound;
    false
};
[_radioId, "Acre_GenericBeep", [0, 0, 0], [0, 1, 0], _volume] call acre_sys_radio_fnc_playRadioSound;
[_radioId, "PTTDown", true] call acre_sys_data_fnc_setScratchData;
[_radioId, "PTTDownTime", CBA_missionTime] call acre_sys_data_fnc_setScratchData;
true
