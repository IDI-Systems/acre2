#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Looks for deleted, destroyed and moved relays, every second on the server. Not with event handlers, as those only fire where the
 * object is local.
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
        deleteVehicle (_x get "terminal");
        ["acre_relayRemoved", [objNull]] call CBA_fnc_globalEvent;
    } forEach _deleted;
};

{
    private _object = _x get "object";
    private _terminal = _x get "terminal";

    if (alive _object) then {
        if (!isNull _terminal) then {
            // Attached, but a tower that was lifted or turned leaves its terminal in the air or inside a leg
            (_terminal getVariable [QGVAR(placedFor), [[0, 0, 0], 0]]) params ["_position", "_direction"];
            if (_position distance (getPosASL _object) > 0.1 || {abs (_direction - getDir _object) > 1}) then {
                [_object, _terminal] call FUNC(placeTerminal);
            };
        };
    } else {
        if !(_x getOrDefault ["destroyed", false]) then {
            _x set ["destroyed", true];
            deleteVehicle _terminal;
            ["acre_relayDestroyed", [_object]] call CBA_fnc_globalEvent;
        };
    };
} forEach GVAR(relays);
