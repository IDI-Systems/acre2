#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets what is known about a tower.
 *
 * Arguments:
 * 0: Tower <OBJECT>
 *
 * Return Value:
 * Config in acre_sys_station_towers, configNull if it isn't a known tower <CONFIG>
 *
 * Example:
 * [_tower] call acre_sys_station_fnc_getTowerConfig
 *
 * Public: No
 */

params ["_tower"];

private _towers = "true" configClasses (configFile >> QGVAR(towers));
_towers param [_towers findIf {_tower isKindOf configName _x}, configNull]
