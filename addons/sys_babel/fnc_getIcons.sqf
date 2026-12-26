#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out the icons above the heads to draw this frame: one for every unit in the speaker list that speaks
 * a language other than the one the player currently speaks, is in range and on screen. None if the style is "off".
 * Styles, a setting for normal play and one for the Zeus interface:
 * - speech bubble,
 * - plain text: outlined, without a bubble,
 * - marker: outlined text above a small arrow. For a speaker off screen the engine draws an arrow and the text at the
 *   edge of the screen, except in the Zeus interface.
 * Fainter or hidden while something blocks the view of the speaker (setting: opacity behind walls). That is checked from
 * the camera to the head whatever the viewing direction, so an arrow at the edge looks the same as the marker would.
 * - Known language: the language abbreviation.
 * - Unknown language: "?" (or the abbreviation, if the setting allows it).
 * The speaker's voice volume (published by every client with FUNC(publishVoiceScale)) sets:
 * - the range: whisper short, shout long - the icon gets more transparent towards it,
 * - the icon size at the same distance: whisper small, shout big.
 * The icon also gets smaller with the distance in metres, whatever the range.
 * Only for speakers of the sides in the side setting, see FUNC(isSideIncluded).
 * No icons while the player is unconscious, and none above an unconscious or muted speaker (ACE mutes through ACRE).
 * With the Zeus interface open (seen from the Zeus camera, also while the own unit is unconscious):
 * - range from the Zeus range setting, walls hide the icon or don't count (setting), icon at least as big as a Zeus tag,
 * - speakers of every side, every language named, also those the own unit doesn't know,
 * - speakers of the own current language too, if the setting allows it.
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

private _inZeus = !isNull findDisplay ZEUS_DISPLAY;
private _style  = [GVAR(speakerIcon), GVAR(zeusIcon)] select _inZeus;
if (_style isEqualTo STYLE_OFF) exitWith {[]};

// unconscious: unaware of who is talking - unless looking through the Zeus camera
if (!_inZeus && {IS_UNCONSCIOUS(acre_player)}) exitWith {[]};

private _baseRange   = [GVAR(range), GVAR(zeusRange)] select _inZeus;
// share of the opacity left behind a wall: 0 hides the icon, 1 makes no difference
private _wallOpacity = [GVAR(wallOpacity), [0, 1] select GVAR(zeusThroughWalls)] select _inZeus;
private _showOwn     = _inZeus && GVAR(zeusOwnLanguage);
private _nameAll     = _inZeus || GVAR(showUnknownName);

private _ownLanguage    = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _knownLanguages = ACRE_SPOKEN_LANGUAGES;
private _cameraPosASL   = AGLToASL positionCameraToWorld [0, 0, 0];
([] call FUNC(getIconScale)) params ["_scaleW", "_scaleH", "_scaleOffset"];

// look of the style; colors: [icon, text] - index 0: unknown language, 1: known language
private _texture   = ICON_BUBBLE;
private _textScale = 1;
private _shadow    = 0;
private _colors    = [
    [GVAR(colorContrast), GVAR(colorBase)],
    [GVAR(colorBase),     GVAR(colorContrast)]
];
if (_style isNotEqualTo STYLE_BUBBLE) then {
    _shadow = 2; // outline
    _colors = [
        [GVAR(colorUnknown), GVAR(colorUnknown)],
        [GVAR(colorBase),    GVAR(colorBase)]
    ];
    _texture   = ["", ICON_MARKER] select (_style isEqualTo STYLE_MARKER);
    _textScale = [ICON_TEXT_SCALE_TEXT, ICON_TEXT_SCALE_MARKER] select (_style isEqualTo STYLE_MARKER);
};
// arrows for speakers off screen
private _sideArrows = !_inZeus && {_style isEqualTo STYLE_MARKER};

private _icons = [];

{
    private _unit = _x;
    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    if (_languageId == _ownLanguage && !_showOwn) then {continue};

    // sides the player wants to see - Zeus sees all
    if (!_inZeus && {!([_unit] call FUNC(isSideIncluded))}) then {continue};

    // makes no sound
    if (IS_UNCONSCIOUS(_unit) || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) then {continue};

    private _pos = _unit modelToWorldVisual ((_unit selectionPosition ["pilot", "Memory"]) vectorAdd [0, 0, GVAR(iconHeight)]);

    // speaker's ACRE voice curve scale (0.1 whisper - 0.7 normal - 1.3 shout)
    private _voiceScale = _unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL];

    // range at the speaker's voice volume - normal volume = range setting
    private _range = _baseRange * _voiceScale / VOICE_SCALE_NORMAL;

    // above sea level: heights above the ground differ on a slope
    private _distance = (AGLToASL _pos) vectorDistance _cameraPosASL;
    if (_distance > _range) then {continue};
    if (!_sideArrows && {worldToScreen _pos isEqualTo []}) then {continue};

    private _sight = 1;
    if (_wallOpacity < 1) then {
        _sight = linearConversion [0, 1, [_unit, _cameraPosASL] call FUNC(getSight), _wallOpacity, 1];
    };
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
    // Zeus: at least as big as a language tag at that distance, which would otherwise cover it
    if (_inZeus) then {_size = _size max ZEUS_TAG_SIZE(_distance)};

    private _isKnown = _languageId in _knownLanguages;
    private _text  = ["?", [_languageId] call FUNC(getAbbreviation)] select (_isKnown || _nameAll);

    (_colors select _isKnown) params ["_iconColor", "_textColor"];

    private _color = +_iconColor;
    _color set [3, (_color param [3, 1]) * _alpha];

    _textColor = +_textColor;
    _textColor set [3, (_textColor param [3, 1]) * _alpha];

    // the index keeps sort from comparing the arguments
    _icons pushBack [_distance, _forEachIndex, [
        _texture,
        [_color, _textColor],
        _pos,
        _size * _scaleW,
        _size * _scaleH,
        0,
        _text,
        _shadow,
        GVAR(textSize) * _size * _textScale,
        ICON_TEXT_FONT,
        "center",
        _sideArrows,
        0,
        GVAR(textOffsetY) * _size * _scaleOffset
    ]];
} forEach GVAR(speakers);

// far to near, so the nearest speaker's icon is drawn on top
_icons sort false;

_icons
