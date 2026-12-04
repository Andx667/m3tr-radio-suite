#include "script_component.hpp"

ADDON = false;

[
    QGVAR(arsenalTab),
    "CHECKBOX",
    [LSTRING(EnableArsenalTab), LSTRING(ArsenalTab_Description)],
    [LSTRING(SettingsCategory), LSTRING(ArsenalCategory)],
    false,
    0,
    {},
    true
] call CBA_fnc_addSetting;

[
    "CBA_settingsInitialized",
    {
        if (!hasInterface || {!GVAR(arsenalTab)}) exitWith {};

        private _itemConfigs = [];
        {
            _itemConfigs append (configProperties [
                _x,
                "isClass _x && {getNumber (_x >> 'scope') == 2}",
                true
            ]);
        } forEach [configFile >> "CfgWeapons", configFile >> "CfgMagazines"];

        private _items = _itemConfigs select {
            private _className = toLowerANSI (configName _x);
            (_className find "m3trs_") == 0 || {(_className find "acre_m3trs_") == 0}
        };
        _items = _items apply {configName _x};

        private _button = [_items, LSTRING(ArsenalTab)] call ace_arsenal_fnc_addRightPanelButton;
        if (_button < 0) then {
            WARNING("ACE Arsenal did not provide an available slot for the M3TRS category");
        };
    }
] call CBA_fnc_addEventHandler;

ADDON = true;
