#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns whether a radio is in an object whose built-in speaker is on. It replaces the audio output of the radio.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Plays over the speaker of the object <BOOL>
 *
 * Example:
 * ["ACRE_PRC117F_ID_1"] call acre_sys_rack_fnc_hasSpeaker
 *
 * Public: No
 */

params ["_radioId"];

private _object = [_radioId] call EFUNC(sys_radio,getRadioObject);

!isNil "_object" && {_object getVariable [QGVAR(speaker), false]} && {alive _object} && {!([_object] call FUNC(isRelayOnly))}
