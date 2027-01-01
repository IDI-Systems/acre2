#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Creates a voice link and publishes it. Server only.
 *
 * Arguments:
 * 0: Link ID <STRING>
 * 1: Units <ARRAY>
 * 2: Settings, see acre_sys_link_fnc_parseChanges <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_link_2_0", [unit1, unit2], createHashMap] call acre_sys_link_fnc_serverCreate
 *
 * Public: No
 */

params ["_linkId", "_units", "_changes"];
TRACE_1("serverCreate",_this);

if (_linkId in GVAR(links)) exitWith {};

// Units can be deleted while the request is on its way
if (_units findIf {isNull _x} != -1) exitWith {
    WARNING_1("Voice link %1 was not created, a unit no longer exists",_linkId);
};

private _link = createHashMapFromArray [
    ["units", _units],
    ["quality", _units apply {1}],
    ["volume", 1],
    ["spatial", _units apply {"center"}],
    ["speakers", +_units],
    ["listeners", +_units]
];

[_linkId, _changes, _link] call FUNC(serverUpdate);
