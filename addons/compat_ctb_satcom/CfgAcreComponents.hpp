class CfgAcreComponents {
    class ACRE_643CM_VHF_TNC;

    // The mod's SATCOM antenna is an ACRE2 ground spike antenna, so it takes the radios like
    // ACRE2's own (TNC, like their antenna connectors). It sets its own compatibleRadios[], so it
    // doesn't get them from ACRE2's mast antenna. See common's README, ground spike antenna.
    class CTB_SATCOM_UHF_TNC: ACRE_643CM_VHF_TNC {
        compatibleRadios[] += {"ACRE_M3TRS_MR3000P", "ACRE_M3TRS_MR3000U", "ACRE_M3TRS_MR3000H"};
    };
};
