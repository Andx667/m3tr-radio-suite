class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    // Plain item for now; the ACRE2 radio will build on this class.
    class ADDON: CBA_MiscItem {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(DisplayName);
        descriptionShort = CSTRING(DescriptionShort);
        model = QPATHTOF(data\trs_mr3000p.p3d);
        picture = QPATHTOF(data\ui\trs_mr3000p_ca.paa);
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 8;
        };
    };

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
