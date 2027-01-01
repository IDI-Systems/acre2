#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks if a ground spike or the socket of a connector box has an antenna: the box and its tower have to be there.
 *
 * Arguments:
 * 0: Ground spike or socket <OBJECT>
 *
 * Return Value:
 * Is working <BOOL>
 *
 * Example:
 * [_socket] call acre_sys_station_fnc_isAntennaWorking
 *
 * Public: No
 */

params ["_antenna"];

private _box = _antenna getVariable [QGVAR(box), _antenna];

alive _antenna && {alive _box} && {alive (_box getVariable [QGVAR(tower), _box])}
