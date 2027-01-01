#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out the subtitle lines: one per nearby speaker in a language other than the one the player currently speaks,
 * with the rough direction to them: roughly where a voice comes from, but nothing to pinpoint it with. No distance and no
 * height, the direction only in steps of 45 degrees, and nothing that tells who is nearer or in plain view.
 * Range by voice volume and vehicle attenuation, the settings for sides, vehicles and players with several languages,
 * unconscious and muted units and Zeus work as for the icons above the heads, see FUNC(getStyleIcons), but there is no fade
 * with the distance and the speaker doesn't have to be on screen.
 * Walls make no difference, except that the line is hidden behind them if the opacity there is set to 0.
 * Order: who started first is at the bottom, new lines go on top. If there are too many speakers the nearest get the
 * free lines, and a line that is up stays until its speaker stops.
 *
 * Arguments:
 * 0: Most lines at once <NUMBER> (default: SUBTITLES_MAX)
 *
 * Return Value:
 * Lines, from the bottom up <ARRAY>
 * - 0: Text <STRING>
 * - 1: Language is known to the player <BOOL>
 * - 2: Direction in 45 degree steps, clockwise, 0 is ahead, -1 if the setting has the subtitles without arrows <NUMBER>
 * - 3: Speaker <OBJECT>
 *
 * Example:
 * private _lines = [4] call acre_sys_babel_fnc_getSubtitles;
 *
 * Public: No
 */

params [["_maxLines", SUBTITLES_MAX, [0]]];

private _inZeus = !isNull findDisplay ZEUS_DISPLAY;
private _mode = (call FUNC(getDisplays)) select 2;

// off, babel not in use, or unconscious: unaware of who is talking - unless looking through the Zeus camera
if (
    _mode isEqualTo SUBTITLES_OFF
    || {EGVAR(sys_core,languages) isEqualTo []}
    || {!_inZeus && {IS_UNCONSCIOUS(acre_player)}}
    || {!_inZeus && {GVAR(onlyMultilingual)} && {count ACRE_SPOKEN_LANGUAGES < 2}}
) exitWith {
    GVAR(subtitleUnits) = [];
    []
};

private _baseRange   = [NEARBY_RANGE, GVAR(zeusRange)] select _inZeus;
private _wallsHide   = [NEARBY_WALL_OPACITY <= 0, !GVAR(zeusThroughWalls)] select _inZeus;
private _showOwn     = _inZeus && GVAR(zeusOwnLanguage);
private _nameAll     = _inZeus || GVAR(showUnknownName);
private _ownLanguage = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _cameraPos   = AGLToASL positionCameraToWorld [0, 0, 0];

// directions are from the head, where the player hears from: in third person the camera is behind it
private _listenerPos = [eyePos acre_player, _cameraPos] select (_inZeus || ACRE_IS_SPECTATOR);

// everyone who can be heard, first the one who started first, and next to it their distance
private _heard     = [];
private _distances = [];
{
    private _unit = _x;
    if (!alive _unit || {(_unit getVariable [QGVAR(speakingUntil), 0]) <= CBA_missionTime}) then {continue};
    if (!_showOwn && {(_unit getVariable [QEGVAR(sys_core,languageId), 0]) isEqualTo _ownLanguage}) then {continue};
    if (!_inZeus && {!([_unit] call FUNC(isSpeakerIncluded))}) then {continue};
    if (IS_UNCONSCIOUS(_unit) || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) then {continue};

    private _distance = eyePos _unit vectorDistance _cameraPos;
    if (_distance > ([_unit, _baseRange, _inZeus] call FUNC(getRange))) then {continue};

    if (_wallsHide && {([_unit, _cameraPos] call FUNC(getSight)) <= 0}) then {continue};

    _heard pushBack _unit;
    _distances pushBack _distance;
} forEach GVAR(speakers);

// who has a line keeps it, new ones go on top
private _order   = (GVAR(subtitleUnits) select {_x in _heard}) select [0, _maxLines];
private _waiting = _heard - _order;
private _free    = _maxLines - count _order;
if (count _waiting > _free) then {
    private _nearest = _waiting apply {[_distances select (_heard find _x), _heard find _x]};
    _nearest sort true;
    _nearest = (_nearest select [0, _free]) apply {_heard select (_x select 1)};
    _waiting = _waiting select {_x in _nearest};
};
_order append _waiting;
GVAR(subtitleUnits) = _order;

// where the camera looks, on the map. Straight down (Zeus): the top of the screen counts as ahead, straight up the bottom
private _ahead = (AGLToASL positionCameraToWorld [0, 0, 1]) vectorDiff _cameraPos;
if (vectorMagnitude [_ahead select 0, _ahead select 1, 0] < 0.1) then {
    private _up = (AGLToASL positionCameraToWorld [0, 1, 0]) vectorDiff _cameraPos;
    _ahead = _up vectorMultiply ([1, -1] select (_ahead select 2 > 0));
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

    private _direction = -1;
    if (_mode isEqualTo SUBTITLES_ARROW) then {
        // the last direction stays until the speaker is clearly in the next one, so the arrow doesn't jump at the border
        private _offset = eyePos _unit vectorDiff _listenerPos;
        private _bearing = ((_offset select 0) atan2 (_offset select 1)) - _heading; // -360 to 360
        _direction = _unit getVariable [QGVAR(subtitleDirection), -1];
        private _deviation = abs (((_bearing - _direction * SUBTITLE_STEP + 900) % 360) - 180);
        if (_direction < 0 || {_deviation > SUBTITLE_STEP / 2 + SUBTITLE_HYSTERESIS}) then {
            _direction = round (((_bearing + 360) % 360) / SUBTITLE_STEP) % (360 / SUBTITLE_STEP);
            _unit setVariable [QGVAR(subtitleDirection), _direction];
        };
    };

    [_text, _isKnown, _direction, _unit]
}
