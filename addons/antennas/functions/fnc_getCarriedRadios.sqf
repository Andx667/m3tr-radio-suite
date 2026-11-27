#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns the TRS radios a unit carries, as ACRE2 radio IDs in lower case (ACRE2's spelling, also
 * the names of their entries in ACRE2's radio menu). Racked radios aren't carried, so they're not
 * included: they use the rack's antenna.
 *
 * Arguments:
 * 0: Unit <OBJECT> (default: ACE_player)
 *
 * Return Value:
 * Radio IDs <ARRAY>
 *
 * Example:
 * [player] call trs_antennas_fnc_getCarriedRadios
 *
 * Public: No
 */

params [["_unit", ACE_player, [objNull]]];

((items _unit) select {
    private _config = configFile >> "CfgWeapons" >> _x;
    getNumber (_config >> "acre_isUnique") == 1
    && {getNumber (configFile >> "CfgAcreComponents" >> getText (_config >> "acre_baseClass") >> "trs_isRadio") == 1}
}) apply {toLower _x}
