class Extended_InitPost_EventHandlers {
    class GVAR(station) {
        class ADDON {
            serverInit = QUOTE(_this call EFUNC(common,initStation));
            clientInit = QUOTE(_this call EFUNC(common,initDisplay));
        };
    };
};
