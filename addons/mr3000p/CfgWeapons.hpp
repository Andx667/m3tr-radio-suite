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
        model = QPATHTOF(data\trs_mr3000p.p3d);
        picture = QPATHTOF(data\ui\trs_mr3000p_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 8;
            scope = 0;
        };
        class Library {
            libTextDesc = CSTRING(DisplayName);
        };
    };

    TRS_RADIO_IDS(ACRE_TRS_MR3000P)

    class GVAR(battery): CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Battery_DisplayName);
        descriptionShort = CSTRING(Battery_DescriptionShort);
        model = QPATHTOF(data\trs_mr3000p_battery.p3d);
        picture = QPATHTOF(data\ui\trs_mr3000p_battery_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 2;
        };
    };

    class GVAR(antenna): CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Antenna_DisplayName);
        descriptionShort = CSTRING(Antenna_DescriptionShort);
        model = QPATHTOF(data\trs_mr3000p_antenna.p3d);
        picture = QPATHTOF(data\ui\trs_mr3000p_antenna_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 1;
        };
    };
};
