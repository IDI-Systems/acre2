#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns whether a radio is heard by everyone around it, over the speaker of the object it is in or over its own.
 *
 * Arguments:
 * 0: Radio ID <STRING>
 *
 * Return Value:
 * Plays over a speaker <BOOL>
 *
 * Example:
 * ["ACRE_PRC152_ID_1"] call acre_sys_rack_fnc_isExternalAudio
 *
 * Public: No
 */

params ["_radioId"];

[_radioId] call FUNC(hasSpeaker) || {[_radioId, "isExternalAudio"] call EFUNC(sys_data,dataEvent)}
