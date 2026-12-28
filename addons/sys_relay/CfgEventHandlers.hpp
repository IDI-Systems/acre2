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
    class GVAR(towerMedium) {
        class ADDON {
            serverInit = QUOTE(call FUNC(initTower));
        };
    };
    class GVAR(towerLarge) {
        class ADDON {
            serverInit = QUOTE(call FUNC(initTower));
        };
    };
};
