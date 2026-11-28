// Radio accessories from the source pack, as decoration only: they have no function (not ACRE2
// accessories). Physics items like the radio props.
class CfgVehicles {
    class Items_base_F;
    class GVAR(handset): Items_base_F {
        author = AUTHOR;
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Handset);
        model = QPATHTOF(data\m3trs_handset.p3d);
        // Rendered by hemtt photoshoot (see README); each class sets its own, as photoshoot
        // only looks at a class's own entries
        editorPreview = QPATHTOF(data\ui\editorPreviews\m3trs_accessories_handset.jpg);
        icon = "iconObject_1x1";
        editorSubcategory = "EdSubcat_Electronics";
        mapSize = 0.4;
    };
    class GVAR(speakerMic): GVAR(handset) {
        displayName = CSTRING(SpeakerMic);
        model = QPATHTOF(data\m3trs_speaker_mic.p3d);
        editorPreview = QPATHTOF(data\ui\editorPreviews\m3trs_accessories_speakerMic.jpg);
        mapSize = 0.45;
    };
    class GVAR(headset): GVAR(handset) {
        displayName = CSTRING(Headset);
        model = QPATHTOF(data\m3trs_headset.p3d);
        editorPreview = QPATHTOF(data\ui\editorPreviews\m3trs_accessories_headset.jpg);
        icon = "iconObject_2x1";
        mapSize = 0.55;
    };
    class GVAR(headsetStand): GVAR(handset) {
        displayName = CSTRING(HeadsetStand);
        model = QPATHTOF(data\m3trs_headset_stand.p3d);
        editorPreview = QPATHTOF(data\ui\editorPreviews\m3trs_accessories_headsetStand.jpg);
        icon = "iconObject_1x2";
        mapSize = 0.2;
    };
};
