#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks whether an object is a relay that is switched on and not destroyed.
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Active <BOOL>
 *
 * Example:
 * [cursorObject] call acre_sys_relay_fnc_isRelayActive
 *
 * Public: No
 */

params ["_object"];

alive _object && {([_object] call FUNC(getRelay)) getOrDefault ["active", false]}
