#include "script_component.hpp"
/*
 * Author: Zorn
 * How visible a speaker is, for the line of sight setting: 1 in sight, 0 behind something, in between while fading.
 * Casts a line from the camera to the speaker's eyes, like ACE's nametags, but only every SIGHT_INTERVAL seconds
 * per speaker. The result is kept on the unit and fades over SIGHT_FADE_TIME, so icons don't blink at corners.
 * People don't block the view, and neither do the vehicles the player and the speaker sit in.
 * Call it every frame while the speaker's icon could be shown.
 *
 * Arguments:
 * 0: Speaking unit <OBJECT>
 * 1: Camera position <ARRAY> (ASL)
 *
 * Return Value:
 * Visibility, 0 to 1 <NUMBER>
 *
 * Example:
 * [_unit, AGLToASL positionCameraToWorld [0, 0, 0]] call acre_sys_babel_fnc_getSight;
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_cameraPos", [0, 0, 0], [[]], 3]];

// real time: mission time stands still while the game is busy
private _now = diag_tickTime;
(_unit getVariable [QGVAR(sight), [0, false, 0, 0]]) params ["_nextCheck", "_inSight", "_fade", "_lastCall"];

// first call for this speaker, or the icon was not up lately (out of range, off screen): no fade from an old state
private _isFresh = _now - _lastCall > 1;

if (_isFresh || {_now >= _nextCheck}) then {
    private _player = acre_player;
    private _ignore = [_player, vehicle _player, _unit, vehicle _unit];

    _inSight = (lineIntersectsSurfaces [_cameraPos, eyePos _unit, vehicle _player, vehicle _unit, true, 10]) findIf {
        _x params ["", "", "_object", "_parent"];
        !(_object in _ignore) && {!(_parent in _ignore)} && {!(_object isKindOf "CAManBase")} && {!(_parent isKindOf "CAManBase")}
    } == -1;
    _nextCheck = _now + SIGHT_INTERVAL;
};

private _target = [0, 1] select _inSight;
if (_isFresh) then {
    _fade = _target;
} else {
    private _step = (_now - _lastCall) / SIGHT_FADE_TIME;
    _fade = (_fade + ((_target - _fade) max -_step min _step)) max 0 min 1;
};

_unit setVariable [QGVAR(sight), [_nextCheck, _inSight, _fade, _now]];

_fade
