#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * A player wants to put a radio into a station, it goes into the first free slot. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Unique radio ID <STRING>
 * 2: Player <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, "acre_prc152_id_1", player] call acre_sys_station_fnc_requestMount
 *
 * Public: No
 */

params ["_station", "_radioId", "_unit"];

if (!alive _station || {!alive _unit} || {_station getVariable [QGVAR(isPacked), false]}) exitWith {};

private _jobs = _station getVariable [QGVAR(jobs), []];
if (_jobs findIf {(_x get "radio") == _radioId} != -1) exitWith {};

private _slot = [_station, _jobs apply {_x get "slot"}] call FUNC(getFreeSlot);
if (_slot == -1) exitWith {};

[_station, _slot, BASECLASS(_radioId), 0, _radioId, _unit] call FUNC(addJob);
