#include "script_component.hpp"
/*
 * Author: Zorn
 * Factors that keep the texture and the text of a drawIcon3D icon together on every screen. Measured in game: size and
 * text size follow the interface size, but
 * - the text offset is a share of the screen, x of its width and y of its height, whatever the interface size,
 * - the texture gets smaller with a wider field of view in the player's profile (fovTop, fovLeft), the text doesn't.
 * The camera zoom has no influence.
 *
 * Arguments:
 * 0: Screen, as returned by getResolution <ARRAY> (default: the player's screen)
 *
 * Return Value:
 * Factors <ARRAY>
 * - 0: for the icon width <NUMBER>
 * - 1: for the icon height <NUMBER>
 * - 2: for the text offsets <NUMBER>
 *
 * Example:
 * ([] call acre_sys_babel_fnc_getIconScale) params ["_scaleW", "_scaleH", "_scaleOffset"];
 *
 * Public: No
 */

params [["_resolution", getResolution, [[]]]];
_resolution params ["_width", "_height", "", "", "", "_uiScale", "_fovTop", "_fovLeft"];

[
    _fovLeft * _height / (FOV_DEFAULT * _width),
    _fovTop / FOV_DEFAULT,
    _uiScale
]
