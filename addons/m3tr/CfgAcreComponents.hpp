class CfgAcreComponents {
    class ACRE_BaseAntenna;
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
            // Connects to a M3TRS vehicle rack (RADIO_CONNECTOR_RACK)
            {"Vehicle", CONNECTOR_M3TRS_RACK}
        };
        // Its own antenna, which can be swapped (m3trs_antenna)
        defaultComponents[] = {
            {0, QGVAR(antenna)}
        };

        m3trs_dialog = QGVAR(RadioDialog);
        m3trs_antenna = QGVAR(antenna);
        m3trs_battery = QGVAR(battery);
        // Battery life in hours while switched on (about 12 h in real life); transmitting
        // drains this many times faster
        m3trs_batteryLife = 12;
        m3trs_batteryTransmitFactor = 8;
        // 20 W, like ACRE2's AN/PRC-117F
        m3trs_knobImages = QPATHTOF(data\ui\knobs\%1_%2_ca.paa);
        m3trs_transmitPower = 20000;
        // VHF/UHF (MR300xU)
        m3trs_frequencyMin = 30;
        m3trs_frequencyMax = 512;
        // The M3TR has its own power switch
        m3trs_volumeIsPower = 0;
    };

    // Vehicle rack for both radios, with the vehicle antenna. The M3TR goes in the rack's VT3050C
    // mount with amplifier (50 W) and opens a window showing it in the mount;
    // the MR3000P goes in a vehicle adapter (10 W, no model) and opens its normal window.
    class RACK_CLASS: EGVAR(common,rackBase) {
        name = CSTRING(Vehicle_DisplayName);
        connectors[] = {
            {"Antenna", CONNECTOR_BNC},
            {"Radio", CONNECTOR_M3TRS_RACK}
        };
        // ACRE2's vehicle whip, as on its VRC-110
        defaultComponents[] = {
            {0, "ACRE_270CM_VEH_BNC"}
        };
        class m3trs_radios {
            class RADIO_CLASS {
                transmitPower = 50000;
                m3trs_dialog = QGVAR(VehicleDialog);
                m3trs_knobImages = QPATHTOF(data\ui\knobs_vehicle\%1_%2_ca.paa);
            };
            class ACRE_M3TRS_MR3000P {
                transmitPower = 10000;
            };
        };
    };

    // Antenna (about 0.75 m). Gain: ACRE2's SEM-52 long antenna (0.9 m, 30-90 MHz).
    // Same name as the inventory item. TNC like both radios' antenna connectors, so it fits either.
    class GVAR(antenna): ACRE_BaseAntenna {
        name = CSTRING(Antenna_DisplayName);
        shortName = "M3TR";
        connector = CONNECTOR_TNC;
        height = 0.75;
        binaryGainFile = "\idi\acre\addons\sys_antenna\binary\sem52_long_gain.aba";
        compatibleRadios[] = {"ACRE_M3TRS_MR3000P", "ACRE_M3TRS_M3TR"};
        m3trs_isAntenna = 1;
    };

    // ACRE2's ground spike antenna (VHF30108, with or without mast) takes the radio, like ACRE2's
    // handhelds and manpacks: it's TNC like the radio's antenna connector. See common's README.
    class ACRE_243CM_VHF_TNC: ACRE_BaseAntenna {
        compatibleRadios[] += {QUOTE(RADIO_CLASS)};
    };
    class ACRE_643CM_VHF_TNC: ACRE_BaseAntenna {
        compatibleRadios[] += {QUOTE(RADIO_CLASS)};
    };
};
