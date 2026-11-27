#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns a channel's data with the rack's transmit power while the radio is mounted. The channel hashes are synced radio data and must not change, so a mounted radio gets local copies with the higher power, cached per channel.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Radio data <HASH>
 * 2: Channel index <NUMBER>
 * 3: Channel data <HASH>
 *
 * Return Value:
 * Channel data <HASH>
 *
 * Example:
 * ["acre_trs_m3tr_id_1", _radioData, 0, _channel] call trs_common_fnc_applyRackPower
 *
 * Public: No
 */

params ["_radioId", "_radioData", "_index", "_channel"];

private _power = _radioData getVariable ["rackPower", 0];
if (_power <= 0 || {isNil "_channel"}) exitWith {_channel};

private _cache = [_radioId, "rackChannels"] call acre_sys_data_fnc_getScratchData;
if (isNil "_cache") then {
    _cache = createHashMap;
    [_radioId, "rackChannels", _cache] call acre_sys_data_fnc_setScratchData;
};

private _key = format ["%1:%2", _index, _power];
private _cached = _cache getOrDefault [_key, []];
// The channel hashes are replaced when the radio is initialised again; don't reuse old copies
if (_cached isNotEqualTo [] && {(_cached select 0) isEqualTo _channel}) exitWith {_cached select 1};

private _copy = _channel call acre_main_fnc_fastHashCopy;
_copy setVariable ["power", _power];
_cache set [_key, [_channel, _copy]];
_copy
