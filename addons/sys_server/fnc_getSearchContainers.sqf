#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the object and all containers inside it (e.g. a vest in a backpack in a crate), to search for radios.
 * everyContainer only returns the containers directly inside another one.
 * A unit's own uniform, vest and backpack are not included, as acre_sys_core_fnc_getGear covers those.
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Object and nested containers <ARRAY>
 *
 * Example:
 * [cursorObject] call acre_sys_server_fnc_getSearchContainers
 *
 * Public: No
 */

params ["_object"];

private _pending = if (_object isKindOf "Man") then {
    [uniformContainer _object, vestContainer _object, backpackContainer _object]
} else {
    [_object]
};
private _containers = [_object];

while {_pending isNotEqualTo []} do {
    private _nested = (everyContainer (_pending deleteAt 0)) apply {_x select 1};
    _containers append _nested;
    _pending append _nested;
};

_containers
