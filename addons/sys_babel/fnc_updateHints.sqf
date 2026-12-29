#include "script_component.hpp"
/*
 * Author: Zorn
 * Shows ACRE's hint (bottom right) for every speaker of a language other than the one the player currently speaks, for as
 * long as they speak. One per speaker, a radio transmission comes before direct speech:
 * - radio transmission that one of the own radios receives: language, ear, push-to-talk key, radio and channel. Not the name,
 *   ACRE does not tell who is on the radio either.
 * - direct speech: language, and the speaker's name if they are on the player's own side.
 *   Always, or only for speakers who are not in sight (off the screen or behind something), see FUNC(getDisplays). Then it
 *   appears once they have been out of sight for HINT_DELAY seconds, and stays until they stop, also if they come into view.
 * "???" for a language the player doesn't know, unless the setting names it.
 * Range by voice volume and vehicle attenuation, the settings for sides, vehicles and players with several languages, and
 * unconscious and muted units work as for the icons above the heads, see FUNC(getStyleIcons). None of that but the last
 * counts for radio transmissions. Direct speech has no hints in the Zeus interface, see FUNC(notifyLanguages) for that.
 * Hidden together with the game's HUD (showHUD false) and while the player is unconscious (except in the Zeus interface).
 * ACRE's list has room for 5 hints, ACRE needs some itself: there are at most HINTS_MAX. Who has one keeps it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Units with a hint <ARRAY>
 *
 * Example:
 * [{call acre_sys_babel_fnc_updateHints}, 0.1] call CBA_fnc_addPerFrameHandler;
 *
 * Public: No
 */

// nobody speaks and no hint is left to hide
if (GVAR(speakers) isEqualTo [] && {GVAR(radioTransmissions) isEqualTo []} && {GVAR(hints) findIf {_x isNotEqualTo []} == -1}) exitWith {[]};

(call FUNC(getDisplays)) params ["", "", "", "_speechHint", "_radioHint"];

private _isHidden = !(shownHUD param [0, true])
    || {EGVAR(sys_core,languages) isEqualTo []}
    || {IS_UNCONSCIOUS(acre_player) && {isNull findDisplay ZEUS_DISPLAY}};

private _ownLanguage = [] call EFUNC(sys_core,getSpeakingLanguageId);

// speaker's language is another one, and they make a sound
private _fnc_isForeign = {
    alive _this
    && {(_this getVariable [QEGVAR(sys_core,languageId), 0]) isNotEqualTo _ownLanguage}
    && {!IS_UNCONSCIOUS(_this)}
    && {!(_this getVariable [QEGVAR(sys_core,isDisabled), false])}
};

// who gets a hint, and what for: the receiving radio, "" for direct speech
private _units  = [];
private _radios = [];

if (_radioHint && !_isHidden) then {
    {
        _x params ["_unit", "", "_receivers", "_until"];
        if (_receivers isNotEqualTo [] && {_until > CBA_missionTime} && {_unit call _fnc_isForeign}) then {
            _units pushBack _unit;
            _radios pushBack (_receivers select 0);
        };
    } forEach GVAR(radioTransmissions);
};

if (_speechHint isNotEqualTo HINT_NEVER && !_isHidden && {!GVAR(onlyMultilingual) || {count ACRE_SPOKEN_LANGUAGES > 1}}) then {
    // real time: mission time stands still while the game is busy
    private _now = diag_tickTime;
    private _cameraPos = AGLToASL positionCameraToWorld [0, 0, 0];
    private _shownUnits = GVAR(hints) apply {_x param [0, objNull]};

    {
        private _unit = _x;
        // stopped speaking: FUNC(draw) cleans the list, but only while the 3D scene is drawn
        if ((_unit getVariable [QGVAR(speakingUntil), 0]) <= CBA_missionTime || {!(_unit call _fnc_isForeign)}) then {continue};
        if (!([_unit] call FUNC(isSpeakerIncluded))) then {continue};
        if (eyePos _unit vectorDistance _cameraPos > ([_unit, NEARBY_RANGE, false] call FUNC(getRange))) then {continue};

        if (_speechHint isEqualTo HINT_HIDDEN && {!(_unit in _shownUnits)}) then {
            // [out of sight since, last look at this speaker]: a last look long ago is from an earlier sentence
            (_unit getVariable [QGVAR(outOfSight), [_now, 0]]) params ["_since", "_lastLook"];
            private _inSight = ([ASLToAGL eyePos _unit] call FUNC(isOnScreen)) && {([_unit, _cameraPos] call FUNC(getSight)) >= 1};
            if (_inSight || _now - _lastLook > 1) then {_since = _now};
            _unit setVariable [QGVAR(outOfSight), [_since, _now]];
            if (_inSight || _now - _since < HINT_DELAY) then {continue};
        };

        if !(_unit in _units) then {
            _units pushBack _unit;
            _radios pushBack "";
        };
    } forEach GVAR(speakers);
};

private _display = (call EFUNC(sys_list,getActiveDisplay)) select 0;

// hints that are over. One on another display than the current one (Zeus interface opened or closed) is made again
{
    if (_x isEqualTo []) then {continue};
    _x params ["_unit", "", "_shownOn"];
    if (_unit in _units && {_shownOn isEqualTo _display}) then {continue};
    [format [QGVAR(hint_%1), _forEachIndex]] call EFUNC(sys_list,hideHint);
    GVAR(hints) set [_forEachIndex, []];
} forEach GVAR(hints);

if (isNull _display) exitWith {[]};

{
    private _unit = _x;
    private _radio = _radios select _forEachIndex;

    private _slot = GVAR(hints) findIf {(_x param [0, objNull]) isEqualTo _unit};
    if (_slot == -1) then {_slot = GVAR(hints) findIf {_x isEqualTo []}};
    if (_slot == -1) then {continue};

    private _languageId = _unit getVariable [QEGVAR(sys_core,languageId), 0];
    private _title = LLSTRING(hint_unknownLanguage);
    if (GVAR(showUnknownName) || {_languageId in ACRE_SPOKEN_LANGUAGES}) then {
        _title = (EGVAR(sys_core,languages) param [_languageId, ["", _title]]) select 1;
    };

    private _text = if (_radio isEqualTo "") then {
        private _name = [LLSTRING(hint_unknownSpeaker), name _unit] select (side group _unit isEqualTo side group acre_player);
        [_title, LLSTRING(hint_nearby), _name]
    } else {
        // "LEFT", "RIGHT" or "CENTER" (stereo)
        private _ear = switch (toUpper ([_radio] call EFUNC(api,getRadioSpatial))) do {
            case "LEFT": {LLSTRING(hint_leftEar)};
            case "RIGHT": {LLSTRING(hint_rightEar)};
            default {LLSTRING(hint_bothEars)};
        };
        ([_radio] call FUNC(getRadioInfo)) params ["_channel", "_ptt"];
        if (_ptt isNotEqualTo "") then {_ear = format ["%1 (%2)", _ear, _ptt]};
        [_title, _ear, format ["%1 - %2", [_radio] call EFUNC(api,getDisplayName), _channel]]
    };

    // shown already, unless another hint of ACRE took its place in the full list: then again once there is room
    private _id = format [QGVAR(hint_%1), _slot];
    private _isListed = EGVAR(sys_list,hintBuffer) findIf {(_x param [0, ""]) isEqualTo _id} != -1;
    private _isFull = EGVAR(sys_list,hintBuffer) findIf {_x isEqualTo []} == -1;
    if (((GVAR(hints) select _slot) param [1, []]) isEqualTo _text && {_isListed || _isFull}) then {continue};

    // the list changes the color it is given
    ([_id] + _text + [-1, +EGVAR(sys_list,LanguageColor)]) call EFUNC(sys_list,displayHint);
    GVAR(hints) set [_slot, [_unit, _text, _display]];
} forEach _units;

(GVAR(hints) select {_x isNotEqualTo []}) apply {_x select 0}
