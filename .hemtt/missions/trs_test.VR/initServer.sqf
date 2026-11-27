// Test mission for the vehicle racks: two vanilla BLUFOR vehicles 20 m north of the player.
// The racks are added here with ACRE2's API; the mod itself adds no racks to any vehicle.
// ACRE2's rack interaction (mounting, using a rack from a seat) needs ACE3.

// Prowler: ACRE2 gives it no racks of its own, so only ours are on it.
// - M3TR vehicle installation with an M3TR mounted, for driver and front passenger
// - empty MR3000P vehicle adapter, for driver and front passenger
private _prowler = createVehicle ["B_LSV_01_unarmed_F", [3990, 4020, 0], [], 0, "NONE"];
_prowler setDir 180;
// The third argument forces the rack initialisation: ACRE2 otherwise initialises a vehicle's
// racks only when someone gets in, and refuses to add racks before that. The initialisation
// isn't finished right away, so further racks wait for it instead of forcing it again.
[_prowler, ["ACRE_TRS_M3TR_VEHICLE", "M3TR", "M3TR", true, ["driver", ["cargo", 0]], [], "ACRE_TRS_M3TR", [], []], true] call acre_api_fnc_addRackToVehicle;
[{
    [_this] call acre_api_fnc_areVehicleRacksInitialized
}, {
    [_this, ["ACRE_TRS_MR3000P_VEHICLE", "MR3000P", "MR3K", true, ["driver", ["cargo", 0]], [], "", [], []], false] call acre_api_fnc_addRackToVehicle;
}, _prowler] call CBA_fnc_waitUntilAndExecute;

// Hunter: has ACRE2's default racks (AN/VRC-110 and AN/VRC-103). An empty M3TR installation is
// added next to them, to mount the player's M3TR and to check ACRE2's racks refuse our radios.
private _hunter = createVehicle ["B_MRAP_01_F", [4010, 4020, 0], [], 0, "NONE"];
_hunter setDir 180;
[_hunter, ["ACRE_TRS_M3TR_VEHICLE", "M3TR", "M3TR", true, ["driver", ["cargo", 0]], [], "", [], []], true] call acre_api_fnc_addRackToVehicle;
