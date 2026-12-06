class CfgAcreComponents {
    class ACRE_BaseAntenna;

    // The mod's SatCom is an ACRE2 ground spike antenna, so it takes the radios like ACRE2's own
    // (TNC, like their antenna connectors). See common's README, ground spike antenna.
    class ACRE_GEN_km_VHF_TNC: ACRE_BaseAntenna {
        compatibleRadios[] += {"ACRE_M3TRS_MR3000P", "ACRE_M3TRS_MR3000U", "ACRE_M3TRS_MR3000H"};
    };
};
