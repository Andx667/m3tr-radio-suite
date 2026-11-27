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

// A radio mounted in a rack with its own window opens that one (e.g. the M3TR in its vehicle
// installation); otherwise the radio's own window.
private _guiConfig = [_radioId] call FUNC(getRadioConfig);
private _rackId = [_radioId] call acre_sys_rack_fnc_getRackFromRadio;
if (_rackId != "") then {
    private _rackConfig = [_rackId] call FUNC(getRadioConfig);
    if (getText (_rackConfig >> "trs_dialog") != "") then {_guiConfig = _rackConfig};
};

GVAR(currentRadioId) = _radioId;
GVAR(currentGuiConfig) = _guiConfig;
createDialog getText (_guiConfig >> "trs_dialog");
// Keep CBA keybinds (e.g. PTT) working while the dialog is open
(findDisplay IDD_RADIO) call (uiNamespace getVariable "CBA_events_fnc_initDisplayCurator");
[_radioId, true] call acre_sys_radio_fnc_setRadioOpenState;
true
