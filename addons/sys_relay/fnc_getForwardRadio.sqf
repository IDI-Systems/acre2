#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the radio a relay forwards a frequency over.
 *
 * Arguments:
 * 0: Relay <HASHMAP>
 * 1: Its radios, see fnc_getRelayRadios <ARRAY>
 * 2: Frequency it receives in MHz <NUMBER>
 *
 * Return Value:
 * Radio ID ("" if it needs none), transmit power in mW and frequency it sends on in MHz, empty if the relay doesn't forward this <ARRAY>
 *
 * Example:
 * [_relay, ["acre_prc117f_id_1"], 60] call acre_sys_relay_fnc_getForwardRadio
 *
 * Public: No
 */

params ["_relay", "_radios", "_frequency"];

if (!(_relay get "active") || {!alive (_relay get "object")}) exitWith {[]};

private _forward = [];
{
    _x params ["_radio", "_power", "_range", "_frequencyTX"];
    _range params ["_lowest", "_highest"];

    if (_frequency > _lowest - FREQUENCY_TOLERANCE && {_frequency < _highest + FREQUENCY_TOLERANCE}) exitWith {
        _forward = [_radio, _power, [_frequencyTX, _frequency] select (_frequencyTX == 0)];
    };
} forEach ([_relay, _radios] call FUNC(getRelayChannels));

_forward
