#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets the antenna a radio has while it is connected to an object: a ground spike, or the socket of a connector box that can have another
 * antenna than its class.
 *
 * Arguments:
 * 0: Ground spike antenna or socket <OBJECT>
 *
 * Return Value:
 * Antenna class <STRING>
 *
 * Example:
 * [_gsa] call acre_sys_gsa_fnc_getAntennaComponent
 *
 * Public: No
 */

params ["_gsa"];

_gsa getVariable [QGVAR(antenna), getText (configOf _gsa >> "AcreComponents" >> "componentName")]
