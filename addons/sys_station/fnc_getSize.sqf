#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets the size of a station's model: it has room up to the highest slot with a radio.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * Slots, 1 to 5 <NUMBER>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getSize
 *
 * Public: No
 */

params ["_station"];

private _size = 1;
{
    if (_x != "") then {
        _size = _forEachIndex + 1;
    };
} forEach ([_station] call FUNC(getRadioClasses));

_size
