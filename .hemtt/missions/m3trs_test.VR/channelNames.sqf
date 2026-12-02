// Channel names for the radios' default preset, set before any radio is created (radios copy their
// channels from the preset): called first in initServer.sqf and initPlayerLocal.sqf, so on every
// machine. Each radio type uses another of the three field names missions use. Channel 3 stays
// unnamed, to check it still shows "Channel 3".
// Check: ACRE2's radio list and the hint when switching channels with ACRE2's channel keys.
{
    _x params ["_radio", "_field"];
    [_radio, "default", 1, _field, "PLT NET"] call acre_api_fnc_setPresetChannelField;
    [_radio, "default", 2, _field, "COY NET"] call acre_api_fnc_setPresetChannelField;
} forEach [
    ["ACRE_M3TRS_MR3000P", "label"],
    ["ACRE_M3TRS_MR3000U", "name"],
    ["ACRE_M3TRS_MR3000H", "description"]
];
