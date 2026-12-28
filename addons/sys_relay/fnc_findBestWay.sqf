#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Finds the best way over one or more relays, only with the given values. The quality of a way is that of its weakest section, less
 * the loss for every relay. Each round adds one relay to the ways of the last one. A longer way to a relay is only kept when its
 * weakest section is better than that of every shorter one, so a way never comes back to a relay. With equal quality the shorter way wins.
 *
 * Arguments:
 * 0: Quality from the transmitter to each relay, below 0 if unknown <ARRAY>
 * 1: Quality from each relay to the receiver, below 0 if unknown <ARRAY>
 * 2: Links between the relays, see fnc_getLinkQualities <ARRAY>
 * 3: Most relays on a way <NUMBER>
 * 4: Loss per relay between 0 and 1 <NUMBER>
 * 5: Indices of relays that can't be used <ARRAY> (default: [])
 *
 * Return Value:
 * Quality with the loss, indices of the relays from the transmitter to the receiver, quality of the weakest section <ARRAY>
 *
 * Example:
 * [[0.8, 0], [0, 0.6], [[[1, 0.9]], [[0, 0.9]]], 3, 0.15] call acre_sys_relay_fnc_findBestWay // [0.4335, [0, 1], 0.6]
 *
 * Public: No
 */

params ["_entries", "_exits", "_links", "_maxRelays", "_loss", ["_excluded", []]];

// Best way of this round to each relay: weakest section, indices
private _ways = [];
{
    _ways pushBack [[_x max 0, 0] select (_forEachIndex in _excluded), [_forEachIndex]];
} forEach _entries;

// Weakest section of the best way to each relay so far
private _reached = _ways apply {_x select 0};
{
    _reached set [_x, 1];
} forEach _excluded;

private _best = [0, [], 0];

for "_round" from 1 to _maxRelays do {
    private _factor = (1 - _loss) ^ _round;
    {
        _x params ["_quality", "_indices"];
        private _weakest = _quality min (_exits select _forEachIndex);
        if (_weakest * _factor > _best select 0) then {
            _best = [_weakest * _factor, _indices, _weakest];
        };
    } forEach _ways;

    if (_round == _maxRelays) exitWith {};

    _factor = _factor * (1 - _loss);
    private _next = _ways apply {[0, []]};
    private _isBetter = false;
    {
        _x params ["_quality", "_indices"];
        if (_quality * _factor > _best select 0) then { // Otherwise no way over this relay can be better any more
            {
                _x params ["_to", "_linkQuality"];
                private _weakest = _quality min _linkQuality;
                if (_weakest > _reached select _to) then {
                    _reached set [_to, _weakest];
                    _next set [_to, [_weakest, _indices + [_to]]];
                    _isBetter = true;
                };
            } forEach (_links select _forEachIndex);
        };
    } forEach _ways;

    if (!_isBetter) exitWith {};
    _ways = _next;
};

_best
