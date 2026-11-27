#include "..\script_component.hpp"
/*
 * Author: Andx
 * Registers the four ACRE2 presets of the MR3000P: 16 VHF FM channels each, on separate frequencies so modules can give each side its own preset.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call trs_mr3000p_fnc_registerPresets
 *
 * Public: No
 */

{
    private _presetIndex = _forEachIndex;
    private _channels = [];
    for "_i" from 0 to (CHANNEL_COUNT - 1) do {
        private _channel = call acre_main_fnc_fastHashCreate;
        private _frequency = PRESET_BASE_FREQUENCY + _presetIndex * PRESET_SPACING + _i * CHANNEL_SPACING;
        {
            _channel setVariable _x;
        } forEach [
            ["mode", "singleChannel"],
            ["frequencyTX", _frequency],
            ["frequencyRX", _frequency],
            ["power", TRANSMIT_POWER_MW],
            ["modulation", "FM"],
            ["encryption", 0],
            ["TEK", ""],
            ["trafficRate", 16],
            ["syncLength", 256],
            ["CTCSSTx", 0],
            ["CTCSSRx", 0],
            ["squelch", 0]
        ];
        _channels pushBack _channel;
    };
    private _presetData = call acre_main_fnc_fastHashCreate;
    _presetData setVariable ["channels", _channels];
    [QUOTE(RADIO_CLASS), _x, _presetData] call acre_sys_data_fnc_registerRadioPreset;
} forEach ["default", "default2", "default3", "default4"];
