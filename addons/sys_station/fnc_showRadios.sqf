#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Places the models of the radios in a station, on this machine.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Radio class of each slot, "" for none <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, ["ACRE_PRC117F", "", "", "", ""]] call acre_sys_station_fnc_showRadios
 *
 * Public: No
 */

params ["_station", "_classes"];

if (isNull _station) exitWith {};

private _models = _station getVariable QGVAR(models);
if (isNil "_models") then {
    _station addEventHandler ["Deleted", {
        params ["_station"];

        deleteVehicle (_station getVariable [QGVAR(models), []]);
    }];
    _models = [];
};
deleteVehicle _models;
_models = [];

{
    if (_x == "") then {continue};

    private _config = configFile >> QGVAR(radios) >> _x;
    private _point = format ["slot_%1_%2", _forEachIndex + 1, getText (_config >> "mount")];
    private _position = _station selectionPosition [_point, "Memory"];
    private _direction = (_station selectionPosition [_point + "_dir", "Memory"]) vectorDiff _position;
    private _up = (_station selectionPosition [_point + "_up", "Memory"]) vectorDiff _position;

    private _model = createSimpleObject [(getText (_config >> "model")) trim ["\", 1], getPosWorld _station, true];
    _model attachTo [_station, _position];
    _model setVectorDirAndUp [_direction, _up];
    _models pushBack _model;
} forEach _classes;

_station setVariable [QGVAR(models), _models];
