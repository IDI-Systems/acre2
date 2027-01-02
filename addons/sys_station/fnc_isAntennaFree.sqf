#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks if a radio or a station can be connected to a ground spike or the socket of a connector box.
 *
 * Arguments:
 * 0: Ground spike or socket <OBJECT>
 *
 * Return Value:
 * Is free <BOOL>
 *
 * Example:
 * [_socket] call acre_sys_station_fnc_isAntennaFree
 *
 * Public: No
 */

params ["_antenna"];

(_antenna getVariable [QEGVAR(sys_gsa,connectedRadio), ""]) == ""
&& {!alive (_antenna getVariable [QGVAR(station), objNull])}
&& {[_antenna] call FUNC(isAntennaWorking)}
