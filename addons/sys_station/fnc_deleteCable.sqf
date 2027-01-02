#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Removes the cable between a station and its antenna. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call acre_sys_station_fnc_deleteCable
 *
 * Public: No
 */

params ["_station"];

(_station getVariable [QGVAR(cable), []]) params [["_rope", objNull], ["_start", objNull], ["_end", objNull], ["_plugs", []]];
ropeDestroy _rope;
deleteVehicle _start;
deleteVehicle _end;
{
    _x params ["_object", "_number"];
    _object animate [format ["plug_%1", _number], 1, true];
} forEach _plugs;
_station setVariable [QGVAR(cable), []];
