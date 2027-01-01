#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Asks the extension for the signal between two antennas, with the signal model ACRE2 uses.
 *
 * Arguments:
 * 0: ID for the extension <STRING>
 * 1: Transmitting antenna [position ASL, direction, class] <ARRAY>
 * 2: Receiving antenna [position ASL, direction, class] <ARRAY>
 * 3: Frequency in MHz <NUMBER>
 * 4: Power in mW <NUMBER>
 * 5: Function called with [arguments, result of the extension] <CODE>
 * 6: Arguments for it <ANY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["test", _from, _to, 60, 5000, {systemChat str _this}, []] call acre_sys_relay_fnc_requestSignal
 *
 * Public: No
 */

params ["_id", "_from", "_to", "_frequency", "_power", "_callback", "_args"];
_from params ["_fromPosition", "_fromDirection", "_fromAntenna"];
_to params ["_toPosition", "_toDirection", "_toAntenna"];

[
    "process_signal",
    [
        EGVAR(sys_signal,signalModel),
        _id,
        _fromPosition,
        _fromDirection,
        _fromAntenna,
        _toPosition,
        _toDirection,
        _toAntenna,
        _frequency,
        _power,
        EGVAR(sys_signal,terrainScaling),
        diag_tickTime,
        ACRE_SIGNAL_DEBUGGING,
        EGVAR(sys_signal,omnidirectionalRadios)
    ],
    2,
    _callback,
    _args
] call EFUNC(sys_core,callExt);
