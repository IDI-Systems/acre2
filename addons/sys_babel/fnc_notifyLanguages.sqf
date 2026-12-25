#include "script_component.hpp"
/*
 * Author: Zorn
 * Shows ACRE's notification (bottom right) when a nearby speaker is heard in another language than the last time,
 * or, heard for the first time, in another language than the one the player currently speaks - not every time they talk.
 * Runs all the time instead of on the start event only, so it also notices speakers who switch the language
 * mid-sentence or come into range while talking. No line of sight needed.
 * The range follows the speaker's voice volume, like that of the speech bubbles.
 * Nothing while the player is unconscious or has the Zeus interface open (speech bubbles there),
 * and nothing for unconscious or muted speakers.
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

if (GVAR(speakers) isEqualTo [] || {!(GVAR(speakerMode) in [SPEAKER_NOTIFICATION, SPEAKER_BOTH])}) exitWith {[]};
if (EGVAR(sys_core,languages) isEqualTo [] || IS_UNCONSCIOUS(acre_player) || {!isNull findDisplay ZEUS_DISPLAY}) exitWith {[]};

private _ownLanguage = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _cameraPos = AGLToASL positionCameraToWorld [0, 0, 0];
private _notified = [];

{
    private _unit = _x;

    // makes no sound
    if (!alive _unit || IS_UNCONSCIOUS(_unit) || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) then {continue};

    // range at the speaker's voice volume - normal volume = range setting
    private _range = GVAR(range) * (_unit getVariable [QGVAR(voiceScale), VOICE_SCALE_NORMAL]) / VOICE_SCALE_NORMAL;
    if (eyePos _unit vectorDistance _cameraPos > _range) then {continue};

    // remembered even if there is no notification for it
    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    private _lastLanguage = _unit getVariable [QGVAR(heardLanguage), _ownLanguage];
    _unit setVariable [QGVAR(heardLanguage), _languageId];
    if (_languageId isEqualTo _lastLanguage) then {continue};

    private _isKnown = _languageId in ACRE_SPOKEN_LANGUAGES;
    if (!_isKnown && !GVAR(notifyUnknown)) then {continue};

    private _isIncluded = switch (GVAR(notifyFor)) do {
        case NOTIFY_SIDE: {side group _unit isEqualTo side group acre_player};
        case NOTIFY_GROUP: {group _unit isEqualTo group acre_player};
        default {true};
    };
    if (!_isIncluded) then {continue};

    private _title = "?";
    if (_isKnown || GVAR(showUnknownName)) then {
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
