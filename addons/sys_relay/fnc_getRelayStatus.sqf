#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the state of a relay. Only machines with a player know its radios.
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Status, see acre_api_fnc_getRelayStatus. Empty if the object isn't a relay <HASHMAP>
 *
 * Example:
 * [cursorObject] call acre_sys_relay_fnc_getRelayStatus
 *
 * Public: No
 */

params ["_object"];

private _relay = [_object] call FUNC(getRelay);
if (_relay isEqualTo createHashMap) exitWith {_relay};

private _active = [_object] call FUNC(isRelayActive);
private _radios = [_relay] call FUNC(getRelayRadios);

private _frequencies = [];
if (_active) then {
    {
        _frequencies pushBackUnique (_x select 2);
    } forEach ([_relay, _radios] call FUNC(getRelayChannels));
};

createHashMapFromArray [
    ["active", _active],
    ["works", GVAR(enabled) && {_frequencies isNotEqualTo []}],
    ["behaviour", GVAR(behaviour)],
    ["frequencies", _frequencies],
    ["radios", _radios],
    ["antenna", _relay get "antenna"],
    ["height", _relay get "height"]
]
