#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the sensitivity of a radio, kept per kind of radio.
 *
 * Arguments:
 * 0: Radio ID, "" for a relay without a radio <STRING>
 *
 * Return Value:
 * Weakest signal it receives and signal it receives perfectly in dBm <ARRAY>
 *
 * Example:
 * ["acre_prc152_id_1"] call acre_sys_relay_fnc_getSensitivity
 *
 * Public: No
 */

params ["_radioId"];

if (_radioId == "") exitWith {DEFAULT_SENSITIVITY};

private _baseClass = BASECLASS(_radioId);
GVAR(sensitivities) getOrDefaultCall [_baseClass, {
    private _config = configFile >> "CfgAcreComponents" >> _baseClass;
    [getNumber (_config >> "sensitivityMin"), getNumber (_config >> "sensitivityMax")]
}, true]
