#include "script_component.hpp"
/*
 * Author: Zorn
 * Publishes the own ACRE voice volume on the own unit, so other clients can fade the icon by it.
 * ACRE sends the volume with its speaking event, but its SQF side drops it - this fills that gap.
 * Only sends when the value changed (or the unit changed, e.g. after respawn).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [{call acre_sys_babel_fnc_publishVoiceScale}, 1] call CBA_fnc_addPerFrameHandler;
 *
 * Public: No
 */

private _unit = acre_player;
if (isNull _unit) exitWith {};

private _scale = EGVAR(api,selectableCurveScale);

if (_scale != (_unit getVariable [QGVAR(voiceScale), -1])) then {
    _unit setVariable [QGVAR(voiceScale), _scale, true];
};
