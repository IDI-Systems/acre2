#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Turns an object into a radio relay. For an object that already is one, only the given settings are changed and "active" is ignored,
 * so an init field that runs again for every joining player doesn't switch a relay back on.
 * Runs on the server, called elsewhere it is sent there.
 *
 * Arguments:
 * 0: Object <OBJECT>
 * 1: Settings, see acre_api_fnc_addRelay <HASHMAP or ARRAY> (default: [])
 *
 * Return Value:
 * Accepted <BOOL>
 *
 * Example:
 * [cursorObject, [["height", 12], ["power", 20000]]] call acre_sys_relay_fnc_addRelay
 *
 * Public: No
 */

params ["_object", ["_settings", []]];

if (isNull _object) exitWith {false};

if (!isServer) exitWith {
    [QGVAR(addRelay), [_object, _settings]] call CBA_fnc_serverEvent;
    true
};

_settings = [_settings] call FUNC(checkSettings);

private _relay = [_object] call FUNC(getRelay);
if (_relay isNotEqualTo createHashMap) exitWith {
    _settings deleteAt "active";
    _relay merge [_settings, true];
    call FUNC(publishRelays);
    true
};

private _id = GVAR(nextRelayId);
GVAR(nextRelayId) = _id + 1;

_relay = createHashMapFromArray [
    ["id", _id],
    ["object", _object],
    ["active", true],
    ["mode", MODE_SIMPLE],
    ["antenna", DEFAULT_ANTENNA],
    ["height", DEFAULT_HEIGHT],
    ["power", DEFAULT_POWER],
    ["powerFactor", 1],
    ["radio", ""],
    ["rackObject", objNull],
    ["terminal", objNull]
];
_relay merge [_settings, true];

GVAR(relays) pushBack _relay;
call FUNC(publishRelays);

["acre_relayAdded", [_object]] call CBA_fnc_globalEvent;

true
