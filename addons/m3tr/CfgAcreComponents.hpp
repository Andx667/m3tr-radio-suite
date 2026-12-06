class CfgAcreComponents {
    class ACRE_BaseAntenna;
    class EGVAR(common,radioBase);
    class EGVAR(common,rackBase);

    // VHF/UHF version (R&S MR300xU)
    class RADIO_CLASS: EGVAR(common,radioBase) {
        name = CSTRING(MR3000U_DisplayName);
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
        m3trs_knobImages = QPATHTOF(data\ui\knobs\%1_%2_ca.paa);
        // 10 W, the real radio's maximum
        m3trs_transmitPower = 10000;
        // VHF/UHF, 25 to 512 MHz like the real radio
        m3trs_frequencyMin = 25;
        m3trs_frequencyMax = 512;
        // The manpack has its own power switch
        m3trs_volumeIsPower = 0;
        // Built-in GPS receiver that needs the GPS antenna on its GPS socket, like the real radio
        m3trs_gpsAntenna = QGVAR(gpsAntenna);
    };

    // HF/VHF version (R&S MR300xH): the same radio with its own band, 1.5 to 108 MHz like the
    // real radio. ACRE2 has no HF propagation, so below 30 MHz it works like VHF.
    class RADIO_CLASS_H: RADIO_CLASS {
        name = CSTRING(MR3000H_DisplayName);
        m3trs_frequencyMin = 1.5;
        m3trs_frequencyMax = 108;
    };

    // Vehicle rack for all radios, with the vehicle antenna. The manpacks go in the rack's VT3050C
    // mount with amplifier (50 W) and open a window showing them in the mount;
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
            class RADIO_CLASS_H: RADIO_CLASS {};
            class ACRE_M3TRS_MR3000P {
                transmitPower = 10000;
            };
        };
    };

    // Antenna (the model's is about 0.75 m). Height and gain are those of ACRE2's AN/PRC-117F
    // whip (1.23 m, 30-514 MHz): ACRE2 computes the signal at `height` above the carrier's feet, so
    // the model's length cost the manpacks much of their range, and the SEM-52 gain used before
    // only covered 30-90 MHz of the MR3000U's band.
    // Same name as the inventory item. TNC like both radios' antenna connectors, so it fits either.
    class GVAR(antenna): ACRE_BaseAntenna {
        name = CSTRING(Antenna_DisplayName);
        shortName = "M3TR";
        connector = CONNECTOR_TNC;
        height = 1.23;
        binaryGainFile = "\idi\acre\addons\sys_antenna\binary\Harris_123cm_Whip_gain.aba";
        compatibleRadios[] = {"ACRE_M3TRS_MR3000P", "ACRE_M3TRS_MR3000U", "ACRE_M3TRS_MR3000H"};
        m3trs_isAntenna = 1;
    };

    // ACRE2's ground spike antenna (VHF30108, with or without mast) takes the radio, like ACRE2's
    // handhelds and manpacks: it's TNC like the radio's antenna connector. See common's README.
    class ACRE_243CM_VHF_TNC: ACRE_BaseAntenna {
        compatibleRadios[] += {QUOTE(RADIO_CLASS), QUOTE(RADIO_CLASS_H)};
    };
    class ACRE_643CM_VHF_TNC: ACRE_BaseAntenna {
        compatibleRadios[] += {QUOTE(RADIO_CLASS), QUOTE(RADIO_CLASS_H)};
    };
};
