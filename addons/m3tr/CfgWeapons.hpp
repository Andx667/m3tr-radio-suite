class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class ACRE_BaseRadio;

    // ACRE2 radio. The matching CfgAcreComponents class has the same name.
    class RADIO_CLASS: ACRE_BaseRadio {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(MR3000U_DisplayName);
        useActionTitle = CSTRING(MR3000U_DisplayName);
        descriptionShort = CSTRING(MR3000U_DescriptionShort);
        model = QPATHTOF(data\m3trs_m3tr.p3d);
        picture = QPATHTOF(data\ui\m3trs_m3tr_ca.paa);
        // ACE3 arsenal stats, shown by ACRE2's ace_interact: band in Hz (as in
        // CfgAcreComponents.hpp), power in mW, range as text like ACRE2's own radios
        acre_arsenalStats_frequencyMin = 25e6;
        acre_arsenalStats_frequencyMax = 512e6;
        acre_arsenalStats_transmitPower = 10000;
        acre_arsenalStats_effectiveRange = "10-15km (5-10km)";
        acre_arsenalStats_externalSpeaker = 1;
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 120;
            scope = 0;
        };
        class Library {
            libTextDesc = CSTRING(MR3000U_DisplayName);
        };
    };

    M3TRS_RADIO_IDS(ACRE_M3TRS_MR3000U)

    // HF/VHF version: the same radio with its own band (CfgAcreComponents.hpp)
    class RADIO_CLASS_H: RADIO_CLASS {
        displayName = CSTRING(MR3000H_DisplayName);
        useActionTitle = CSTRING(MR3000H_DisplayName);
        descriptionShort = CSTRING(MR3000H_DescriptionShort);
        acre_arsenalStats_frequencyMin = 1.5e6;
        acre_arsenalStats_frequencyMax = 108e6;
        class Library {
            libTextDesc = CSTRING(MR3000H_DisplayName);
        };
    };

    M3TRS_RADIO_IDS(ACRE_M3TRS_MR3000H)

    // Deprecated classname (script_component.hpp), hidden. Not an ACRE2 radio itself
    // (acre_hasUnique = 0): common swaps it for an MR3000U in players' inventories
    // (m3trs_replacedBy), and ACRE2 mounts an MR3000U in racks that name it (acre_baseClass).
    // Its ID classes, e.g. from loadouts saved while it was in use, are MR3000Us too.
    class RADIO_CLASS_OLD: RADIO_CLASS {
        scope = 1;
        scopeCurator = 0;
        acre_hasUnique = 0;
        acre_baseClass = QUOTE(RADIO_CLASS);
        m3trs_replacedBy = QUOTE(RADIO_CLASS);
    };

    M3TRS_RADIO_IDS_AS(ACRE_M3TRS_M3TR,ACRE_M3TRS_MR3000U)

    // GPS antenna for the manpacks' GPS socket (common's attachGpsAntenna, m3trs_gpsAntenna)
    class GVAR(gpsAntenna): CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(GpsAntenna_DisplayName);
        descriptionShort = CSTRING(GpsAntenna_DescriptionShort);
        model = QPATHTOF(data\m3trs_m3tr_gps.p3d);
        picture = QPATHTOF(data\ui\m3trs_m3tr_gps_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 4;
        };
    };

    class GVAR(antenna): CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Antenna_DisplayName);
        descriptionShort = CSTRING(Antenna_DescriptionShort);
        model = QPATHTOF(data\m3trs_m3tr_antenna.p3d);
        picture = QPATHTOF(data\ui\m3trs_m3tr_antenna_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 5;
        };
    };
};
