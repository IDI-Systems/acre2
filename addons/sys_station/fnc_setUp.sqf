#include "script_component.hpp"
/*
 * Author: Zorn
 * Sets up a portable station in front of a unit that carries one. Runs where the unit is local, the server creates the station.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call acre_sys_station_fnc_setUp
 *
 * Public: No
 */

params ["_unit"];

if !([_unit] call FUNC(canSetUp)) exitWith {};

_unit removeItem QUOTE(PORTABLE_ITEM);

if (EGVAR(sys_core,aceLoaded) && {stance _unit == "STAND"}) then {
    [_unit, "AmovPercMstpSrasWrflDnon_diary"] call ace_common_fnc_doAnimation;
};

private _direction = getDir _unit;
private _position = (getPosASL _unit) vectorAdd [SETUP_DISTANCE * sin _direction, SETUP_DISTANCE * cos _direction, 0];
private _vectorUp = [0, 0, 1];
private _surfaces = lineIntersectsSurfaces [_position vectorAdd [0, 0, 1.5], _position vectorDiff [0, 0, 1.5], _unit, objNull, true, 1, "GEOM", "FIRE"];
if (_surfaces isNotEqualTo []) then {
    _position = _surfaces select 0 select 0;
    _vectorUp = _surfaces select 0 select 1;
};

// Its front looks at the unit
[QGVAR(createPortable), [_position, _direction + 180, _vectorUp]] call CBA_fnc_serverEvent;
