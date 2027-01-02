#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the antenna of the radios in a station, for players who talk over them. ACRE2 calls this with the config entry
 * acre_rackAntennaFnc.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * Antenna as sys_components lists it <ARRAY>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getRackAntenna
 *
 * Public: No
 */

params ["_station"];

([_station] call FUNC(getAntenna)) params ["_component", "_object", "_height"];
if (isNull _object) then {
    _object = _station;
};

// The same place as for the relay, see fnc_getNodes of sys_relay
[_component, _object, (getPosASL _object) vectorAdd [0, 0, _height], vectorDir _object]
