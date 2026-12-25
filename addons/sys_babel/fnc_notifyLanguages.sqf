#include "script_component.hpp"
/*
 * Author: Zorn
 * Shows ACRE's notification (bottom right) when a nearby speaker is heard in another language than the last time,
 * or, heard for the first time, in another language than the one the player currently speaks - not every time they talk.
 * Runs all the time instead of on the start event only, so it also notices speakers who switch the language
 * mid-sentence or come into range while talking. No line of sight needed.
 * Range by the speaker's voice volume, side setting and Zeus work as for the icons above the heads, see FUNC(getIcons):
 * with the Zeus interface open it has a setting and range of its own, and counts every side and language.
 * Nothing while the player is unconscious (except in the Zeus interface), and nothing for unconscious or muted speakers.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Units a notification was shown for <ARRAY>
 *
 * Example:
 * call acre_sys_babel_fnc_notifyLanguages;
 *
 * Public: No
 */

if (GVAR(speakers) isEqualTo [] || {EGVAR(sys_core,languages) isEqualTo []}) exitWith {[]};

private _inZeus = !isNull findDisplay ZEUS_DISPLAY;
private _hud = [GVAR(speakerHud), GVAR(zeusHud)] select _inZeus;
if (_hud isNotEqualTo HUD_NOTIFICATION || !_inZeus && IS_UNCONSCIOUS(acre_player)) exitWith {[]};

private _baseRange = [GVAR(range), GVAR(zeusRange)] select _inZeus;

private _ownLanguage = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _cameraPos = AGLToASL positionCameraToWorld [0, 0, 0];
// remembered separately, so a speaker left out in normal play still gives a notification in Zeus
private _heardVariable = [QGVAR(heardLanguage), QGVAR(heardLanguageZeus)] select _inZeus;
private _notified = [];

{
    private _unit = _x;

    // stopped speaking: FUNC(draw) cleans the list, but only while the 3D scene is drawn
    if ((_unit getVariable [QGVAR(speakingUntil), 0]) <= CBA_missionTime) then {continue};

    // makes no sound
    if (!alive _unit || IS_UNCONSCIOUS(_unit) || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) then {continue};

    // range at the speaker's voice volume - normal volume = range setting
    private _range = _baseRange * (_unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL]) / VOICE_SCALE_NORMAL;
    if (eyePos _unit vectorDistance _cameraPos > _range) then {continue};

    if (!_inZeus && {!([_unit] call FUNC(isSideIncluded))}) then {continue};

    // remembered even if there is no notification for it
    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    private _lastLanguage = _unit getVariable [_heardVariable, _ownLanguage];
    _unit setVariable [_heardVariable, _languageId];
    if (_languageId isEqualTo _lastLanguage) then {continue};

    private _isKnown = _languageId in ACRE_SPOKEN_LANGUAGES;
    if (!_isKnown && !_inZeus && !GVAR(notifyUnknown)) then {continue};

    private _title = "?";
    if (_isKnown || _inZeus || GVAR(showUnknownName)) then {
        _title = (EGVAR(sys_core,languages) param [_languageId, ["", "?"]]) select 1;
    };

    // a few IDs in turn, so speakers at the same time get a notification each, but never fill ACRE's list
    GVAR(notificationIndex) = (GVAR(notificationIndex) + 1) % NOTIFICATIONS_MAX;
    [
        format [QGVAR(speaker_%1), GVAR(notificationIndex)],
        _title,
        name _unit,
        "",
        NOTIFICATION_TIME,
        EGVAR(sys_list,LanguageColor)
    ] call EFUNC(sys_list,displayHint);

    _notified pushBack _unit;
} forEach GVAR(speakers);

_notified
