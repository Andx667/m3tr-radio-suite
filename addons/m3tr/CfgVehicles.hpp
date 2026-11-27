class CfgVehicles {
    class ACRE_BaseRack;
    class Items_base_F;
    class GVAR(prop): Items_base_F {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(DisplayName);
        model = QPATHTOF(data\trs_m3tr.p3d);
        icon = "iconObject_1x2";
        editorSubcategory = "EdSubcat_Electronics";
        mapSize = 0.4;
    };

    // Vehicle rack (see CfgAcreComponents.hpp). Vehicles get racks through their AcreRacks
    // config or ACRE2's API; this mod adds none by default.
    class RACK_CLASS: ACRE_BaseRack {
        author = AUTHOR;
        displayName = CSTRING(Vehicle_DisplayName);
    };

    TRS_RADIO_IDS(ACRE_TRS_M3TR_VEHICLE)
};
