#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Puts the terminal on the ground at the foot of its tower and attaches it.
 *
 * Arguments:
 * 0: Tower <OBJECT>
 * 1: Terminal <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_tower, _terminal] call acre_sys_relay_fnc_placeTerminal
 *
 * Public: No
 */

params ["_tower", "_terminal"];

getArray (configOf _tower >> QGVAR(terminalOffset)) params ["_offsetX", "_offsetY"];

private _towerPosition = getPosASL _tower;
private _direction = getDir _tower;
private _position = _towerPosition vectorAdd [
    _offsetX * cos _direction + _offsetY * sin _direction,
    _offsetY * cos _direction - _offsetX * sin _direction,
    0
];
_position set [2, getTerrainHeightASL _position];

detach _terminal;
_terminal setDir _direction;
_terminal setPosASL _position;
_terminal attachTo [_tower];

_terminal setVariable [QGVAR(placedFor), [_towerPosition, _direction]];
