#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns what a relay can do with a radio.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Frequency it receives and frequency it sends on in MHz, power in mW, [lowest, highest] frequency it can forward (empty if its class
 * isn't listed). Empty if the radio is off or doesn't exist <ARRAY>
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

private _frequencyTX = _channel getVariable ["frequencyTX", -1];
private _frequencyRX = _channel getVariable ["frequencyRX", _frequencyTX]; // The SEM 70 has none in its automatic networks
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

[_frequencyRX, _frequencyTX, _power, _range]
