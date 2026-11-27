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
 * ["acre_m3trs_mr3000p_id_1", "openGui", nil, _radioData] call m3trs_common_fnc_openGui
 *
 * Public: No
 */

params ["_radioId"];

if !([_radioId] call acre_sys_radio_fnc_canOpenRadio) exitWith {false};

// A mounted radio opens the window its rack names for it (e.g. the M3TR in its vehicle mount);
// otherwise, or if the rack names none (e.g. the MR3000P), the radio's own window.
private _guiConfig = [_radioId] call FUNC(getRadioConfig);
private _rackId = [_radioId] call acre_sys_rack_fnc_getRackFromRadio;
if (_rackId != "") then {
    private _entry = ([_rackId] call FUNC(getRadioConfig)) >> "m3trs_radios" >> configName _guiConfig;
    if (getText (_entry >> "m3trs_dialog") != "") then {_guiConfig = _entry};
};

GVAR(currentRadioId) = _radioId;
GVAR(currentGuiConfig) = _guiConfig;
GVAR(menuPage) = "home";
GVAR(menuInput) = "";
GVAR(menuMessage) = "";
GVAR(lcdControls) = [];
createDialog getText (_guiConfig >> "m3trs_dialog");
// Keep the LCD current (reception, transmission, battery) while the dialog is open
[{
    if (isNull findDisplay IDD_RADIO) exitWith {[_this select 1] call CBA_fnc_removePerFrameHandler};
    [] call FUNC(renderGui);
}, LCD_REFRESH_INTERVAL] call CBA_fnc_addPerFrameHandler;
// Keep CBA keybinds (e.g. PTT) working while the dialog is open
(findDisplay IDD_RADIO) call (uiNamespace getVariable "CBA_events_fnc_initDisplayCurator");
[_radioId, true] call acre_sys_radio_fnc_setRadioOpenState;
true
