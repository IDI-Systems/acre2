#include "script_component.hpp"
/*
 * Author: Zorn
 * Where ACE draws the sound wave of a speaker's name tag, or would draw it, and whether it does so right now.
 * For the ACE name tag styles, see FUNC(getStyleIcons): the language goes beside the wave. If ACE draws none, Babel does.
 * ACE shows tags by its own rules (settings, side, distance, line of sight, key). Instead of repeating them, this looks
 * at what ACE drew last: it keeps the drawIcon3D arguments on the unit, with the time from which on they are renewed.
 * Without ACE, or if ACE stops keeping them, no tag counts as visible.
 *
 * Arguments:
 * 0: Speaking unit <OBJECT>
 * 1: Camera position <ARRAY> (ASL)
 *
 * Return Value:
 * 0: Position of the sound wave <ARRAY> (AGL)
 * 1: ACE draws a sound wave or rank icon there <BOOL>
 * 2: Color of the tag, only if it does <ARRAY>
 *
 * Example:
 * [_unit, AGLToASL positionCameraToWorld [0, 0, 0]] call acre_sys_babel_fnc_getNameTag;
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_cameraPos", [0, 0, 0], [[]], 3]];

// ACE measures from the camera to the feet, but from the player for the tag under the cursor
private _onlyCursor = (missionNamespace getVariable ["ace_nametags_showPlayerNames", 0]) in [2, 4]
    && {(missionNamespace getVariable ["ace_nametags_showSoundWaves", 0]) != 2};
private _distance = if (_onlyCursor) then {
    acre_player distance _unit
} else {
    (getPosASLVisual _unit) vectorDistance _cameraPos
};
private _head = _unit selectionPosition ["pilot", "Memory"];
private _pos  = _unit modelToWorldVisual (_head vectorAdd [0, 0, ACE_TAG_HEIGHT + ACE_TAG_RISE * _distance]);

// [renewed from this time on, drawIcon3D arguments, ...]
private _lastDrawn = _unit getVariable ["ace_nametags_drawParameters", []];
private _renewedAt = _lastDrawn param [0, -1];
private _arguments = _lastDrawn param [1, []];
private _icon      = _arguments param [0, ""];
private _color     = _arguments param [1, []];

// while ACE draws, it renews them in the next frame: more than a frame late means that it stopped
private _isDrawn = _icon isNotEqualTo ""
    && {_renewedAt + diag_deltaTime + ACE_TAG_TIMEOUT > diag_tickTime}
    && {(_color param [3, 0]) >= ACE_TAG_MIN_OPACITY};

[_pos, _isDrawn, _color]
