#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets the antenna or connector box a station was linked to, by its name in 3DEN or by the tower module.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * Connector box or ground spike with mast, objNull if there is no link <OBJECT>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getLink
 *
 * Public: No
 */

params ["_station"];

private _link = _station getVariable [QGVAR(link), objNull];
if (!isNull _link) exitWith {_link};

private _name = _station getVariable [QGVAR(linkName), ""];
if (_name == "") exitWith {objNull};

private _object = missionNamespace getVariable [_name, objNull];
_object = _object getVariable [QGVAR(box), _object]; // A tower has a box
[objNull, _object] select (typeOf _object in [QGVAR(connectorBox), MAST_CLASS])
