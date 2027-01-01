#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

if (isServer) then {
    GVAR(stations) = [];
    GVAR(boxes) = [];
    GVAR(readyPlayers) = [];
    GVAR(nextJipId) = 0;

    [QEGVAR(sys_rack,radioMounted), LINKFUNC(handleMounted)] call CBA_fnc_addEventHandler;
    [QGVAR(requestMount), LINKFUNC(requestMount)] call CBA_fnc_addEventHandler;
    [QGVAR(connect), LINKFUNC(connect)] call CBA_fnc_addEventHandler;
    [QGVAR(disconnect), LINKFUNC(disconnect)] call CBA_fnc_addEventHandler;
    [QGVAR(applySettings), LINKFUNC(applySettings)] call CBA_fnc_addEventHandler;
};

if (hasInterface) then {
    [QGVAR(mountRadio), LINKFUNC(mountRadio)] call CBA_fnc_addEventHandler;
    [QGVAR(showRadios), LINKFUNC(showRadios)] call CBA_fnc_addEventHandler;
};

ADDON = true;
