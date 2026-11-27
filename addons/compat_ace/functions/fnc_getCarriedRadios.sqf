#include "..\script_component.hpp"
/*
 * Author: Andx
 * Returns the TRS radios the player carries (not racked radios: those use the rack's antenna).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Radio IDs <ARRAY>
 *
 * Example:
 * call trs_compat_ace_fnc_getCarriedRadios
 *
 * Public: No
 */

private _items = (items ACE_player) apply {toLower _x};
([] call acre_api_fnc_getCurrentRadioList) select {
    (toLower _x) in _items
    && {getNumber (configFile >> "CfgAcreComponents" >> getText (configFile >> "CfgWeapons" >> _x >> "acre_baseClass") >> "trs_isRadio") == 1}
}
