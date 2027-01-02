#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Disconnects a station from its antenna, it uses its own again. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call acre_sys_station_fnc_disconnect
 *
 * Public: No
 */

params ["_station"];

[_station, objNull] call FUNC(setAntenna);
