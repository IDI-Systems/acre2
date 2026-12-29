#include "script_component.hpp"
/*
 * Author: Zorn
 * Zeus interface: shows ACRE's notification (bottom right) when a speaker is heard in another language than the last time,
 * or, heard for the first time, in another language than the one the player currently speaks - not every time they talk.
 * Runs all the time instead of on the start event only, so it also notices speakers who switch the language
 * mid-sentence or come into range while talking. No line of sight needed.
 * Range from the Zeus camera, by the speaker's voice volume. Every side and language counts, and every language is named.
 * Nothing for unconscious or muted speakers. In normal play FUNC(updateHints) shows a hint for as long as somebody speaks.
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

if (GVAR(zeusHud) isNotEqualTo HUD_NOTIFICATION || {isNull findDisplay ZEUS_DISPLAY}) exitWith {[]};

private _ownLanguage = [] call EFUNC(sys_core,getSpeakingLanguageId);
private _cameraPos = AGLToASL positionCameraToWorld [0, 0, 0];
private _notified = [];

{
    private _unit = _x;

    // stopped speaking: FUNC(draw) cleans the list, but only while the 3D scene is drawn
    if ((_unit getVariable [QGVAR(speakingUntil), 0]) <= CBA_missionTime) then {continue};

    // makes no sound
    if (!alive _unit || IS_UNCONSCIOUS(_unit) || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) then {continue};

    // range at the speaker's voice volume - normal volume = range setting
    private _range = [_unit, GVAR(zeusRange), true] call FUNC(getRange);
    if (eyePos _unit vectorDistance _cameraPos > _range) then {continue};

    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    private _lastLanguage = _unit getVariable [QGVAR(heardLanguage), _ownLanguage];
    _unit setVariable [QGVAR(heardLanguage), _languageId];
    if (_languageId isEqualTo _lastLanguage) then {continue};

    private _title = (EGVAR(sys_core,languages) param [_languageId, ["", "?"]]) select 1;

    // a few IDs in turn, so speakers at the same time get a notification each, but never fill ACRE's list
    GVAR(notificationIndex) = (GVAR(notificationIndex) + 1) % NOTIFICATIONS_MAX;
    [
        format [QGVAR(speaker_%1), GVAR(notificationIndex)],
        _title,
        name _unit,
        "",
        NOTIFICATION_TIME,
        +EGVAR(sys_list,LanguageColor)
    ] call EFUNC(sys_list,displayHint);

    _notified pushBack _unit;
} forEach GVAR(speakers);

_notified
