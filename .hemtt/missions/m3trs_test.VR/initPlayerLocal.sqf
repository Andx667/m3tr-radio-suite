params ["_player"];

call compileScript ["channelNames.sqf"];

// All radios to carry, mount and compare: the manpacks need a big backpack (120 each)
_player addBackpack "B_Carryall_oli";
_player addItemToBackpack "ACRE_M3TRS_MR3000U";
_player addItemToBackpack "ACRE_M3TRS_MR3000H";
_player addItem "ACRE_M3TRS_MR3000P";

// Spare antennas to swap (ACE3 self interaction > Radios > <radio> > Antenna)
_player addItemToBackpack "m3trs_mr3000p_antenna";
_player addItemToBackpack "m3trs_m3tr_antenna";

// Spare batteries to swap (ACE3 self interaction > Radios > <radio> > Battery): full and nearly empty
_player addMagazine "m3trs_mr3000p_battery";
_player addMagazine ["m3trs_mr3000p_battery", 5];
_player addMagazine ["m3trs_m3tr_battery", 5];

// ACRE2's ground spike antenna with mast, to connect the radios to (ACE3 self interaction >
// Equipment > place it, then ACE3 interaction on it > connect)
_player addItem "ACRE_VHF30108";
