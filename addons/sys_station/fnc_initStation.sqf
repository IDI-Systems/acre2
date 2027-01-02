#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets up a station placed in 3DEN, by Zeus or by a script: makes it a relay and puts its radios into it. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call acre_sys_station_fnc_initStation
 *
 * Public: No
 */

params ["_station"];

if (is3DEN) exitWith {};

// The attributes are set after the init event
[{
    params ["_station"];

    if (isNull _station || {!isNil {_station getVariable QGVAR(slots)}}) exitWith {};

    private _slots = [];
    for "_i" from 1 to SLOT_COUNT(_station) do {
        _slots pushBack ["", "", "", 0];
    };
    _station setVariable [QGVAR(slots), _slots, true];
    _station setVariable [QGVAR(jobs), []];
    _station setVariable [QGVAR(connectTries), _station getVariable [QGVAR(connectTries), CONNECT_TRIES]];
    GVAR(stations) pushBack _station;
    _station addEventHandler ["Deleted", {
        params ["_station"];

        [_station] call FUNC(deleteCable);
    }];

    private _preset = _station getVariable [QGVAR(preset), "default"];
    _station setVariable [QGVAR(preset), _preset, true];

    private _isRelay = true;
    if (getNumber (configOf _station >> QGVAR(hasModes)) == 1) then {
        private _mode = _station getVariable [QGVAR(mode), MODE_RELAY];
        _isRelay = _mode != MODE_OPERATOR;
        _station setVariable [QGVAR(mode), [MODE_OPERATOR, MODE_RELAY] select _isRelay, true];
        _station setVariable [QEGVAR(sys_rack,relayOnly), _isRelay, true];
    };

    [_station, [
        ["active", _isRelay],
        ["antenna", OWN_ANTENNA],
        ["height", OWN_ANTENNA_HEIGHT],
        ["preset", _preset],
        ["rackObject", _station]
    ]] call EFUNC(sys_relay,addRelay);

    for "_i" from 1 to SLOT_COUNT(_station) do {
        private _class = _station getVariable [format [QGVAR(radio%1), _i], ["", DEFAULT_RADIO(_station)] select (_i == 1)];
        private _channel = _station getVariable [format [QGVAR(channel%1), _i], _i];
        _station setVariable [format [QGVAR(channel%1), _i], _channel, true]; // For Zeus
        if (_class != "") then {
            [_station, _i - 1, _class, _channel] call FUNC(addJob);
        };
    };

    private _linkName = _station getVariable [QGVAR(linkName), ""];
    if (_linkName != "" && {isNull (missionNamespace getVariable [_linkName, objNull])}) then {
        WARNING_2("There is no %1 to connect station %2 to",_linkName,_station);
    };

    [_station] call FUNC(updateLook);
}, [_station]] call CBA_fnc_execNextFrame;
