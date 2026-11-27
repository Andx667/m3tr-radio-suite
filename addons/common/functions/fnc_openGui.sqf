#include "..\script_component.hpp"
/*
 * Author: Andx
 * Opens the radio dialog. ACRE2 radio interface.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Event name <STRING>
 * 2: Event data <ANY>
 * 3: Radio data <HASH>
 *
 * Return Value:
 * Whether the dialog opened <BOOL>
 *
 * Example:
 * ["acre_trs_mr3000p_id_1", "openGui", nil, _radioData] call trs_common_fnc_openGui
 *
 * Public: No
 */

params ["_radioId"];

if !([_radioId] call acre_sys_radio_fnc_canOpenRadio) exitWith {false};

GVAR(currentRadioId) = _radioId;
createDialog getText (([_radioId] call FUNC(getRadioConfig)) >> "trs_dialog");
// Keep CBA keybinds (e.g. PTT) working while the dialog is open
(findDisplay IDD_RADIO) call (uiNamespace getVariable "CBA_events_fnc_initDisplayCurator");
[_radioId, true] call acre_sys_radio_fnc_setRadioOpenState;
true
