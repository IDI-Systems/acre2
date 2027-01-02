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
    private _classes = [];
    for "_i" from 1 to SLOT_COUNT(_station) do {
        _classes pushBack (_station getVariable [format [QGVAR(radio%1), _i], ""]);
    };
    _classes
};

(_station getVariable [QGVAR(slots), []]) apply {_x select SLOT_CLASS}
