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
        model = QPATHTOF(data\trs_m3tr.p3d);
        picture = QPATHTOF(data\ui\trs_m3tr_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 120;
            scope = 0;
        };
        class Library {
            libTextDesc = CSTRING(DisplayName);
        };
    };

    TRS_RADIO_IDS(ACRE_TRS_M3TR)

    class GVAR(battery): CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Battery_DisplayName);
        descriptionShort = CSTRING(Battery_DescriptionShort);
        model = QPATHTOF(data\trs_m3tr_battery.p3d);
        picture = QPATHTOF(data\ui\trs_m3tr_battery_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 40;
        };
    };

    class GVAR(antenna): CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Antenna_DisplayName);
        descriptionShort = CSTRING(Antenna_DescriptionShort);
        model = QPATHTOF(data\trs_m3tr_antenna.p3d);
        picture = QPATHTOF(data\ui\trs_m3tr_antenna_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 5;
        };
    };
};
