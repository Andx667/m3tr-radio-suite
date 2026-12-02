class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class ACRE_BaseRadio;

    // ACRE2 radio. The matching CfgAcreComponents class has the same name.
    class RADIO_CLASS: ACRE_BaseRadio {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(DisplayName);
        useActionTitle = CSTRING(DisplayName);
        descriptionShort = CSTRING(DescriptionShort);
        model = QPATHTOF(data\m3trs_mr3000p.p3d);
        picture = QPATHTOF(data\ui\m3trs_mr3000p_ca.paa);
        // ACE3 arsenal stats, shown by ACRE2's ace_interact: band in Hz (as in
        // CfgAcreComponents.hpp), power in mW, range as text like ACRE2's own radios
        acre_arsenalStats_frequencyMin = 25e6;
        acre_arsenalStats_frequencyMax = 146e6;
        acre_arsenalStats_transmitPower = 5000;
        acre_arsenalStats_effectiveRange = "5-7km (3-5km)";
        acre_arsenalStats_externalSpeaker = 1;
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 8;
            scope = 0;
        };
        class Library {
            libTextDesc = CSTRING(DisplayName);
        };
    };

    M3TRS_RADIO_IDS(ACRE_M3TRS_MR3000P)

    class GVAR(antenna): CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Antenna_DisplayName);
        descriptionShort = CSTRING(Antenna_DescriptionShort);
        model = QPATHTOF(data\m3trs_mr3000p_antenna.p3d);
        picture = QPATHTOF(data\ui\m3trs_mr3000p_antenna_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 1;
        };
    };
};
