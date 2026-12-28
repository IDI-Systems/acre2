#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns what a relay can forward right now, one entry per radio or preset channel. The one place that knows the behaviours.
 * With "all" it is the range of the radio, or every frequency for a relay that needs no radio. With "selected" it is the frequency of the
 * channel, and channels that receive and send on different frequencies are left out.
 *
 * Arguments:
 * 0: Relay <HASHMAP>
 * 1: Its radios, see fnc_getRelayRadios <ARRAY>
 *
 * Return Value:
 * Per entry: radio ID ("" if it needs none), transmit power in mW, [lowest, highest] frequency it receives in MHz, frequency it sends on
 * in MHz (0: the one it receives) <ARRAY>
 *
 * Example:
 * [_relay, ["acre_prc117f_id_1"]] call acre_sys_relay_fnc_getRelayChannels
 *
 * Public: No
 */

params ["_relay", "_radios"];

private _selected = GVAR(behaviour) == BEHAVIOUR_SELECTED;

if (_radios isEqualTo []) exitWith {
    if (!isNull (_relay get "rackObject")) exitWith {[]}; // Its radios are missing

    private _power = _relay get "power";
    if (!_selected) exitWith {[["", _power, [0, 1e6], 0]]};

    private _frequencies = [_relay get "preset", _relay get "channels"] call FUNC(getPresetFrequencies);
    _frequencies = _frequencies select {abs ((_x select 0) - (_x select 1)) < FREQUENCY_TOLERANCE};
    _frequencies apply {["", _power, [_x select 0, _x select 0], _x select 1]}
};

private _channels = [];
{
    private _state = [_x] call FUNC(getRadioState);
    if (_state isEqualTo []) then {continue};

    _state params ["_frequencyRX", "_frequencyTX", "_power", "_range"];
    _power = _power * (_relay get "powerFactor");

    if (!_selected && {_range isNotEqualTo []}) then {
        _channels pushBack [_x, _power, _range, 0];
    } else {
        if (abs (_frequencyRX - _frequencyTX) < FREQUENCY_TOLERANCE) then {
            _channels pushBack [_x, _power, [_frequencyRX, _frequencyRX], _frequencyTX];
        };
    };
} forEach _radios;

_channels
