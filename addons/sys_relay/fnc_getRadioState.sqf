#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns what a relay can do with a radio.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Frequency in MHz, power in mW and [lowest, highest] frequency it can forward, empty if the radio is off or doesn't exist <ARRAY>
 *
 * Example:
 * ["acre_prc117f_id_1"] call acre_sys_relay_fnc_getRadioState
 *
 * Public: No
 */

params ["_radioId"];

if (([_radioId, "getOnOffState"] call EFUNC(sys_data,dataEvent)) isNotEqualTo 1) exitWith {[]};

private _channel = [_radioId, "getCurrentChannelData"] call EFUNC(sys_data,dataEvent);
if (isNil "_channel") exitWith {[]};

private _frequency = _channel getVariable ["frequencyTX", -1];
private _power = _channel getVariable ["power", 0];

private _baseClass = BASECLASS(_radioId);
private _range = GVAR(radioRanges) getOrDefaultCall [_baseClass, {
    private _config = configFile >> QGVAR(radios) >> _baseClass;
    if (isClass _config) then {
        [getNumber (_config >> "frequencyMin"), getNumber (_config >> "frequencyMax")]
    } else {
        []
    }
}, true];
if (_range isEqualTo []) then {
    _range = [_frequency, _frequency];
};

[_frequency, _power, _range]
