#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns how well a radio receives a signal, the same way as acre_sys_signal_fnc_handleSignalReturn.
 *
 * Arguments:
 * 0: Signal in dBm <NUMBER>
 * 1: Receiving radio ID, "" for a relay without a radio <STRING>
 *
 * Return Value:
 * Quality between 0 and 1 <NUMBER>
 *
 * Example:
 * [-80, "acre_prc152_id_1"] call acre_sys_relay_fnc_getQuality
 *
 * Public: No
 */

params ["_signal", "_radioId"];

if (_signal < SIGNAL_MIN_VALID) exitWith {0};

([_radioId] call FUNC(getSensitivity)) params ["_min", "_max"];

((_signal - _min) / (_max - _min)) max 0 min 1
