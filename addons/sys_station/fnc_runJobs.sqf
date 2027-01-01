#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Takes the first open change of a station's radios as far as possible, see fnc_addJob. Called again until there is none left.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call acre_sys_station_fnc_runJobs
 *
 * Public: No
 */

params ["_station"];

private _jobs = _station getVariable [QGVAR(jobs), []];
if (_jobs isEqualTo [] || {!alive _station}) exitWith {};

private _players = ([] call CBA_fnc_players) select {[_x] call EFUNC(sys_relay,isPlayerReady)};
if (_players isEqualTo []) exitWith {};
private _player = _players select 0;

if !([_station] call EFUNC(api,areVehicleRacksInitialized)) exitWith {
    if !((_station getVariable [QGVAR(initPlayer), objNull]) in _players) then {
        _station setVariable [QGVAR(initPlayer), _player];
        [_station, LINKFUNC(isReady)] call EFUNC(api,initVehicleRacks);
    };
};

private _job = _jobs select 0;
private _index = _job get "slot";
private _class = _job get "class";
private _slots = _station getVariable QGVAR(slots);
private _racks = _station getVariable [QEGVAR(sys_rack,vehicleRacks), []];
private _hasLeft = !((_job get "player") in _players);

switch (_job get "stage") do {
    case "clear": {
        private _rackId = (_slots select _index) select SLOT_RACK;
        if (_rackId in _racks) exitWith {
            if (_hasLeft) then {
                _job set ["player", _player];
                [QEGVAR(sys_rack,removeVehicleRacks), [_station, _rackId], _player] call CBA_fnc_targetEvent;
            };
        };

        _slots set [_index, ["", "", "", 0]];
        _station setVariable [QGVAR(slots), _slots, true];

        if (_class == "") exitWith {
            _jobs deleteAt 0;
            [_station] call FUNC(updateLook);
            [_station] call FUNC(runJobs);
        };

        _job set ["player", _player];
        _job set ["racks", +_racks];
        _job set ["stage", "rack"];
        [_station, [
            getText (configFile >> QGVAR(radios) >> _class >> "rack"),
            format [localize LSTRING(slot), _index + 1],
            format ["R%1", _index + 1],
            true,
            ["external"],
            [],
            ["", _class] select ((_job get "radio") == ""),
            [],
            []
        ], false, LINKFUNC(isReady)] call EFUNC(api,addRackToVehicle);
    };

    case "rack": {
        private _new = _racks - (_job get "racks");
        if (_new isEqualTo []) exitWith {
            if (_hasLeft) then {
                _job set ["stage", "clear"];
            };
        };

        private _rackId = _new select 0;
        _slots set [_index, [_rackId, _class, "", _job get "channel"]];
        _station setVariable [QGVAR(slots), _slots, true];
        _job set ["stage", "radio"]; // Goes on in fnc_handleMounted

        private _unit = _job get "unit";
        if (!isNull _unit) then {
            [QGVAR(mountRadio), [_rackId, _job get "radio", _unit], _unit] call CBA_fnc_targetEvent;
        };
    };

    case "radio": {
        if ((_job get "radio") == "") then {
            if (_hasLeft) then {
                _job set ["player", objNull];
                _job set ["stage", "clear"];
            };
        } else {
            if !((_job get "unit") in _players) then {
                _job set ["class", ""];
                _job set ["player", objNull];
                _job set ["stage", "clear"];
            };
        };
    };
};
