#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Finds the first slot of a station without a radio.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Slots that are taken anyway <ARRAY> (default: [])
 *
 * Return Value:
 * Slot, from 0, -1 if there is none <NUMBER>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getFreeSlot
 *
 * Public: No
 */

params ["_station", ["_taken", []]];

private _free = -1;
{
    if ((_x select SLOT_CLASS) == "" && {!(_forEachIndex in _taken)}) exitWith {
        _free = _forEachIndex;
    };
} forEach (_station getVariable [QGVAR(slots), []]);

_free
