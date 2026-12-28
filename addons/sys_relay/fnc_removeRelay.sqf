#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Removes the relay from an object. The terminal of a relay tower is deleted with its radios.
 * Runs on the server, called elsewhere it is sent there.
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Accepted <BOOL>
 *
 * Example:
 * [cursorObject] call acre_sys_relay_fnc_removeRelay
 *
 * Public: No
 */

params ["_object"];

if (isNull _object) exitWith {false};

if (!isServer) exitWith {
    [QGVAR(removeRelay), [_object]] call CBA_fnc_serverEvent;
    true
};

private _index = GVAR(relays) findIf {(_x get "object") isEqualTo _object};
if (_index == -1) exitWith {false};

private _relay = GVAR(relays) deleteAt _index;
call FUNC(publishRelays);

deleteVehicle (_relay get "terminal");
["acre_relayRemoved", [_object]] call CBA_fnc_globalEvent;

true
