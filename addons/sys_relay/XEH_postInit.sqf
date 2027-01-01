#include "script_component.hpp"

if (isServer) then {
    [LINKFUNC(checkRelays), RELAY_CHECK_INTERVAL] call CBA_fnc_addPerFrameHandler;
};

if (!hasInterface) exitWith {};

EGVAR(sys_signal,relayFunc) = LINKFUNC(getSignal);

[QGVAR(setStartChannels), LINKFUNC(setStartChannels)] call CBA_fnc_addEventHandler;
[QGVAR(setRadioChannel), LINKFUNC(setRadioChannel)] call CBA_fnc_addEventHandler;

// Tells the server that this machine can set up racks
[{ACRE_DATA_SYNCED}, {
    ["unit", {
        params ["_unit"];
        _unit setVariable [QGVAR(readyOwner), [0, clientOwner] select isMultiplayer, true];
    }, true] call CBA_fnc_addPlayerEventHandler;
}] call CBA_fnc_waitUntilAndExecute;

[LINKFUNC(checkLinks), LINK_CHECK_INTERVAL] call CBA_fnc_addPerFrameHandler;

// Drop what nobody has asked for in a while
[{
    private _oldest = diag_tickTime - CACHE_MAX_AGE;
    {
        _x params ["_cache", "_timeIndex"];
        {
            _cache deleteAt _x;
        } forEach (keys _cache select {((_cache get _x) select _timeIndex) < _oldest});
    } forEach [[GVAR(antennas), 0], [GVAR(nodes), 0], [GVAR(ways), 0], [GVAR(sections), 1]];

    // Links of removed relays and unused frequencies
    private _ids = GVAR(relays) apply {_x get "id"};
    {
        GVAR(linkPlaces) deleteAt _x;
    } forEach (keys GVAR(linkPlaces) select {!(_x in _ids)});
    {
        GVAR(links) deleteAt _x;
    } forEach (keys GVAR(links) select {
        _x params ["_from", "_to", "_frequency"];
        !(_from in _ids) || {!(_to in _ids)} || {!(_frequency in GVAR(linkFrequencies))}
    });
    {
        GVAR(linkQualities) deleteAt _x;
    } forEach (keys GVAR(linkQualities) select {!(_x in GVAR(linkFrequencies))});
}, CACHE_CLEANUP_INTERVAL] call CBA_fnc_addPerFrameHandler;
