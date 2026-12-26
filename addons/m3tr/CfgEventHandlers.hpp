class Extended_InitPost_EventHandlers {
    class GVAR(station) {
        class ADDON {
            serverInit = QUOTE(call EFUNC(common,initStation));
            clientInit = QUOTE(call EFUNC(common,initDisplay));
        };
    };
};
