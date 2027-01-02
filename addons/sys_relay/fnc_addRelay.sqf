#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Turns an object into a radio relay. For an object that already is one, only the given settings are changed and "active" is ignored,
 * so an init field that runs again for every joining player doesn't switch a relay back on. For the same reason, the same channels
 * again don't change anything.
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
    private _before = [_relay get "rackObject", _relay get "channels"];
    _relay merge [_settings, true];
    if (_before isNotEqualTo [_relay get "rackObject", _relay get "channels"]) then {
        _relay set ["channelsPending", true];
    };
    [_relay] call FUNC(setRackPreset);
    call FUNC(publishRelays);
    true
};

private _id = GVAR(nextRelayId);
GVAR(nextRelayId) = _id + 1;

_relay = createHashMapFromArray [
    ["id", _id],
    ["object", _object],
    ["active", true],
    ["antenna", DEFAULT_ANTENNA],
    ["antennaObject", objNull], // The height is above this object, if it isn't the relay itself
    ["channels", []],
    ["channelsPending", true], // Not yet set on the radios in its racks, see fnc_checkRelays
    ["height", DEFAULT_HEIGHT],
    ["power", DEFAULT_POWER],
    ["powerFactor", 1],
    ["preset", ""],
    ["radio", ""],
    ["rackObject", objNull]
];
_relay merge [_settings, true];
[_relay] call FUNC(setRackPreset);

GVAR(relays) pushBack _relay;
call FUNC(publishRelays);

["acre_relayAdded", [_object]] call CBA_fnc_globalEvent;

true
