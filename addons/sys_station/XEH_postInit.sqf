#include "script_component.hpp"

if (isServer) then {
    [LINKFUNC(checkStations), STATION_CHECK_INTERVAL] call CBA_fnc_addPerFrameHandler;
};
