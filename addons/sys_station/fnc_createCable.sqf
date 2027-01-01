#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Lays the cable between a station and its antenna, or removes it if it has none. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call acre_sys_station_fnc_createCable
 *
 * Public: No
 */

params ["_station"];

[_station] call FUNC(deleteCable);

private _antenna = _station getVariable [QGVAR(antenna), objNull];
if (isNull _antenna || {!alive _station}) exitWith {};

// Where the cable ends: at the plugs in the panel of the station and in the socket, or at the foot of the ground spike on its mast
private _size = [_station] call FUNC(getSize);
private _startOffset = _station selectionPosition [format ["plug_%1_end", _size], "Memory"];
private _plugs = [[_station, _size]];
private _start = _station modelToWorldWorld _startOffset;

private _endObject = _antenna;
private _endOffset = [[0, 0, 0], [-0.097, -0.003, 4.126] vectorDiff (boundingCenter _antenna)] select (typeOf _antenna == MAST_CLASS);
private _box = _antenna getVariable [QGVAR(box), objNull];
if (!isNull _box) then {
    private _number = ((_box getVariable [QGVAR(sockets), []]) find _antenna) + 1;
    _endObject = _box;
    _endOffset = _box selectionPosition [format ["plug_%1_end", _number], "Memory"];
    _plugs pushBack [_box, _number];
};
private _end = _endObject modelToWorldWorld _endOffset;

{
    _x params ["_object", "_number"];
    _object animate [format ["plug_%1", _number], 0, true];
} forEach _plugs;

private _helpers = [[_station, _start], [_endObject, _end]] apply {
    _x params ["_object", "_position"];

    private _helper = createVehicle [CABLE_HELPER, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _helper allowDamage false;
    _helper disableCollisionWith _object;
    _helper setPosASL (_position vectorDiff [0, 0, CABLE_HELPER_HEIGHT]);
    hideObjectGlobal _helper;
    _helper
};

(_helpers select 1) attachTo [_endObject, _endOffset];

private _length = _start vectorDistance _end;
_length = _length + ((_length * CABLE_SLACK) min CABLE_SLACK_MAX);
private _segments = (ceil (_length / CABLE_SEGMENT)) min CABLE_SEGMENTS_MAX;
private _rope = ropeCreate [_helpers select 0, [0, 0, 0], _helpers select 1, [0, 0, 0], _length, nil, nil, CABLE_ROPE, _segments];

// Arma doesn't move a rope that starts at an attached object, it would be a straight line that ends too early. Not attached at
// all, the helper falls as soon as something touches it.
[{
    params ["_helper", "_station", "_offset"];

    if (isNull _helper || {isNull _station}) exitWith {};
    _helper attachTo [_station, _offset];
}, [_helpers select 0, _station, _startOffset], CABLE_SETTLE_TIME] call CBA_fnc_waitAndExecute;

_station setVariable [QGVAR(cable), [_rope] + _helpers + [_plugs]];
_station setVariable [QGVAR(cablePlaces), [getPosASL _station, getPosASL _antenna]];
