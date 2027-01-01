#include "script_component.hpp"
/*
 * Author: Zorn
 * Whether a position is in view. worldToScreen alone doesn't tell: measured in game, it still returns coordinates for
 * positions far above the top of the screen, e.g. while zoomed in.
 *
 * Arguments:
 * 0: Position <ARRAY> (AGL)
 *
 * Return Value:
 * On the screen <BOOL>
 *
 * Example:
 * [_unit modelToWorldVisual [0, 0, 2]] call acre_sys_babel_fnc_isOnScreen;
 *
 * Public: No
 */

params [["_position", [0, 0, 0], [[]], 3]];

private _screenPos = worldToScreen _position;
if (_screenPos isEqualTo []) exitWith {false};
_screenPos params ["_screenX", "_screenY"];

_screenX >= safeZoneX && {_screenX <= safeZoneX + safeZoneW} && {_screenY >= safeZoneY} && {_screenY <= safeZoneY + safeZoneH}
