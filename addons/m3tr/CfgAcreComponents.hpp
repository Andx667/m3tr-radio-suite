class CfgAcreComponents {
    class EGVAR(common,radioBase);
    class EGVAR(common,rackBase);

    class RADIO_CLASS: EGVAR(common,radioBase) {
        name = CSTRING(DisplayName);
        // Manpack: other players can use it through ACRE2's external radio use
        isPackRadio = 1;
        isDeployable = 0;

        // Receiver: SINAD rating and sensitivity range in dBm
        sinadRating = -117;
        sensitivityMin = -117;
        sensitivityMax = -50;

        connectors[] = {
            {"Antenna", CONNECTOR_TNC},
            {"Audio/Data", CONNECTOR_U_283},
            // Connects to a TRS vehicle rack (RADIO_CONNECTOR_RACK)
            {"Vehicle", CONNECTOR_TRS_RACK}
        };
        // ACRE2's 1.23 m VHF whip (the AN/PRC-117F's) until the M3TR whip is an ACRE2 component
        defaultComponents[] = {
            {0, "ACRE_123CM_VHF_TNC"}
        };

        trs_dialog = QGVAR(RadioDialog);
        // 20 W, like ACRE2's AN/PRC-117F
        trs_knobImages = QPATHTOF(data\ui\knobs\%1_%2_ca.paa);
        trs_transmitPower = 20000;
        // The M3TR has its own power switch
        trs_volumeIsPower = 0;
    };

    // Vehicle rack for both radios, with the vehicle antenna. The M3TR goes in its vehicle
    // installation (VT3050C mount with amplifier, 50 W) and opens a window showing it in the mount;
    // the MR3000P goes in a vehicle adapter (10 W, no model) and opens its normal window.
    class RACK_CLASS: EGVAR(common,rackBase) {
        name = CSTRING(Vehicle_DisplayName);
        connectors[] = {
            {"Antenna", CONNECTOR_BNC},
            {"Radio", CONNECTOR_TRS_RACK}
        };
        // ACRE2's vehicle whip, as on its VRC-110
        defaultComponents[] = {
            {0, "ACRE_270CM_VEH_BNC"}
        };
        class trs_radios {
            class RADIO_CLASS {
                transmitPower = 50000;
                trs_dialog = QGVAR(VehicleDialog);
                trs_knobImages = QPATHTOF(data\ui\knobs_vehicle\%1_%2_ca.paa);
            };
            class ACRE_TRS_MR3000P {
                transmitPower = 10000;
            };
        };
    };
};
