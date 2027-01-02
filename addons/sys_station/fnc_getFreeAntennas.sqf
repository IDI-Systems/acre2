#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets the antennas a station can be connected to: ground spikes on a mast, and one free socket of each connector box. The nearest one is
 * first.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * Ground spikes with mast and sockets <ARRAY>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getFreeAntennas
 *
 * Public: No
 */

params ["_station"];

private _antennas = [];
{
    private _places = if (typeOf _x == MAST_CLASS) then {[_x]} else {_x getVariable [QGVAR(sockets), []]};
    private _index = _places findIf {[_x] call FUNC(isAntennaFree)};
    if (_index != -1) then {
        _antennas pushBack (_places select _index);
    };
} forEach (nearestObjects [_station, [QGVAR(connectorBox), MAST_CLASS], CABLE_REACH(_station)]);

_antennas
