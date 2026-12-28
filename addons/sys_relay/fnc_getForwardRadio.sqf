#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the radio a relay forwards a frequency over. The one place that decides whether it does.
 * A relay without a radio and without racks forwards every frequency with the behaviour "all" and none with "selected".
 *
 * Arguments:
 * 0: Relay <HASHMAP>
 * 1: Its radios, see fnc_getRelayRadios <ARRAY>
 * 2: Frequency in MHz <NUMBER>
 *
 * Return Value:
 * Radio ID ("" if it needs none) and transmit power in mW, empty if the relay doesn't forward this <ARRAY>
 *
 * Example:
 * [_relay, ["acre_prc117f_id_1"], 60] call acre_sys_relay_fnc_getForwardRadio
 *
 * Public: No
 */

params ["_relay", "_radios", "_frequency"];

if (!(_relay get "active") || {!alive (_relay get "object")}) exitWith {[]};

private _selected = GVAR(behaviour) == BEHAVIOUR_SELECTED;

if (_radios isEqualTo []) exitWith {
    if (_selected || {!isNull (_relay get "rackObject")}) then {[]} else {["", _relay get "power"]}
};

private _forward = [];
{
    private _state = [_x] call FUNC(getRadioState);
    if (_state isEqualTo []) then {continue};

    _state params ["_radioFrequency", "_power", "_range"];
    if (_selected) then {
        _range = [_radioFrequency, _radioFrequency];
    };

    if (_frequency > (_range select 0) - FREQUENCY_TOLERANCE && {_frequency < (_range select 1) + FREQUENCY_TOLERANCE}) exitWith {
        _forward = [_x, _power * (_relay get "powerFactor")];
    };
} forEach _radios;

_forward
