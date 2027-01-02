#include "script_component.hpp"
/*
 * Author: Zorn
 * Removes a portable station and gives the unit its item. Only the first one gets it if two players pack it up at once, and nobody
 * while there is a radio in it or on its way.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Unit <OBJECT>
 *
 * Return Value:
 * Packed up <BOOL>
 *
 * Example:
 * [cursorObject, player] call acre_sys_station_fnc_packUpServer
 *
 * Public: No
 */

params ["_station", "_unit"];

if (
    !alive _station
    || {!alive _unit}
    || {!(_station isKindOf QGVAR(portableStation))}
    || {_station getVariable [QGVAR(isPacked), false]}
    || {!([_station] call FUNC(isEmpty))}
) exitWith {false};

_station setVariable [QGVAR(isPacked), true]; // It is still there until the end of the frame
deleteVehicle _station;
[QGVAR(giveItem), [_unit], _unit] call CBA_fnc_targetEvent;

true
