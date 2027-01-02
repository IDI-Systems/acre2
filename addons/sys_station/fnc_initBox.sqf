#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets up a connector box. Without a tower of its own it belongs to the nearest one, if there is one close by. Server only.
 *
 * Arguments:
 * 0: Connector box <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_box] call acre_sys_station_fnc_initBox
 *
 * Public: No
 */

params ["_box"];

if (is3DEN) exitWith {};

// The attributes are set after the init event
[{
    params ["_box"];

    if (isNull _box || {_box in GVAR(boxes)}) exitWith {};
    GVAR(boxes) pushBack _box;

    if (isNil {_box getVariable QGVAR(tower)}) then {
        private _classes = ("true" configClasses (configFile >> QGVAR(towers))) apply {configName _x};
        private _towers = (nearestObjects [_box, _classes, TOWER_DISTANCE]) select {alive _x};
        if (_towers isNotEqualTo []) then {
            _box setVariable [QGVAR(tower), _towers select 0, true];
        };
    };

    _box addEventHandler ["Deleted", {
        params ["_box"];

        deleteVehicle (_box getVariable [QGVAR(sockets), []]);
    }];

    [_box] call FUNC(updateBox);
}, [_box]] call CBA_fnc_execNextFrame;
