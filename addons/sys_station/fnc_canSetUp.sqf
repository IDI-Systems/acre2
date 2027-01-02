#include "script_component.hpp"
/*
 * Author: Zorn
 * Whether a unit can set up a portable station where it is.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Can set it up <BOOL>
 *
 * Example:
 * [player] call acre_sys_station_fnc_canSetUp
 *
 * Public: No
 */

params ["_unit"];

alive _unit
&& {isNull objectParent _unit}
&& {isTouchingGround _unit} // Not while swimming
&& {QUOTE(PORTABLE_ITEM) in (items _unit)} // hasItem uses a cache: a second call in the same frame would set up another station
