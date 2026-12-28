#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the quality of a transmission over the relays. The best way is searched once every WAY_TIME, in between only the sections
 * of that way are kept up to date. When it breaks, a new one is searched right away.
 *
 * Arguments:
 * 0: Frequency in MHz <NUMBER>
 * 1: Power in mW <NUMBER>
 * 2: Receiving radio ID <STRING>
 * 3: Transmitting radio ID <STRING>
 * 4: Relays, see fnc_getNodes <ARRAY>
 *
 * Return Value:
 * Quality with the loss, quality of the weakest section, no way yet but the first values may bring one <ARRAY>
 *
 * Example:
 * [60, 5000, "acre_prc152_id_2", "acre_prc152_id_1", [60] call acre_sys_relay_fnc_getNodes] call acre_sys_relay_fnc_getWay
 *
 * Public: No
 */

params ["_frequency", "_power", "_rxId", "_txId", "_nodes"];

private _time = diag_tickTime;
private _key = format ["%1>%2", _txId, _rxId];
private _signature = [_frequency, _power, GVAR(maxRelays), GVAR(loss), GVAR(behaviour)];

private _way = GVAR(ways) getOrDefault [_key, []];
if ((_way param [1, []]) isNotEqualTo _signature) then {
    _way = [-1e6, _signature, [], false, -1, -1, ENDS_SHORTEST];
};
_way params ["_searched", "", "_path", "_pending", "_pendingSince", "_revision", "_width"];

private _isRecent = _time - _searched < WAY_TIME;

// None a moment ago, and no new value since then that could change this
if (_isRecent && {_path isEqualTo []} && {!_pending || {_revision == GVAR(sectionRevision)}}) exitWith {
    [0, 0, _pending && {_time - _pendingSince < WAY_HOLD_TIME}]
};

// The last way, with current values
private _weakest = 0;
if (_isRecent && {_path isNotEqualTo []}) then {
    private _members = _path apply {
        private _id = _x;
        private _index = _nodes findIf {(_x select 0) == _id};
        if (_index == -1) then {[]} else {_nodes select _index}
    };
    if ([] in _members) exitWith {}; // Removed, switched off or on another frequency

    _weakest = [_txId, [_txId] call FUNC(getAntennas), _members select 0, true, _frequency, _power, true] call FUNC(getEndQuality);
    _weakest = _weakest min ([_rxId, [_rxId] call FUNC(getAntennas), _members select -1, false, _frequency, _power, true] call FUNC(getEndQuality));
    for "_i" from 1 to (count _path - 1) do {
        _weakest = _weakest min ([_path select (_i - 1), _path select _i, _frequency, _members select _i select 1] call FUNC(getLinkQuality));
    };
};
if (_weakest > 0) exitWith {
    [_weakest * (1 - GVAR(loss)) ^ count _path, _weakest, false]
};

([_frequency, _power, _rxId, _txId, _nodes, _path, _width] call FUNC(searchWay)) params ["_quality", "_newPath", "_newWeakest", "_newPending"];

private _isWaiting = _newPending && {_newPath isEqualTo []};
if (_isWaiting) then {
    if (_pendingSince < 0) then {
        _pendingSince = _time;
    };
} else {
    _pendingSince = -1;
};

// Nothing there: look at more relays the next time
if (_newPath isNotEqualTo []) then {
    _width = ENDS_SHORTEST;
} else {
    if (!_newPending) then {
        _width = (_width + ENDS_SHORTEST) min (count _nodes max ENDS_SHORTEST);
    };
};

GVAR(ways) set [_key, [_time, _signature, _newPath, _newPending, _pendingSince, GVAR(sectionRevision), _width]];

[_quality, _newWeakest, _isWaiting && {_time - _pendingSince < WAY_HOLD_TIME}]
