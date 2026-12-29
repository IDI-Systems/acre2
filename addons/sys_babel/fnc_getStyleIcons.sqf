#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out the icons of one style above the heads to draw this frame: one for every unit in the speaker list that
 * speaks a language other than the one the player currently speaks, is in range and on screen.
 * Which styles are shown is up to FUNC(getDisplays), and whether any are to FUNC(getIcons), which calls this.
 * Styles:
 * - speech bubble,
 * - plain text: outlined, without a bubble,
 * - marker: outlined text above a small arrow. For a speaker off screen the engine draws an arrow and the text at the
 *   edge of the screen, except in the Zeus interface.
 * - ACE name tag: outlined text beside the tag's sound wave (or rank icon), in the size of ACE's names and in the tag's
 *   color. While ACE shows no tag, e.g. for other sides, Babel draws ACE's sound wave itself, in its own color and without
 *   a name, see FUNC(getNameTag). The wave is flat once the speaker stopped, until the text disappears. Without ACE or
 *   with the sound waves switched off there, the text is in their place. Voice volume, distance and the size setting
 *   don't change its size, so it matches the tag.
 * - ACE name tag with speech bubble: the same, with the text in a small speech bubble that points at the sound wave.
 * Fainter or hidden while something blocks the view of the speaker (setting: opacity behind walls). That is checked from
 * the camera to the head whatever the viewing direction, so an arrow at the edge looks the same as the marker would.
 * - Known language: the language abbreviation.
 * - Unknown language: "?" (or the abbreviation, if the setting allows it).
 * The speaker's voice volume (published by every client with FUNC(publishVoiceScale)) sets:
 * - the range: whisper short, shout long - the icon gets more transparent towards it,
 * - the icon size at the same distance: whisper small, shout big.
 * The icon also gets smaller with the distance in metres, whatever the range.
 * A closed vehicle between the speaker and the player shortens the range by ACRE's vehicle attenuation, the same way it
 * makes the voice quieter, see FUNC(getRange).
 * With ACE name tags loaded and switched on, the icon (first three styles) rises with the distance as they do, to stay
 * above name and rank. The same if the ACE name tag style is shown together with one of them.
 * Only for speakers the settings for sides and vehicles include, see FUNC(isSpeakerIncluded).
 * None above an unconscious or muted speaker (ACE mutes through ACRE).
 * With the Zeus interface open (seen from the Zeus camera):
 * - range from the Zeus range setting, walls hide the icon or don't count (setting), icon at least as big as a Zeus tag,
 * - speakers of every side, every language named, also those the own unit doesn't know,
 * - no vehicle attenuation, and the setting for vehicles doesn't count,
 * - speakers of the own current language too, if the setting allows it.
 *
 * Arguments:
 * 0: Style <NUMBER>
 * 1: The ACE name tag style is shown too, stay above it <BOOL> (default: false)
 *
 * Return Value:
 * Icons <ARRAY>
 * - 0: Distance to the camera <NUMBER>
 * - 1: Index in the speaker list, 0.25 less for the ACE name tag styles, 0.5 less for a sound wave drawn in addition <NUMBER>
 * - 2: drawIcon3D arguments <ARRAY>
 *
 * Example:
 * private _icons = [1] call acre_sys_babel_fnc_getStyleIcons;
 *
 * Public: No
 */

params [["_style", STYLE_OFF, [0]], ["_isAboveTag", false, [false]]];

private _inZeus = !isNull findDisplay ZEUS_DISPLAY;
private _isTagBubble = _style isEqualTo STYLE_NAMETAG_BUBBLE;
private _isNameTag = _isTagBubble || {_style isEqualTo STYLE_NAMETAG};

private _baseRange   = [NEARBY_RANGE, GVAR(zeusRange)] select _inZeus;
// share of the opacity left behind a wall: 0 hides the icon, 1 makes no difference
private _wallOpacity = [NEARBY_WALL_OPACITY, [0, 1] select GVAR(zeusThroughWalls)] select _inZeus;
private _showOwn     = _inZeus && GVAR(zeusOwnLanguage);
private _nameAll     = _inZeus || GVAR(showUnknownName);

private _ownLanguage    = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _knownLanguages = ACRE_SPOKEN_LANGUAGES;
private _cameraPosASL   = AGLToASL positionCameraToWorld [0, 0, 0];
([] call FUNC(getIconScale)) params ["_scaleW", "_scaleH", "_scaleOffset"];

// look of the style; colors: [icon, text] - index 0: unknown language, 1: known language
private _texture   = ICON_BUBBLE;
private _textScale = 1;
private _font      = ICON_TEXT_FONT;
private _shadow    = 0;
private _colors    = [
    [GVAR(colorContrast), GVAR(colorBase)],
    [GVAR(colorBase),     GVAR(colorContrast)]
];
if !(_style in [STYLE_BUBBLE, STYLE_NAMETAG_BUBBLE]) then {
    _shadow = 2; // outline
    _colors = [
        [GVAR(colorUnknown), GVAR(colorUnknown)],
        [GVAR(colorBase),    GVAR(colorBase)]
    ];
    _texture   = ["", ICON_MARKER] select (_style isEqualTo STYLE_MARKER);
    _textScale = [ICON_TEXT_SCALE_TEXT, ICON_TEXT_SCALE_MARKER] select (_style isEqualTo STYLE_MARKER);
};
if (_style isEqualTo STYLE_NAMETAG) then {
    _textScale = ICON_TEXT_SCALE_NAMETAG;
    _font      = ACE_TAG_FONT;
};
// [texture, width, height, text scale, alignment, text offset x, text offset y], sizes and offsets per icon size unit
private _layout = [_texture, _scaleW, _scaleH, _textScale, "center", 0, [GVAR(textOffsetY), GVAR(nameTagOffsetY)] select (_style isEqualTo STYLE_NAMETAG)];
// the same beside a sound wave or rank icon
private _layoutBeside = if (_isTagBubble) then {
    // the text offset is a share of the screen width, the texture is not
    getResolution params ["_width", "_height"];
    [ICON_BUBBLE_SIDE, ICON_BUBBLE_SIDE_W * _scaleW, ICON_BUBBLE_SIDE_H * _scaleH, ICON_TEXT_SCALE_SIDE, "center", GVAR(tagBubbleOffsetX) * 16 / 9 * _height / _width, GVAR(tagBubbleOffsetY)]
} else {
    // right: the text starts at the right edge of the icon. ACE doesn't adjust its icons to the field of view
    ["", 1, 1, _textScale, "right", GVAR(nameTagOffsetX), GVAR(nameTagOffsetY)]
};
// ACE's sound wave for speakers without a tag: only with ACE loaded and its sound waves on
private _drawWaves = _isNameTag && {(missionNamespace getVariable ["ace_nametags_showSoundWaves", 0]) > 0};
// arrows for speakers off screen
private _sideArrows = !_inZeus && {_style isEqualTo STYLE_MARKER};

// ACE name tags, if loaded and on: the icon stays above them, see ACE_TAG_HEIGHT
private _aceTags     = (missionNamespace getVariable ["ace_nametags_showPlayerNames", 0]) > 0;
// ACE's tag scale: 0.333 (tag size 0) to 1 (tag size 4)
private _aceScale    = ((missionNamespace getVariable ["ace_nametags_tagSize", 2]) + 2) / 6;
private _aceReach    = (missionNamespace getVariable ["ace_nametags_playerNamesViewDistance", 5]) + ACE_TAG_REACH;
private _aceUiFactor = _scaleOffset / ACE_TAG_UI_SCALE * _scaleH;
private _ownSide     = side group acre_player;

private _icons = [];

{
    private _unit = _x;
    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    if (_languageId == _ownLanguage && !_showOwn) then {continue};

    // settings for sides and vehicles - Zeus sees all
    if (!_inZeus && {!([_unit] call FUNC(isSpeakerIncluded))}) then {continue};

    // makes no sound
    if (IS_UNCONSCIOUS(_unit) || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) then {continue};

    private _head = _unit selectionPosition ["pilot", "Memory"];
    private _pos  = _unit modelToWorldVisual (_head vectorAdd [0, 0, GVAR(iconHeight)]);
    private _besideTag = false;
    private _tagColor  = [];
    if (_isNameTag) then {
        ([_unit, _cameraPosASL] call FUNC(getNameTag)) params ["_tagPos", "_isDrawn", "_drawnColor"];
        // zoomed in, the wave can be off screen while the head is not: then low above the head, as the other styles
        if ([_tagPos] call FUNC(isOnScreen)) then {
            _pos       = _tagPos;
            _besideTag = _isDrawn;
            _tagColor  = _drawnColor;
        };
    };

    // speaker's ACRE voice curve scale (0.1 whisper - 0.7 normal - 1.3 shout)
    private _voiceScale = _unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL];

    // range at the speaker's voice volume - normal volume = range setting - shorter through a closed vehicle
    private _range = [_unit, _baseRange, _inZeus] call FUNC(getRange);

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
    // ACE name tag style: always the size of ACE's names
    if (_isNameTag) then {_size = _aceScale};

    // above the ACE name tag - ACE only draws them for the player's own side, unless a mission forces the tag
    private _hasTag = _aceTags && {side group _unit isEqualTo _ownSide || {_unit getVariable ["ace_nametags_forceShowTags", false]}};
    if (!_isNameTag && {_isAboveTag || _hasTag}) then {
        // ACE measures to the feet; no higher than above the farthest tag ACE draws. The style's own ones have no such limit
        private _tagDistance = (getPosASLVisual _unit) vectorDistance _cameraPosASL;
        if (!_isAboveTag) then {_tagDistance = _tagDistance min _aceReach};
        private _rise = ACE_TAG_RISE + (ACE_TAG_GAP * _size + ACE_TAG_GAP_SIZE * _aceScale) * _aceUiFactor;
        private _height = GVAR(iconHeight) max (ACE_TAG_HEIGHT + _rise * _tagDistance);
        private _raisedPos = _unit modelToWorldVisual (_head vectorAdd [0, 0, _height]);
        // zoomed in, the raised position can be off screen while the head is not
        if ([_raisedPos] call FUNC(isOnScreen)) then {_pos = _raisedPos};
    };

    private _isKnown = _languageId in _knownLanguages;
    private _text  = ["?", [_languageId] call FUNC(getAbbreviation)] select (_isKnown || _nameAll);

    (_colors select _isKnown) params ["_iconColor", "_textColor"];
    // on dark bubbles the text has the light color
    private _waveColor = +([_iconColor, _textColor] select (_isTagBubble && !_isKnown));
    _waveColor set [3, (_waveColor param [3, 1]) * _alpha];
    if (_besideTag) then {
        _tagColor = (_tagColor select [0, 3]) + [1];
        if (_isTagBubble && _isKnown) then {_iconColor = _tagColor} else {_textColor = _tagColor};
    };

    private _color = +_iconColor;
    _color set [3, (_color param [3, 1]) * _alpha];

    _textColor = +_textColor;
    _textColor set [3, (_textColor param [3, 1]) * _alpha];

    ([_layout, _layoutBeside] select (_besideTag || _drawWaves)) params ["_iconTexture", "_iconW", "_iconH", "_iconTextScale", "_align", "_offsetX", "_offsetY"];

    // the index keeps sort from comparing the arguments
    _icons pushBack [_distance, _forEachIndex - ([0, 0.25] select _isNameTag), [
        _iconTexture,
        [_color, _textColor],
        _pos,
        _size * _iconW,
        _size * _iconH,
        0,
        _text,
        _shadow,
        GVAR(textSize) * _size * _iconTextScale,
        _font,
        _align,
        _sideArrows,
        _offsetX * _size * _scaleOffset,
        _offsetY * _size * _scaleOffset
    ]];

    if (_drawWaves && !_besideTag) then {
        // speaking: one of ACE's pictures at random, a new one as often as ACE does. The seed keeps it the same in between,
        // and its random can return the upper limit. Stopped: the flat picture
        private _picture = 0;
        if ((_unit getVariable [QGVAR(speakingUntil), 0]) - CBA_missionTime > LINGER_TIME) then {
            private _seed = floor (diag_tickTime / ACE_TAG_WAVE_INTERVAL) + _forEachIndex * ACE_TAG_WAVE_SEED;
            _picture = (floor (_seed random ACE_TAG_WAVES)) min (ACE_TAG_WAVES - 1);
        };
        _icons pushBack [_distance, _forEachIndex - 0.5, [
            format [ACE_TAG_WAVE, _picture],
            _waveColor,
            _pos,
            _size,
            _size,
            0
        ]];
    };
} forEach GVAR(speakers);

_icons
