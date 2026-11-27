class CfgVehicles {
    class ACRE_BaseRack;
    class Items_base_F;
    class GVAR(prop): Items_base_F {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(DisplayName);
        model = QPATHTOF(data\trs_mr3000p.p3d);
        icon = "iconObject_1x3";
        editorSubcategory = "EdSubcat_Electronics";
        mapSize = 0.2;
    };

    // Vehicle rack (see CfgAcreComponents.hpp). Vehicles get racks through their AcreRacks
    // config or ACRE2's API; this mod adds none by default.
    class RACK_CLASS: ACRE_BaseRack {
        author = AUTHOR;
        displayName = CSTRING(Vehicle_DisplayName);
    };

    TRS_RADIO_IDS(ACRE_TRS_MR3000P_VEHICLE)
};
