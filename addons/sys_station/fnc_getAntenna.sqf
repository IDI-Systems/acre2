#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the antenna a station uses.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * Antenna component <STRING>, object it is on, objNull for the station <OBJECT>, height of its tip above the object in metres <NUMBER>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getAntenna
 *
 * Public: No
 */

params ["_station"];

private _antenna = _station getVariable [QGVAR(antenna), objNull];
if (isNull _antenna) exitWith {[OWN_ANTENNA, objNull, OWN_ANTENNA_HEIGHT]};

private _component = [_antenna] call EFUNC(sys_gsa,getAntennaComponent);
private _box = _antenna getVariable [QGVAR(box), objNull];
if (isNull _box) exitWith {[_component, _antenna, getNumber (configFile >> "CfgAcreComponents" >> _component >> "height")]};

[_component, _box getVariable [QGVAR(tower), _box], _box getVariable [QGVAR(height), DEFAULT_BOX_HEIGHT]]
