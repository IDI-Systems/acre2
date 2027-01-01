#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the frequencies of preset channels, for a relay without radios. A preset or channel that doesn't exist is left out, with one
 * warning. Each type of radio has its own presets, the first one in PRESET_RADIOS that has this preset counts.
 *
 * Arguments:
 * 0: Preset, "" for the default one <STRING>
 * 1: Channels <ARRAY>
 *
 * Return Value:
 * [frequency it receives, frequency it sends on] in MHz per channel <ARRAY>
 *
 * Example:
 * ["default3", [1, 5]] call acre_sys_relay_fnc_getPresetFrequencies
 *
 * Public: No
 */

params ["_preset", "_channels"];

if (_channels isEqualTo []) exitWith {[]};
if (_preset == "") then {
    _preset = "default";
};

private _presetChannels = [];
{
    private _presetData = [_x, _preset] call EFUNC(sys_data,getPresetData);
    if (!isNil "_presetData") exitWith {
        _presetChannels = HASH_GET(_presetData,"channels");
    };
} forEach PRESET_RADIOS;

private _frequencies = [];
{
    if (_x < 1 || {_x > count _presetChannels}) then {
        if !([_preset, _x] in GVAR(missingChannels)) then {
            GVAR(missingChannels) set [[_preset, _x], true];
            WARNING_2("A relay can't use channel %2 of the preset %1, it doesn't exist",_preset,_x);
        };
        continue;
    };

    private _channel = _presetChannels select (_x - 1);
    private _frequencyTX = _channel getVariable ["frequencyTX", -1];
    _frequencies pushBack [_channel getVariable ["frequencyRX", _frequencyTX], _frequencyTX];
} forEach (_channels apply {round _x});

_frequencies
