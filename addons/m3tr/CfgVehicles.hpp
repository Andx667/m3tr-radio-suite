class CfgVehicles {
    class ACRE_BaseRack;
    class Items_base_F;
    class GVAR(prop): Items_base_F {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(MR3000U_DisplayName);
        model = QPATHTOF(data\m3trs_m3tr.p3d);
        // Rendered by hemtt photoshoot (see README); each class sets its own, as photoshoot
        // only looks at a class's own entries
        editorPreview = QPATHTOF(data\ui\editorPreviews\m3trs_m3tr_prop.jpg);
        icon = "iconObject_1x2";
        editorSubcategory = "EdSubcat_Electronics";
        mapSize = 0.4;
    };

    // Radio station: the M3TR in its vehicle mount, usable on foot. Its rack is set up by
    // common's initStation (InitPost, CfgEventHandlers.hpp): ACRE2 only does that by itself for
    // vehicles. Players can take the radio out and mount their own; the model shows the radio
    // while the rack holds one (m3trs_emptySource, common's fnc_rackShowRadio).
    class GVAR(station): Items_base_F {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Station_DisplayName);
        model = QPATHTOF(data\m3trs_m3tr_station.p3d);
        editorPreview = QPATHTOF(data\ui\editorPreviews\m3trs_m3tr_station.jpg);
        icon = "iconObject_1x1";
        editorSubcategory = "EdSubcat_Electronics";
        mapSize = 0.6;
        // The M3TR's display (model.cfg section), lit while its radio is on: common's
        // updateDisplay swaps in m3trs_displayLit (texture, material)
        hiddenSelections[] = {"display"};
        hiddenSelectionsTextures[] = {QPATHTOF(data\m3trs_m3tr_station_display_co.paa)};
        hiddenSelectionsMaterials[] = {QPATHTOF(data\m3trs_m3tr_station_display.rvmat)};
        m3trs_displayLit[] = {
            QPATHTOF(data\m3trs_m3tr_station_display_lit_co.paa),
            QPATHTOF(data\m3trs_m3tr_station_display_lit.rvmat)
        };

        class AnimationSources {
            // 1 while the rack is empty, hiding the radio (model.cfg). 0 here, so Eden and Zeus
            // show the radio before ACRE2 has set the rack up.
            class radio_empty {
                source = "user";
                animPeriod = 0.01;
                initPhase = 0;
            };
        };

        class AcreRacks {
            class Rack_1 {
                // Names the mount, not the radio, which players can swap
                displayName = CSTRING(Station_Rack);
                // common's fnc_rackShowRadio finds the entry by it
                shortName = "M3TR";
                componentName = QUOTE(RACK_CLASS);
                // Anyone on foot within ACRE2's external rack distance (10 m)
                allowedPositions[] = {"external"};
                mountedRadio = QUOTE(RADIO_CLASS);
                isRadioRemovable = 1;
                intercom[] = {};
                m3trs_emptySource = "radio_empty";
            };
        };
    };

    // The station with an empty mount: players mount their own radio
    class GVAR(station_empty): GVAR(station) {
        displayName = CSTRING(Station_Empty_DisplayName);
        editorPreview = QPATHTOF(data\ui\editorPreviews\m3trs_m3tr_station_empty.jpg);
        class AnimationSources: AnimationSources {
            class radio_empty: radio_empty {
                initPhase = 1;
            };
        };
        class AcreRacks: AcreRacks {
            class Rack_1: Rack_1 {
                mountedRadio = "";
            };
        };
    };

    // Vehicle rack (see CfgAcreComponents.hpp). Vehicles get racks through their AcreRacks
    // config or ACRE2's API; this mod adds none by default.
    class RACK_CLASS: ACRE_BaseRack {
        author = AUTHOR;
        displayName = CSTRING(Vehicle_DisplayName);
    };

    M3TRS_RADIO_IDS(ACRE_M3TRS_VEHICLE)
};
