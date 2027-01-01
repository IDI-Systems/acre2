#include "script_component.hpp"
/*
 * Author: Zorn
 * Returns how far the language of a speaker is shown: the range setting at normal voice volume, scaled by the
 * speaker's voice volume and by the vehicle attenuation between the speaker and the player (a closed vehicle
 * shortens it, the same way it makes the voice quieter). Speakers heard over the intercom are not attenuated.
 * The Zeus interface ignores the attenuation. The attenuation is looked up twice a second per speaker.
 *
 * Arguments:
 * 0: Speaker <OBJECT>
 * 1: Range at normal voice volume in meters <NUMBER>
 * 2: Zeus interface is open <BOOL>
 *
 * Return Value:
 * Range in meters <NUMBER>
 *
 * Example:
 * private _range = [_unit, 30, false] call acre_sys_babel_fnc_getRange;
 *
 * Public: No
 */

params ["_unit", "_baseRange", "_inZeus"];

// speaker's ACRE voice curve scale (0.1 whisper - 0.7 normal - 1.3 shout)
private _range = _baseRange * (_unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL]) / VOICE_SCALE_NORMAL;
if (_inZeus) exitWith {_range};

(_unit getVariable [QGVAR(hearing), [-1, 1]]) params ["_validUntil", "_hearing"];
if (CBA_missionTime > _validUntil) then {
    _hearing = 1;
    if !([_unit] call EFUNC(sys_attenuate,isIntercomAttenuate)) then {
        _hearing = 1 - ([_unit] call EFUNC(sys_attenuate,getUnitAttenuate));
    };
    _unit setVariable [QGVAR(hearing), [CBA_missionTime + HEARING_INTERVAL, _hearing]];
};

_range * _hearing
