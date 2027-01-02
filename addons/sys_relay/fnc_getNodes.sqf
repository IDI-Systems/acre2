#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the relays that receive a frequency and forward it. Kept for NODES_TIME, as long as no relay is added, removed or changed
 * and the behaviour stays the same.
 *
 * Arguments:
 * 0: Frequency in MHz <NUMBER>
 *
 * Return Value:
 * Per relay: ID, radio it forwards over, power in mW, antenna [position ASL, direction, class], all its radios, frequency it sends on <ARRAY>
 *
 * Example:
 * [60] call acre_sys_relay_fnc_getNodes
 *
 * Public: No
 */

params ["_frequency"];

(GVAR(nodes) getOrDefault [_frequency, [-1e6, [], [], ""]]) params ["_time", "_relays", "_nodes", "_behaviour"];
if (diag_tickTime - _time < NODES_TIME && {_relays isEqualRef GVAR(relays)} && {_behaviour == GVAR(behaviour)}) exitWith {_nodes};

_nodes = [];
{
    private _radios = [_x] call FUNC(getRelayRadios);
    private _forward = [_x, _radios, _frequency] call FUNC(getForwardRadio);
    if (_forward isEqualTo []) then {continue};

    _forward params ["_radio", "_power", "_frequencyTX"];
    private _object = _x get "object";
    private _antennaObject = _x get "antennaObject";
    if (!isNull _antennaObject) then {
        _object = _antennaObject;
    };
    private _antenna = [(getPosASL _object) vectorAdd [0, 0, _x get "height"], vectorDir _object, _x get "antenna"];

    _nodes pushBack [_x get "id", _radio, _power, _antenna, _radios, _frequencyTX];
} forEach GVAR(relays);

GVAR(nodes) set [_frequency, [diag_tickTime, GVAR(relays), _nodes, GVAR(behaviour)]];

_nodes
