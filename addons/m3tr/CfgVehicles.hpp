class CfgVehicles {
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
};
