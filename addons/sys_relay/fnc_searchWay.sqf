#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Searches the best way over the relays for a transmission. Only looks at the relays that are most likely part of it, as every one of
 * them needs a calculation at each end.
 *
 * Arguments:
 * 0: Frequency in MHz <NUMBER>
 * 1: Power in mW <NUMBER>
 * 2: Receiving radio ID <STRING>
 * 3: Transmitting radio ID <STRING>
 * 4: Relays, see fnc_getNodes <ARRAY>
 * 5: IDs of the relays on the last way <ARRAY>
 * 6: Number of relays with the shortest way over them to look at <NUMBER>
 *
 * Return Value:
 * Quality with the loss, IDs of the relays, quality of the weakest section, still waiting for values <ARRAY>
 *
 * Example:
 * [60, 5000, "acre_prc152_id_2", "acre_prc152_id_1", _nodes, [], 3] call acre_sys_relay_fnc_searchWay
 *
 * Public: No
 */

params ["_frequency", "_power", "_rxId", "_txId", "_nodes", "_lastPath", "_width"];

private _txAntennas = [_txId] call FUNC(getAntennas);
private _rxAntennas = [_rxId] call FUNC(getAntennas);
if (_txAntennas isEqualTo [] || {_rxAntennas isEqualTo []}) exitWith {[0, [], 0, false]};

private _maxRelays = round GVAR(maxRelays);
private _txPosition = _txAntennas select 0 select 0;
private _rxPosition = _rxAntennas select 0 select 0;
private _tx = toLowerANSI _txId;
private _rx = toLowerANSI _rxId;

// Distances with the index of the relay
private _excluded = [];
private _toRelays = [];
private _fromRelays = [];
private _overRelays = [];
{
    _x params ["", "", "", "_antenna", "_radios"];

    // A relay doesn't forward to or from its own radios
    if (_tx in _radios || {_rx in _radios}) then {
        _excluded pushBack _forEachIndex;
        continue;
    };

    private _toRelay = _txPosition distance (_antenna select 0);
    private _fromRelay = _rxPosition distance (_antenna select 0);
    if (_toRelay <= SECTION_MAX_DISTANCE) then {
        _toRelays pushBack [_toRelay, _forEachIndex];
    };
    if (_fromRelay <= SECTION_MAX_DISTANCE) then {
        _fromRelays pushBack [_fromRelay, _forEachIndex];
    };
    if (_toRelay max _fromRelay <= SECTION_MAX_DISTANCE) then {
        _overRelays pushBack [_toRelay + _fromRelay, _forEachIndex];
    };
} forEach _nodes;

_overRelays sort true;
private _shortest = (_overRelays select [0, _width]) apply {_x select 1};

// The relays at both ends: the last way first, so its values are the first to arrive
private _firsts = [];
private _lasts = [];
if (_lastPath isNotEqualTo []) then {
    _firsts pushBack (_nodes findIf {(_x select 0) == (_lastPath select 0)});
    _lasts pushBack (_nodes findIf {(_x select 0) == (_lastPath select -1)});
};
_firsts append _shortest;
_lasts append _shortest;
if (_maxRelays > 1) then {
    _toRelays sort true;
    _fromRelays sort true;
    _firsts append ((_toRelays select [0, ENDS_NEAREST]) apply {_x select 1});
    _lasts append ((_fromRelays select [0, ENDS_NEAREST]) apply {_x select 1});
};
_firsts = (_firsts arrayIntersect _firsts) - [-1] - _excluded;
_lasts = (_lasts arrayIntersect _lasts) - [-1] - _excluded;

// Both ends in turns, a way needs one of each
private _entries = _nodes apply {0};
private _exits = _nodes apply {0};
private _pending = false;
for "_i" from 0 to ((count _firsts max count _lasts) - 1) do {
    if (_i < count _firsts) then {
        private _index = _firsts select _i;
        private _quality = [_txId, _txAntennas, _nodes select _index, true, _frequency, _power] call FUNC(getEndQuality);
        _entries set [_index, _quality];
        _pending = _pending || {_quality < 0};
    };
    if (_i < count _lasts) then {
        private _index = _lasts select _i;
        private _quality = [_rxId, _rxAntennas, _nodes select _index, false, _frequency, _power] call FUNC(getEndQuality);
        _exits set [_index, _quality];
        _pending = _pending || {_quality < 0};
    };
};

private _links = [_frequency, _nodes] call FUNC(getLinkQualities);
([_entries, _exits, _links, _maxRelays, GVAR(loss), _excluded] call FUNC(findBestWay)) params ["_quality", "_indices", "_weakest"];

[_quality, _indices apply {_nodes select _x select 0}, _weakest, _pending]
