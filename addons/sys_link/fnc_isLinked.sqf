#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Checks if the local player hears a unit through a voice link, as long as the link exists and also while the unit is silent.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Is linked <BOOL>
 *
 * Example:
 * [unit1] call acre_sys_link_fnc_isLinked
 *
 * Public: No
 */

params ["_unit"];

private _linked = false;

{
    if (_unit in (_y get "speakers") && {acre_player in (_y get "listeners")}) exitWith {
        _linked = true;
    };
} forEach GVAR(links);

_linked
