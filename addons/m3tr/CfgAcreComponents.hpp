class CfgAcreComponents {
    class EGVAR(common,radioBase);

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
            {"Audio/Data", CONNECTOR_U_283}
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
};
