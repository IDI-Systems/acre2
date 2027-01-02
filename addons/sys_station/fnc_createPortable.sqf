#include "script_component.hpp"
/*
 * Author: Zorn
 * Creates a portable station that a player sets up. Runs on the server, so that it stays when the player leaves.
 *
 * Arguments:
 * 0: Position ASL <ARRAY>
 * 1: Direction <NUMBER>
 * 2: Vector up <ARRAY>
 *
 * Return Value:
 * Station <OBJECT>
 *
 * Example:
 * [getPosASL player, 0, [0, 0, 1]] call acre_sys_station_fnc_createPortable
 *
 * Public: No
 */

params ["_position", "_direction", "_vectorUp"];

private _station = createVehicle [QGVAR(portableStation), [0, 0, 0], [], 0, "CAN_COLLIDE"];
_station setDir _direction;
_station setPosASL _position;
_station setVectorUp _vectorUp;
_station setVariable [QGVAR(connectTries), 0]; // Players connect it by hand
_station animateSource ["lid", 1];

_station
