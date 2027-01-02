#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Ends the use of the radios in a station by the local player, also a transmission.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call acre_sys_station_fnc_stopUsing
 *
 * Public: No
 */

params ["_station"];

{
    private _radioId = _x select SLOT_RADIO;
    if (_radioId != "" && {_radioId in ACRE_ACCESSIBLE_RACK_RADIOS}) then {
        [_station, acre_player, _radioId] call EFUNC(sys_rack,stopUsingMountedRadio);
    };
} forEach (_station getVariable [QGVAR(slots), []]);
