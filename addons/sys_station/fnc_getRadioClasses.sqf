#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets the radios of a station, in 3DEN those of its attributes.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * Radio class of each slot, "" for none <ARRAY>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getRadioClasses
 *
 * Public: No
 */

params ["_station"];

if (is3DEN) exitWith {
    [1, 2, 3, 4, 5] apply {_station getVariable [format [QGVAR(radio%1), _x], ""]}
};

(_station getVariable [QGVAR(slots), []]) apply {_x select SLOT_CLASS}
