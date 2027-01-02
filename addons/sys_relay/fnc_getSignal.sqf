#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the better one of the direct signal and the way over relays. Called by acre_sys_signal_fnc_getSignalCore on the receiving
 * client. The loss per relay lowers the quality, not the dBm: otherwise a squelch could cut off a transmission that arrives.
 *
 * Arguments:
 * 0: Arguments of acre_sys_signal_fnc_getSignalCore <ARRAY>
 *   0: Frequency in MHz <NUMBER>
 *   1: Power in mW <NUMBER>
 *   2: Receiving radio ID <STRING>
 *   3: Transmitting radio ID <STRING>
 * 1: Direct signal <ARRAY>
 *   0: Quality between 0 and 1 <NUMBER>
 *   1: Signal in dBm <NUMBER>
 *
 * Return Value:
 * Quality between 0 and 1, signal in dBm <ARRAY>
 *
 * Example:
 * [[60, 5000, "acre_prc152_id_2", "acre_prc152_id_1"], [0, -120]] call acre_sys_relay_fnc_getSignal
 *
 * Public: No
 */

params ["_args", "_direct"];

if (!GVAR(enabled) || {GVAR(relays) isEqualTo []}) exitWith {_direct};

// No relay can be better than that
_direct params ["_directQuality"];
if (_directQuality >= 1 - GVAR(loss)) exitWith {_direct};

_args params ["_frequency", "_power", "_rxId", "_txId"];

private _nodes = [_frequency] call FUNC(getNodes);
if (_nodes isEqualTo []) exitWith {_direct};

([_frequency, _power, _rxId, _txId, _nodes] call FUNC(getWay)) params ["_quality", "_weakest", "_isWaiting"];

if (_quality > _directQuality) exitWith {
    ([_rxId] call FUNC(getSensitivity)) params ["_min", "_max"];
    [_quality, _min + _weakest * (_max - _min)]
};

if (_isWaiting && {_directQuality == 0}) exitWith {[0, SIGNAL_PENDING]};

_direct
