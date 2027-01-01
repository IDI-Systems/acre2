#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the relay an object is.
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Relay, empty if the object isn't one <HASHMAP>
 *
 * Example:
 * [cursorObject] call acre_sys_relay_fnc_getRelay
 *
 * Public: No
 */

params ["_object"];

private _index = if (isNull _object) then {-1} else {GVAR(relays) findIf {(_x get "object") isEqualTo _object}};
if (_index == -1) exitWith {createHashMap};

GVAR(relays) select _index
