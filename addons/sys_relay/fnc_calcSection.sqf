#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the signal of a section, the path between a radio and a relay. Asks the extension for a new value when an end has moved or
 * the last one is old, one request at a time. Until the answer is there, the last value counts.
 *
 * Arguments:
 * 0: Section ID <STRING>
 * 1: Transmitting antenna [position ASL, direction, class] <ARRAY>
 * 2: Receiving antenna [position ASL, direction, class] <ARRAY>
 * 3: Frequency in MHz <NUMBER>
 * 4: Power in mW <NUMBER>
 * 5: A transmission uses it, so it is kept more up to date <BOOL> (default: false)
 *
 * Return Value:
 * Signal in dBm, SIGNAL_PENDING until there is a first value <NUMBER>
 *
 * Example:
 * ["test", _from, _to, 60, 5000] call acre_sys_relay_fnc_calcSection
 *
 * Public: No
 */

params ["_id", "_from", "_to", "_frequency", "_power", ["_inUse", false]];

if ((_from select 0) distance (_to select 0) > SECTION_MAX_DISTANCE) exitWith {SIGNAL_NONE};

private _time = diag_tickTime;
private _signature = [_frequency, _power, _from select 2, _to select 2, SIGNAL_SETTINGS];

private _section = GVAR(sections) getOrDefaultCall [_id, {[SIGNAL_PENDING, -1e6, false, -1e6, [], _from, _to]}, true];
_section params ["_signal", "_requested", "_waiting", "_received", "_oldSignature", "_oldFrom", "_oldTo"];

private _sameSignature = _signature isEqualTo _oldSignature;
private _moved = ((_oldFrom select 0) distance (_from select 0)) max ((_oldTo select 0) distance (_to select 0));

private _isDue = !_sameSignature || {
    _time - _received > SECTION_REFRESH
} || {
    _moved > ([SECTION_MOVED_SEARCH, SECTION_MOVED] select _inUse)
} || {
    _inUse && {((_oldFrom select 1) vectorCos (_from select 1)) min ((_oldTo select 1) vectorCos (_to select 1)) < SECTION_TURNED}
};

if (_isDue && {_time - _requested > ([SECTION_INTERVAL, SECTION_TIMEOUT] select _waiting)}) then {
    _section set [1, _time];
    _section set [2, true];
    [_id, _from, _to, _frequency, _power, LINKFUNC(handleSectionReturn), [_id, _signature, _from, _to]] call FUNC(requestSignal);
};

if (!_sameSignature || {_moved > SECTION_MAX_MOVE} || {_time - _received > SECTION_MAX_AGE}) exitWith {SIGNAL_PENDING};

_signal
