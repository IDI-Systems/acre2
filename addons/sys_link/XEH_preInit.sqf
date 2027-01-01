#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

GVAR(links) = createHashMap; // Link ID -> link, the same on all machines
GVAR(nextId) = 0;
GVAR(speakers) = []; // Remote units that are currently speaking, at any distance

// Registered here and not in postInit, so links can be created in the init field of an object
[QGVAR(state), LINKFUNC(handleState)] call CBA_fnc_addEventHandler;
[QGVAR(removed), LINKFUNC(handleRemoved)] call CBA_fnc_addEventHandler;

// Only the server changes links, so all machines see the changes in the same order
if (isServer) then {
    [QGVAR(create), LINKFUNC(serverCreate)] call CBA_fnc_addEventHandler;
    [QGVAR(update), LINKFUNC(serverUpdate)] call CBA_fnc_addEventHandler;
    [QGVAR(remove), LINKFUNC(serverRemove)] call CBA_fnc_addEventHandler;
};

ADDON = true;
