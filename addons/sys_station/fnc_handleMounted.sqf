#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * A radio was put into a rack or taken out of it. The server doesn't know the data of the racks, so it is told. Server only.
 *
 * Arguments:
 * 0: Unique rack ID <STRING>
 * 1: Unique radio ID, "" if the rack is empty now <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_vrc103_id_1", "acre_prc117f_id_1"] call acre_sys_station_fnc_handleMounted
 *
 * Public: No
 */

params ["_rackId", "_radioId"];

_rackId = toLowerANSI _rackId; // As sys_rack lists them, it can come from typeOf

private _index = GVAR(stations) findIf {_rackId in (_x getVariable [QEGVAR(sys_rack,vehicleRacks), []])};
if (_index == -1) exitWith {}; // A vehicle

private _station = GVAR(stations) select _index;
[_station] call FUNC(runJobs); // It may not have noticed the new rack yet

private _slots = _station getVariable QGVAR(slots);
private _slot = _slots findIf {(_x select SLOT_RACK) == _rackId};
if (_slot == -1) exitWith {};

private _jobs = _station getVariable QGVAR(jobs);
private _job = _jobs param [0, createHashMap];
private _isWaiting = (_job getOrDefault ["slot", -1]) == _slot && {(_job get "stage") == "radio"};

if (_radioId == "") exitWith {
    if (_isWaiting) then { // The player didn't have the radio any more
        _job set ["class", ""];
        _job set ["player", objNull];
        _job set ["stage", "clear"];
        [_station] call FUNC(runJobs);
    } else {
        [_station, _slot, ""] call FUNC(addJob);
    };
};

(_slots select _slot) set [SLOT_RADIO, toLowerANSI _radioId];
_station setVariable [QGVAR(slots), _slots, true];

if (_isWaiting) then {
    // A player's radio keeps its channel
    if ((_job get "radio") == "") then {
        [QEGVAR(sys_relay,setRadioChannel), [_station, _radioId, _job get "channel"], _job get "player"] call CBA_fnc_targetEvent;
    };
    _jobs deleteAt 0;
};

[_station] call FUNC(updateLook);
[_station] call FUNC(runJobs);
