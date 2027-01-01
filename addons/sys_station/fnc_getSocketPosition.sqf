#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets the place of the antenna a socket of a connector box belongs to: the tip is at the height of the box, on its tower. ACRE2 asks for
 * this with the config entry acre_antennaPosFnc and adds the length of the antenna.
 *
 * Arguments:
 * 0: Socket <OBJECT>
 *
 * Return Value:
 * Position ASL <ARRAY>
 *
 * Example:
 * [_socket] call acre_sys_station_fnc_getSocketPosition
 *
 * Public: No
 */

params ["_socket"];

private _box = _socket getVariable [QGVAR(box), _socket];
private _tower = _box getVariable [QGVAR(tower), _box];
if (!alive _tower) exitWith {getPosASL _box};

private _length = getNumber (configFile >> "CfgAcreComponents" >> ([_socket] call EFUNC(sys_gsa,getAntennaComponent)) >> "height");

(getPosASL _tower) vectorAdd [0, 0, (_box getVariable [QGVAR(height), DEFAULT_BOX_HEIGHT]) - _length]
