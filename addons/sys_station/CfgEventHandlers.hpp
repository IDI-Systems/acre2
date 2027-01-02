class Extended_PreStart_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_SCRIPT(XEH_preStart));
    };
};

class Extended_PreInit_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_SCRIPT(XEH_preInit));
    };
};

class Extended_PostInit_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_SCRIPT(XEH_postInit));
    };
};

class Extended_InitPost_EventHandlers {
    class GVAR(utilityRack) {
        class ADDON {
            serverInit = QUOTE(call FUNC(initStation));
        };
    };
    class GVAR(deskStation): GVAR(utilityRack) {};
    class GVAR(portableStation): GVAR(utilityRack) {};
    class GVAR(connectorBox) {
        class ADDON {
            serverInit = QUOTE(call FUNC(initBox));
        };
    };
    class GVAR(towerSmall1) {
        class ADDON {
            serverInit = QUOTE(call FUNC(initTower));
        };
    };
    class GVAR(towerSmall2): GVAR(towerSmall1) {};
    class GVAR(towerBig1): GVAR(towerSmall1) {};
    class GVAR(towerBig2): GVAR(towerSmall1) {};
    class GVAR(towerCommunication): GVAR(towerSmall1) {};
};
