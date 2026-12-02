// Test mission for the vehicle racks and props: two vanilla BLUFOR vehicles 20 m north of the
// player, the radio station between them with the accessory props.
// The racks are added here with ACRE2's API; the mod itself adds no racks to any vehicle.
// ACRE2's rack interaction (mounting, using a rack from a seat) needs ACE3.

call compileScript ["channelNames.sqf"];

// Prowler: ACRE2 gives it no racks of its own, so only ours are on it. Two vehicle racks for driver
// and front passenger: one with an MR3000U mounted, one empty for the player's other radios.
private _prowler = createVehicle ["B_LSV_01_unarmed_F", [3990, 4020, 0], [], 0, "NONE"];
_prowler setDir 180;
// The third argument forces the rack initialisation: ACRE2 otherwise initialises a vehicle's
// racks only when someone gets in, and refuses to add racks before that. The initialisation
// isn't finished right away, so further racks wait for it instead of forcing it again.
[_prowler, ["ACRE_M3TRS_VEHICLE", "Rack 1", "R1", true, ["driver", ["cargo", 0]], [], "ACRE_M3TRS_MR3000U", [], []], true, {true}] call acre_api_fnc_addRackToVehicle;
[{
    [_this] call acre_api_fnc_areVehicleRacksInitialized
}, {
    [_this, ["ACRE_M3TRS_VEHICLE", "Rack 2", "R2", true, ["driver", ["cargo", 0]], [], "", [], []], false, {true}] call acre_api_fnc_addRackToVehicle;
}, _prowler] call CBA_fnc_waitUntilAndExecute;

// Hunter: has ACRE2's default racks (AN/VRC-110 and AN/VRC-103). An empty vehicle rack is added
// next to them, to check ACRE2's racks refuse our radios and ours refuses ACRE2's.
private _hunter = createVehicle ["B_MRAP_01_F", [4010, 4020, 0], [], 0, "NONE"];
_hunter setDir 180;
[_hunter, ["ACRE_M3TRS_VEHICLE", "M3TRS", "M3TRS", true, ["driver", ["cargo", 0]], [], "", [], []], true, {true}] call acre_api_fnc_addRackToVehicle;

// Radio station between the two vehicles: its rack sets itself up (m3trs_common_fnc_initStation),
// usable on foot with ACE3 interaction on the station > Racks
private _station = createVehicle ["m3trs_m3tr_station", [4000, 4012, 0], [], 0, "CAN_COLLIDE"];
_station setDir 180;

// Accessory props (decoration only) at the station. The handset and the speaker microphone are
// modelled as the source scene hung them, cord running sideways to a connector, and their origin
// is the bottom centre of their whole outline. So these offsets are measured, not general: the
// station is 0.61 m wide (x +-0.304) and 0.35 m tall; the handset (0.21 m wide) sits flush on its
// left side seen from the front, cord down to the back; the speaker mic is turned round so its
// body sits flush on the right side, hanging a little lower (it's 0.4 m tall), cord on the ground.
private _handset = createVehicle ["m3trs_accessories_handset", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_handset attachTo [_station, [0.411, 0, 0.014]];
private _mic = createVehicle ["m3trs_accessories_speakerMic", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_mic attachTo [_station, [-0.439, 0, -0.06]];
_mic setDir 180;
createVehicle ["m3trs_accessories_headsetStand", [3998.6, 4012, 0], [], 0, "CAN_COLLIDE"];
private _headset = createVehicle ["m3trs_accessories_headset", [3998, 4012, 0], [], 0, "CAN_COLLIDE"];
_headset setDir 180;
