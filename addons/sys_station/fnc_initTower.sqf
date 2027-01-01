#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Places the connector box of a tower. Server only.
 *
 * Arguments:
 * 0: Tower <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_tower] call acre_sys_station_fnc_initTower
 *
 * Public: No
 */

params ["_tower"];

if (is3DEN) exitWith {};

// The attributes are set after the init event
[{
    params ["_tower"];

    if (isNull _tower || {!isNil {_tower getVariable QGVAR(box)}}) exitWith {};

    private _box = createVehicle [QGVAR(connectorBox), [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _box setVariable [QGVAR(tower), _tower, true];
    {
        _box setVariable [_x, _tower getVariable _x];
    } forEach ([QGVAR(socketCount), QGVAR(antennaHeight)] + ([1, 2, 3, 4, 5, 6] apply {format [QGVAR(antenna%1), _x]}) select {!isNil {_tower getVariable _x}});
    _tower setVariable [QGVAR(box), _box, true];

    [_tower, _box] call FUNC(placeBox);

    _tower addEventHandler ["Deleted", {
        params ["_tower"];

        deleteVehicle (_tower getVariable [QGVAR(box), objNull]);
    }];
}, [_tower]] call CBA_fnc_execNextFrame;
