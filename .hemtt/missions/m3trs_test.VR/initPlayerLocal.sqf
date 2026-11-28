params ["_player"];

// Both radios to carry, mount and compare: the M3TR needs a backpack
_player addBackpack "B_AssaultPack_rgr";
_player addItemToBackpack "ACRE_M3TRS_M3TR";
_player addItem "ACRE_M3TRS_MR3000P";

// Spare antennas to swap (ACE3 self interaction > Radios > <radio> > Antenna)
_player addItemToBackpack "m3trs_mr3000p_antenna";
_player addItemToBackpack "m3trs_m3tr_antenna";

// Spare batteries to swap (ACE3 self interaction > Radios > <radio> > Battery): full and nearly empty
_player addMagazine "m3trs_mr3000p_battery";
_player addMagazine ["m3trs_mr3000p_battery", 5];
_player addMagazine ["m3trs_m3tr_battery", 5];
