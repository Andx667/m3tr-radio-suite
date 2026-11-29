class CfgAcreComponents {
    class ACRE_BaseAntenna;
    class EGVAR(common,radioBase);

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
        // Battery life in hours while switched on (about 10 h in real life); transmitting
        // drains this many times faster
        m3trs_batteryLife = 10;
        m3trs_batteryTransmitFactor = 5;
        m3trs_knobImages = QPATHTOF(data\ui\knobs\%1_%2_ca.paa);
        m3trs_transmitPower = 5000;
        // VHF handheld, 25 to 146 MHz like the real radio
        m3trs_frequencyMin = 25;
        m3trs_frequencyMax = 146;
        // The MR3000P has no separate power switch: volume all the way down is off
        m3trs_volumeIsPower = 1;
        // GPS built in, like the real radio ("GPS position report")
        m3trs_gpsBuiltIn = 1;
    };

    // Short flexible antenna (about 0.42 m). Gain: ACRE2's SEM-52 short antenna (0.4 m, 30-90 MHz).
    // Same name as the inventory item. TNC like both radios' antenna connectors, so it fits either.
    class GVAR(antenna): ACRE_BaseAntenna {
        name = CSTRING(Antenna_DisplayName);
        shortName = "MR3000P";
        connector = CONNECTOR_TNC;
        height = 0.42;
        binaryGainFile = "\idi\acre\addons\sys_antenna\binary\sem52_short_gain.aba";
        compatibleRadios[] = {"ACRE_M3TRS_MR3000P", "ACRE_M3TRS_MR3000U", "ACRE_M3TRS_MR3000H"};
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
