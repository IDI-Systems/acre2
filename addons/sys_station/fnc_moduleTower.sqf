#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Module for 3DEN and Zeus: a tower with its connector box and a utility rack, already connected.
 *
 * Arguments:
 * 0: Module <OBJECT>
 * 1: Synchronized units <ARRAY>
 * 2: Is activated <BOOL> (default: true)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_logic, [], true] call acre_sys_station_fnc_moduleTower
 *
 * Public: No
 */

params ["_logic", "", ["_activated", true]];

if (!isServer || {!_activated} || {is3DEN}) exitWith {};

// Modules run scheduled
isNil {
    private _class = _logic getVariable [QGVAR(towerClass), QGVAR(towerBig1)];
    private _position = getPosATL _logic;
    _position set [2, 0];

    private _tower = createVehicle [_class, _position, [], 0, "CAN_COLLIDE"];
    _tower setDir getDir _logic;
    _tower setPosATL _position;

    private _names = [QGVAR(preset)];
    for "_i" from 1 to MAX_SLOTS do {
        _names append [format [QGVAR(radio%1), _i], format [QGVAR(channel%1), _i]];
    };
    private _settings = (_names select {!isNil {_logic getVariable _x}}) apply {[_x, _logic getVariable _x]};

    [{
        params ["_tower"];

        isNull _tower || {!isNull (_tower getVariable [QGVAR(box), objNull])}
    }, {
        params ["_tower", "_settings"];

        if (isNull _tower) exitWith {};

        private _box = _tower getVariable QGVAR(box);
        private _station = createVehicle [QGVAR(utilityRack), [0, 0, 0], [], 0, "CAN_COLLIDE"];
        {
            _station setVariable _x;
        } forEach _settings;
        _station setVariable [QGVAR(link), _box];

        private _place = _box getPos [RACK_GAP, getDir _box + 90];
        _place set [2, 0];
        _station setDir getDir _box;
        _station setPosATL _place;
        _tower setVariable [QGVAR(station), _station, true];
    }, [_tower, _settings]] call CBA_fnc_waitUntilAndExecute;

    deleteVehicle _logic;
};
