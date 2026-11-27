class CfgAcreComponents {
    class EGVAR(common,radioBase);
    class EGVAR(common,rackBase);

    class RADIO_CLASS: EGVAR(common,radioBase) {
        name = CSTRING(DisplayName);
        isPackRadio = 0;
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
        // ACRE2's 1 m VHF whip until the MR3000P antennas are ACRE2 components
        defaultComponents[] = {
            {0, "ACRE_100CM_VHF_TNC"}
        };

        trs_dialog = QGVAR(RadioDialog);
        trs_knobImages = QPATHTOF(data\ui\knobs\%1_%2_ca.paa);
        trs_transmitPower = 5000;
        // The MR3000P has no separate power switch: volume all the way down is off
        trs_volumeIsPower = 1;
    };

    // Vehicle adapter for the MR3000P: 10 W and the vehicle antenna. No model in the assets, so a
    // mounted MR3000P opens its normal window.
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
        trs_mountableRadios[] = {QUOTE(RADIO_CLASS)};
        trs_transmitPower = 10000;
    };
};
