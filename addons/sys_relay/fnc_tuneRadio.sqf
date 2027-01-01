#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets the frequency of a radio that is tuned by hand, with its knobs.
 *
 * Arguments:
 * 0: Unique radio ID of an AN/PRC-77 or SEM 70 <STRING>
 * 1: Frequency in MHz <NUMBER>
 *
 * Return Value:
 * The radio has this frequency <BOOL>
 *
 * Example:
 * ["acre_prc77_id_1", 45.05] call acre_sys_relay_fnc_tuneRadio
 *
 * Public: No
 */

params ["_radioId", "_frequency"];

private _isPRC77 = BASECLASS(_radioId) == "ACRE_PRC77";
private _step = [0.025, 0.05] select _isPRC77; // MHz, of the second knob

private _steps = round (_frequency / _step);
private _stepsPerMHz = round (1 / _step);
private _mhz = floor (_steps / _stepsPerMHz);
private _khzKnob = _steps - _mhz * _stepsPerMHz;

if (abs (_steps * _step - _frequency) > FREQUENCY_TOLERANCE || {_mhz < 30} || {_mhz > ([79, 75] select _isPRC77)}) exitWith {false};

if (_isPRC77) then {
    private _band = parseNumber (_mhz >= 53);
    [_radioId, "setState", ["band", _band]] call EFUNC(sys_data,dataEvent);
    [_radioId, "setCurrentChannel", [_mhz - ([30, 53] select _band), _khzKnob]] call EFUNC(sys_data,dataEvent);
} else {
    [_radioId, "setState", ["manualChannelSelection", 1]] call EFUNC(sys_data,dataEvent);
    [_radioId, "setCurrentChannel", [_mhz - 30, _khzKnob]] call EFUNC(sys_data,dataEvent);
};

true
