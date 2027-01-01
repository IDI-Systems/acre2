#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Looks for deleted and destroyed relays, every second on the server. Not with event handlers, as those only fire where the
 * object is local. Also has the channels set once the racks of a relay are there.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call acre_sys_relay_fnc_checkRelays
 *
 * Public: No
 */

private _deleted = GVAR(relays) select {isNull (_x get "object")};
if (_deleted isNotEqualTo []) then {
    GVAR(relays) = GVAR(relays) select {!isNull (_x get "object")};
    call FUNC(publishRelays);
    {
        ["acre_relayRemoved", [objNull]] call CBA_fnc_globalEvent;
    } forEach _deleted;
};

{
    private _object = _x get "object";

    if (alive _object) then {
        private _rackObject = _x get "rackObject";
        if (_x get "channelsPending" && {(_x get "channels") isNotEqualTo []} && {!isNull _rackObject} && {[_rackObject] call EFUNC(api,areVehicleRacksInitialized)}) then {
            // Best on the machine that has set up the racks, it knows the radios first
            private _players = [_rackObject getVariable [QEGVAR(sys_rack,initPlayer), objNull]];
            _players append ([] call CBA_fnc_players);
            private _index = _players findIf {!isNull _x && {[_x] call FUNC(isPlayerReady)}};
            if (_index != -1) then {
                _x set ["channelsPending", false];
                [QGVAR(setStartChannels), [_rackObject, _x get "channels"], _players select _index] call CBA_fnc_targetEvent;
            };
        };
    } else {
        if !(_x getOrDefault ["destroyed", false]) then {
            _x set ["destroyed", true];
            ["acre_relayDestroyed", [_object]] call CBA_fnc_globalEvent;
        };
    };
} forEach GVAR(relays);
