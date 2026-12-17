#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out the speech bubbles to draw this frame: one for every unit in the speaker list that speaks
 * a language other than the one the player currently speaks, is in range, on screen and (setting) in sight.
 * - Known language: the language abbreviation.
 * - Unknown language: "?" (or the abbreviation, if the setting allows it).
 * The speaker's voice volume (published by every client with FUNC(publishVoiceScale)) sets:
 * - the range: whisper short, shout long - the icon gets more transparent towards it,
 * - the icon size at the same distance: whisper small, shout big.
 * The icon also gets smaller with the distance in metres, whatever the range.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Icons, far to near <ARRAY>
 * - 0: Distance to the camera <NUMBER>
 * - 1: Index in the speaker list <NUMBER>
 * - 2: drawIcon3D arguments <ARRAY>
 *
 * Example:
 * private _icons = call acre_sys_babel_fnc_getIcons;
 *
 * Public: No
 */

// babel not in use
if (EGVAR(sys_core,languages) isEqualTo []) exitWith {[]};

private _ownLanguage    = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _knownLanguages = ACRE_SPOKEN_LANGUAGES;
private _cameraPos      = positionCameraToWorld [0, 0, 0];
private _cameraPosASL   = AGLToASL _cameraPos;
([] call FUNC(getIconScale)) params ["_scaleW", "_scaleH", "_scaleOffset"];

// [bubble, text] colors - index 0: unknown language, 1: known language
private _colors = [
    [GVAR(colorContrast), GVAR(colorBase)],
    [GVAR(colorBase),     GVAR(colorContrast)]
];

private _icons = [];

{
    private _unit = _x;
    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    if (_languageId == _ownLanguage) then {continue};

    private _pos = _unit modelToWorldVisual ((_unit selectionPosition ["pilot", "Memory"]) vectorAdd [0, 0, GVAR(iconHeight)]);

    // speaker's ACRE voice curve scale (0.1 whisper - 0.7 normal - 1.3 shout)
    private _voiceScale = _unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL];

    // range at the speaker's voice volume - normal volume = range setting
    private _range = GVAR(range) * _voiceScale / VOICE_SCALE_NORMAL;

    private _distance = _pos vectorDistance _cameraPos;
    if (_distance > _range) then {continue};
    if (worldToScreen _pos isEqualTo []) then {continue};

    private _sight = if (GVAR(lineOfSight)) then {[_unit, _cameraPosASL] call FUNC(getSight)} else {1};
    if (_sight <= 0) then {continue};

    // 1 up to the fade start, then down to 0 at the range
    private _fade = linearConversion [_range * ICON_FADE_START, _range, _distance, 1, 0, true];
    private _alpha = GVAR(alphaMax) * _fade * _sight;

    // size by volume: whisper -> ICON_SIZE_WHISPER, normal -> 1, shout -> ICON_SIZE_SHOUT, linear in between
    private _volumeSize = if (_voiceScale < VOICE_SCALE_NORMAL) then {
        linearConversion [VOICE_SCALE_WHISPER, VOICE_SCALE_NORMAL, _voiceScale, ICON_SIZE_WHISPER, 1, true]
    } else {
        linearConversion [VOICE_SCALE_NORMAL, VOICE_SCALE_SHOUT, _voiceScale, 1, ICON_SIZE_SHOUT, true]
    };
    private _distanceSize = (ICON_SIZE_DISTANCE / (_distance max ICON_SIZE_DISTANCE)) ^ ICON_SIZE_FALLOFF;
    private _size = GVAR(iconSize) * ((_volumeSize * _distanceSize) max ICON_SIZE_MIN);

    private _isKnown = _languageId in _knownLanguages;
    private _text  = ["?", [_languageId] call FUNC(getAbbreviation)] select (_isKnown || {GVAR(showUnknownName)});

    (_colors select _isKnown) params ["_bubbleColor", "_textColor"];

    private _color = +_bubbleColor;
    _color set [3, (_color param [3, 1]) * _alpha];

    _textColor = +_textColor;
    _textColor set [3, (_textColor param [3, 1]) * _alpha];

    // the index keeps sort from comparing the arguments
    _icons pushBack [_distance, _forEachIndex, [
        ICON_BUBBLE,
        [_color, _textColor],
        _pos,
        _size * _scaleW,
        _size * _scaleH,
        0,
        _text,
        0,
        GVAR(textSize) * _size,
        ICON_TEXT_FONT,
        "center",
        false,
        0,
        GVAR(textOffsetY) * _size * _scaleOffset
    ]];
} forEach GVAR(speakers);

// far to near, so the nearest speaker's icon is drawn on top
_icons sort false;

_icons
