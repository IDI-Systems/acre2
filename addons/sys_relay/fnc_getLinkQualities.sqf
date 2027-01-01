#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the links between relays that forward the same frequency. Kept until a link or a relay changes.
 *
 * Arguments:
 * 0: Frequency in MHz <NUMBER>
 * 1: Relays, see fnc_getNodes <ARRAY>
 *
 * Return Value:
 * Per relay: links from it with contact, each with the index of the other relay and the quality <ARRAY>
 *
 * Example:
 * [60, [60] call acre_sys_relay_fnc_getNodes] call acre_sys_relay_fnc_getLinkQualities
 *
 * Public: No
 */

params ["_frequency", "_nodes"];

if (round GVAR(maxRelays) < 2) exitWith {_nodes apply {[]}};

// Keeps the frequency in fnc_checkLinks
GVAR(linkFrequencies) set [_frequency, diag_tickTime];

private _relays = _nodes apply {[_x select 0, _x select 1]};
(GVAR(linkQualities) getOrDefault [_frequency, [-1, [], []]]) params ["_revision", "_oldRelays", "_links"];
if (_revision == GVAR(linkRevision) && {_relays isEqualTo _oldRelays}) exitWith {_links};

_links = _relays apply {
    private _from = _x select 0;
    private _reached = [];
    {
        _x params ["_to", "_radioId"];
        if (_to != _from) then {
            private _quality = [_from, _to, _frequency, _radioId] call FUNC(getLinkQuality);
            if (_quality > 0) then {
                _reached pushBack [_forEachIndex, _quality];
            };
        };
    } forEach _relays;
    _reached
};
GVAR(linkQualities) set [_frequency, [GVAR(linkRevision), _relays, _links]];

_links
