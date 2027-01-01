#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Zeus module: opens the settings of the station or connector box it is placed on.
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
 * [_logic, [], true] call acre_sys_station_fnc_moduleEdit
 *
 * Public: No
 */

params ["_logic", "", ["_activated", true]];

if (!_activated || {!local _logic} || {!hasInterface}) exitWith {};

private _object = attachedTo _logic;
private _classes = [QGVAR(utilityRack), QGVAR(connectorBox)];
if !(typeOf _object in _classes) then {
    _object = _object getVariable [QGVAR(box), objNull]; // A tower
};
if (isNull _object) then {
    _object = (nearestObjects [_logic, _classes, EDIT_DISTANCE]) param [0, objNull];
};
deleteVehicle _logic;

if (!alive _object) exitWith {
    [[ICON_RADIO_CALL], [localize LSTRING(edit_nothing)]] call CBA_fnc_notify;
};

// Zeus is still busy with placing the module
[LINKFUNC(openEdit), [_object]] call CBA_fnc_execNextFrame;
