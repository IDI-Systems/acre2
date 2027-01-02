#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Runs each second on the server: changes the radios of the stations, connects new ones to an antenna, and disconnects those whose antenna
 * is gone. Moves the connector box of a tower that was moved. Lays the cables again when a player has joined.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call acre_sys_station_fnc_checkStations
 *
 * Public: No
 */

GVAR(stations) = GVAR(stations) select {!isNull _x};
GVAR(boxes) = GVAR(boxes) select {!isNull _x};

{
    private _place = _x getVariable [QGVAR(placedFor), []];
    private _tower = _x getVariable [QGVAR(tower), objNull];
    if (_place isNotEqualTo [] && {!isNull _tower} && {(_place select 0) distance (getPosASL _tower) > 0.1 || {abs ((_place select 1) - getDir _tower) > 1}}) then {
        [_tower, _x] call FUNC(placeBox);
    };
} forEach GVAR(boxes);

// A player who joins gets the cables that are already there as straight lines, see fnc_createCable
private _readyPlayers = ([] call CBA_fnc_players) select {[_x] call EFUNC(sys_relay,isPlayerReady)};
private _hasJoined = (_readyPlayers - GVAR(readyPlayers)) isNotEqualTo [];
GVAR(readyPlayers) = _readyPlayers;

{
    private _station = _x;
    [_station] call FUNC(runJobs);

    private _tries = _station getVariable [QGVAR(connectTries), 0];
    if (_tries > 0 && {alive _station}) then {
        _station setVariable [QGVAR(connectTries), _tries - 1];

        private _link = [_station] call FUNC(getLink);
        private _antennas = [_station] call FUNC(getFreeAntennas);
        if (!isNull _link) then {
            _antennas = _antennas select {_x == _link || {(_x getVariable [QGVAR(box), objNull]) == _link}};
            if (_tries == 1 && {_antennas isEqualTo []}) then {
                WARNING_2("Station %1 can't reach %2 or it has no free socket",_station,_link);
            };
        };

        // Those with a link come first
        if (_antennas isNotEqualTo [] && {!isNull _link || {_tries < CONNECT_TRIES - 1}}) then {
            [_station, _antennas select 0] call FUNC(setAntenna);
        };
    };

    if (_station getVariable [QGVAR(isConnected), false]) then {
        private _antenna = _station getVariable [QGVAR(antenna), objNull];
        if (
            !alive _station
            || {!([_antenna] call FUNC(isAntennaWorking))}
            || {(_antenna getVariable [QGVAR(station), objNull]) != _station}
            || {_station distance _antenna > CABLE_REACH(_station) + CABLE_TOLERANCE}
        ) then {
            [_station, objNull] call FUNC(setAntenna);
        } else {
            (_station getVariable [QGVAR(cablePlaces), [[0, 0, 0], [0, 0, 0]]]) params ["_from", "_to"];
            if (_hasJoined || {_from distance (getPosASL _station) > CABLE_MOVED} || {_to distance (getPosASL _antenna) > CABLE_MOVED}) then {
                [_station] call FUNC(createCable);
            };
        };
    };
} forEach GVAR(stations);
