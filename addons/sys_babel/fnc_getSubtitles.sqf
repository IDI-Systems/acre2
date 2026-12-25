#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out the subtitle lines: one per nearby speaker in a language other than the one the player currently speaks,
 * with the rough direction to them. No distance and no height, and the direction only in steps of 45 degrees.
 * Range by voice volume, side setting, unconscious and muted units and Zeus work as for the icons above the heads, see
 * FUNC(getIcons), but there is no fade with the distance and the speaker doesn't have to be on screen.
 * Fainter behind walls (setting), but never below SUBTITLE_WALL_MIN, or it couldn't be read. Hidden there at 0.
 * Order: nearest speaker at the bottom, sorted when someone starts or stops. While the same people talk, two lines only
 * swap once one speaker has been clearly nearer for a moment. A speaker who doesn't fit waits for a free line.
 *
 * Arguments:
 * 0: Most lines at once <NUMBER> (default: SUBTITLES_MAX)
 *
 * Return Value:
 * Lines, from the bottom up <ARRAY>
 * - 0: Text <STRING>
 * - 1: Language is known to the player <BOOL>
 * - 2: Direction in 45 degree steps, clockwise, 0 is ahead <NUMBER>
 * - 3: Opacity <NUMBER>
 * - 4: Speaker <OBJECT>
 *
 * Example:
 * private _lines = [4] call acre_sys_babel_fnc_getSubtitles;
 *
 * Public: No
 */

params [["_maxLines", SUBTITLES_MAX, [0]]];

private _inZeus = !isNull findDisplay ZEUS_DISPLAY;

// off, babel not in use, or unconscious: unaware of who is talking - unless looking through the Zeus camera
if (
    ([GVAR(speakerHud), GVAR(zeusHud)] select _inZeus) isNotEqualTo HUD_SUBTITLES
    || {EGVAR(sys_core,languages) isEqualTo []}
    || {!_inZeus && {IS_UNCONSCIOUS(acre_player)}}
) exitWith {
    GVAR(subtitleUnits) = [];
    []
};

private _baseRange   = [GVAR(range), GVAR(zeusRange)] select _inZeus;
private _wallOpacity = [GVAR(wallOpacity), [0, 1] select GVAR(zeusThroughWalls)] select _inZeus;
private _showOwn     = _inZeus && GVAR(zeusOwnLanguage);
private _nameAll     = _inZeus || GVAR(showUnknownName);
private _ownLanguage = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _cameraPos   = AGLToASL positionCameraToWorld [0, 0, 0];

// everyone who can be heard, and next to it their distance and the opacity of their line
private _heard     = [];
private _distances = [];
private _opacities = [];
{
    private _unit = _x;
    if (!alive _unit || {(_unit getVariable [QGVAR(speakingUntil), 0]) <= CBA_missionTime}) then {continue};
    if (!_showOwn && {(_unit getVariable [QEGVAR(sys_core,languageId), 0]) isEqualTo _ownLanguage}) then {continue};
    if (!_inZeus && {!([_unit] call FUNC(isSideIncluded))}) then {continue};
    if (IS_UNCONSCIOUS(_unit) || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) then {continue};

    private _distance = eyePos _unit vectorDistance _cameraPos;
    if (_distance > _baseRange * (_unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL]) / VOICE_SCALE_NORMAL) then {continue};

    private _opacity = 1;
    if (_wallOpacity < 1) then {
        private _behindWall = [0, _wallOpacity max SUBTITLE_WALL_MIN] select (_wallOpacity > 0);
        _opacity = linearConversion [0, 1, [_unit, _cameraPos] call FUNC(getSight), _behindWall, 1];
    };
    if (_opacity <= 0) then {continue};

    _heard pushBack _unit;
    _distances pushBack _distance;
    _opacities pushBack _opacity;
} forEach GVAR(speakers);

// who has a line: those who had one keep it, free lines go to the nearest of the others
private _order   = (GVAR(subtitleUnits) select {_x in _heard}) select [0, _maxLines];
private _waiting = (_heard - _order) apply {[_distances select (_heard find _x), _heard find _x]};
_waiting sort true;
private _new = (_waiting select [0, _maxLines - count _order]) apply {_heard select (_x select 1)};

if (_new isNotEqualTo [] || {count _order != count GVAR(subtitleUnits)}) then {
    private _sorted = (_order + _new) apply {[_distances select (_heard find _x), _heard find _x]};
    _sorted sort true;
    _order = _sorted apply {_heard select (_x select 1)};
    GVAR(subtitleSwap) = [];
} else {
    // the same people: swap the first two neighbours in the wrong order, once that has lasted
    private _index = -1;
    for "_i" from 0 to (count _order - 2) do {
        private _lower = _distances select (_heard find (_order select _i));
        private _upper = _distances select (_heard find (_order select (_i + 1)));
        if (_lower > _upper * SUBTITLE_SWAP_FACTOR) exitWith {_index = _i};
    };
    if (_index == -1) then {
        GVAR(subtitleSwap) = [];
    } else {
        private _pair = _order select [_index, 2];
        GVAR(subtitleSwap) params [["_swapPair", []], ["_since", 0]];
        if (_swapPair isNotEqualTo _pair) then {
            GVAR(subtitleSwap) = [_pair, diag_tickTime];
        } else {
            if (diag_tickTime - _since >= SUBTITLE_SWAP_TIME) then {
                _order set [_index, _pair select 1];
                _order set [_index + 1, _pair select 0];
                GVAR(subtitleSwap) = [];
            };
        };
    };
};
GVAR(subtitleUnits) = _order;

// where the camera looks, on the map. Straight down (Zeus): the top of the screen counts as ahead
private _ahead = (AGLToASL positionCameraToWorld [0, 0, 1]) vectorDiff _cameraPos;
if (vectorMagnitude [_ahead select 0, _ahead select 1, 0] < 0.1) then {
    _ahead = (AGLToASL positionCameraToWorld [0, 1, 0]) vectorDiff _cameraPos;
};
private _heading = (_ahead select 0) atan2 (_ahead select 1);

_order apply {
    private _unit = _x;
    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    private _isKnown = _languageId in ACRE_SPOKEN_LANGUAGES;

    private _text = LLSTRING(subtitle_unknown);
    if (_isKnown || _nameAll) then {
        _text = (EGVAR(sys_core,languages) param [_languageId, ["", "?"]]) select 1;
    };
    private _voiceScale = _unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL];
    if (_voiceScale < SUBTITLE_WHISPER) then {_text = format [LLSTRING(subtitle_whisper), _text]};
    if (_voiceScale > SUBTITLE_SHOUT) then {_text = format [LLSTRING(subtitle_shout), _text]};

    // the last direction stays until the speaker is clearly in the next one, so the arrow doesn't jump at the border
    private _offset = eyePos _unit vectorDiff _cameraPos;
    private _bearing = ((_offset select 0) atan2 (_offset select 1)) - _heading; // -360 to 360
    private _direction = _unit getVariable [QGVAR(subtitleDirection), -1];
    private _deviation = abs (((_bearing - _direction * SUBTITLE_STEP + 900) % 360) - 180);
    if (_direction < 0 || {_deviation > SUBTITLE_STEP / 2 + SUBTITLE_HYSTERESIS}) then {
        _direction = round (((_bearing + 360) % 360) / SUBTITLE_STEP) % (360 / SUBTITLE_STEP);
        _unit setVariable [QGVAR(subtitleDirection), _direction];
    };

    [_text, _isKnown, _direction, _opacities select (_heard find _unit), _unit]
}
