#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns whether the radios in the racks of an object only relay. They can be set, but nobody talks over them.
 *
 * Arguments:
 * 0: Vehicle or relay station <OBJECT>
 *
 * Return Value:
 * Only relays <BOOL>
 *
 * Example:
 * [cursorObject] call acre_sys_rack_fnc_isRelayOnly
 *
 * Public: No
 */

params ["_vehicle"];

// A station with several modes changes it with the variable
_vehicle getVariable [QGVAR(relayOnly), getNumber (configOf _vehicle >> QGVAR(relayOnly)) == 1]
