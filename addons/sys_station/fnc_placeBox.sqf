#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Puts the connector box of a tower in its place.
 *
 * Arguments:
 * 0: Tower <OBJECT>
 * 1: Connector box <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_tower, _box] call acre_sys_station_fnc_placeBox
 *
 * Public: No
 */

params ["_tower", "_box"];

private _config = [_tower] call FUNC(getTowerConfig);
private _listed = getArray (_config >> "boxPosition");

private _position = [];
private _direction = getDir _tower;
if (_listed isNotEqualTo []) then {
    _position = _tower modelToWorldWorld [_listed select 0, _listed select 1, 0];
} else {
    // The first side with nothing in the way
    (boundingBoxReal _tower) params ["_min", "_max"];
    private _places = [
        [0, (_max select 1) + BOX_GAP, 0],
        [0, (_min select 1) - BOX_GAP, 0],
        [(_max select 0) + BOX_GAP, 0, 0],
        [(_min select 0) - BOX_GAP, 0, 0]
    ] apply {
        private _place = _tower modelToWorldWorld _x;
        [_place select 0, _place select 1, getTerrainHeightASL _place]
    };
    private _index = _places findIf {
        private _middle = _x vectorAdd [0, 0, 0.5];
        [[BOX_GAP, 0, 0], [0, BOX_GAP, 0], [0, 0, 1]] findIf {
            lineIntersectsSurfaces [_middle vectorAdd _x, _middle vectorDiff (_x vectorMultiply 0.4), _box, objNull, true, 1, "GEOM", "NONE"] isNotEqualTo []
        } == -1
    };
    _position = _places select (_index max 0);
    _direction = _tower getDir _position;
};
_position set [2, getTerrainHeightASL _position];

_box setDir _direction;
_box setVectorUp [0, 0, 1];
_box setPosASL _position;
_box setVariable [QGVAR(placedFor), [getPosASL _tower, getDir _tower]];
