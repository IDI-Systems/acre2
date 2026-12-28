#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the quality between a radio and a relay, over the best antenna of the radio.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 * 1: Its antennas, see fnc_getAntennas <ARRAY>
 * 2: Relay, see fnc_getNodes <ARRAY>
 * 3: From the radio to the relay, otherwise the other way round <BOOL>
 * 4: Frequency in MHz <NUMBER>
 * 5: Power of the radio in mW, a relay sends with its own <NUMBER>
 * 6: A transmission uses it <BOOL> (default: false)
 *
 * Return Value:
 * Quality between 0 and 1, -1 while it is calculated for the first time <NUMBER>
 *
 * Example:
 * ["acre_prc152_id_1", _antennas, _node, true, 60, 5000] call acre_sys_relay_fnc_getEndQuality
 *
 * Public: No
 */

params ["_radioId", "_antennas", "_node", "_toRelay", "_frequency", "_power", ["_inUse", false]];
_node params ["_relayId", "_relayRadio", "_relayPower", "_relayAntenna", "", "_relayFrequency"];

private _best = 0;
private _pending = false;
{
    private _signal = if (_toRelay) then {
        [format [QGVAR(%1_%2_%3), _radioId, _forEachIndex, _relayId], _x, _relayAntenna, _frequency, _power, _inUse] call FUNC(calcSection)
    } else {
        [format [QGVAR(%1_%2_%3), _relayId, _radioId, _forEachIndex], _relayAntenna, _x, _relayFrequency, _relayPower, _inUse] call FUNC(calcSection)
    };

    if (_signal == SIGNAL_PENDING) then {
        _pending = true;
    } else {
        _best = _best max ([_signal, [_radioId, _relayRadio] select _toRelay] call FUNC(getQuality));
    };
} forEach _antennas;

if (_pending && {_best == 0}) exitWith {-1};

_best
