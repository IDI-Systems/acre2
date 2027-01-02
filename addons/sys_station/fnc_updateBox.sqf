#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gives a connector box its sockets and antennas, from its attributes and its tower. Server only.
 *
 * Arguments:
 * 0: Connector box <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_box] call acre_sys_station_fnc_updateBox
 *
 * Public: No
 */

params ["_box"];

private _tower = _box getVariable [QGVAR(tower), objNull];
private _config = [_tower] call FUNC(getTowerConfig);

// Zeus sees them too
{
    private _value = _box getVariable _x;
    if (!isNil "_value") then {
        _box setVariable [_x, _value, true];
    };
} forEach ([QGVAR(socketCount), QGVAR(antennaHeight)] + ([1, 2, 3, 4, 5, 6] apply {format [QGVAR(antenna%1), _x]}));

private _count = _box getVariable [QGVAR(socketCount), 0];
if (_count == 0) then {
    _count = [DEFAULT_SOCKETS, getNumber (_config >> "sockets")] select (!isNull _config);
};
_count = (MIN_SOCKETS max round _count) min MAX_SOCKETS;

private _height = _box getVariable [QGVAR(antennaHeight), 0];
if (_height <= 0) then {
    _height = [DEFAULT_BOX_HEIGHT, getNumber (_config >> "height")] select (!isNull _config);
};
_box setVariable [QGVAR(height), _height, true];

private _sockets = _box getVariable [QGVAR(sockets), []];
deleteVehicle (_sockets select [_count, MAX_SOCKETS]);
_sockets = _sockets select [0, _count];
for "_i" from (count _sockets + 1) to _count do {
    private _socket = createVehicle [QGVAR(socket), [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _socket allowDamage false;
    _socket setVariable [QGVAR(box), _box, true];
    _socket attachTo [_box, _box selectionPosition [format ["connector_%1", _i], "Memory"]];
    _sockets pushBack _socket;
};

{
    private _component = _box getVariable [format [QGVAR(antenna%1), _forEachIndex + 1], DEFAULT_BOX_ANTENNA];
    if !(isClass (configFile >> "CfgAcreComponents" >> _component)) then {
        WARNING_1("Unknown antenna %1 for a connector box",_component);
        _component = DEFAULT_BOX_ANTENNA;
    };
    _x setVariable [QEGVAR(sys_gsa,antenna), _component, true];
} forEach _sockets;
_box setVariable [QGVAR(sockets), _sockets, true];

for "_i" from 1 to MAX_SOCKETS do {
    _box animate [format ["socket_%1", _i], parseNumber (_i > _count), true];
    _box animate [format ["cover_%1", _i], parseNumber (_i <= _count), true];
};
private _isOnMast = getText (_config >> "mounting") == "mast" && {!isNil {_box getVariable QGVAR(placedFor)}};
_box animate ["post", parseNumber _isOnMast, true];
_box animate ["clamps", parseNumber !_isOnMast, true];

// Stations that are connected already
{
    private _station = _x getVariable [QGVAR(station), objNull];
    if (alive _station) then {
        [_station, _x] call FUNC(setAntenna);
    };
} forEach _sockets;
