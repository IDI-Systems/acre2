#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the antennas of a radio, kept for ANTENNAS_TIME: they are needed for every relay in reach.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Per antenna: position ASL, direction, class <ARRAY>
 *
 * Example:
 * ["acre_prc152_id_1"] call acre_sys_relay_fnc_getAntennas
 *
 * Public: No
 */

params ["_radioId"];

(GVAR(antennas) getOrDefault [_radioId, [-1e6, []]]) params ["_time", "_antennas"];
if (diag_tickTime - _time < ANTENNAS_TIME) exitWith {_antennas};

_antennas = ([_radioId] call EFUNC(sys_components,findAntenna)) apply {[_x select 2, _x select 3, _x select 0]};
GVAR(antennas) set [_radioId, [diag_tickTime, _antennas]];

_antennas
