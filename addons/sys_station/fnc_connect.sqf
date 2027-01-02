#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Connects a station to an antenna a player has chosen. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Ground spike with mast or socket of a connector box <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, _socket] call acre_sys_station_fnc_connect
 *
 * Public: No
 */

params ["_station", "_antenna"];

if (!alive _station || {!([_antenna] call FUNC(isAntennaFree))} || {_station distance _antenna > CABLE_REACH(_station) + CABLE_TOLERANCE}) exitWith {};

[_station, _antenna] call FUNC(setAntenna);
