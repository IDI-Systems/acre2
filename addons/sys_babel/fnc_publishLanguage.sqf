#include "script_component.hpp"
/*
 * Author: Zorn
 * Publishes the own current Babel language and all languages the own unit knows on the own unit, for the Zeus view.
 * ACRE only sends a player's language when they start speaking - this fills that gap.
 * Only sends what changed (or both, if the unit changed, e.g. after respawn); players who join later
 * get the values with the unit.
 * Known languages: ACRE's spoken languages, plus the current one if the mission set none.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [{call acre_sys_babel_fnc_publishLanguage}, 1] call CBA_fnc_addPerFrameHandler;
 *
 * Public: No
 */

private _unit = acre_player;
if (isNull _unit) exitWith {};

private _hasLanguages = EGVAR(sys_core,languages) isNotEqualTo [];
private _languageId = LANGUAGE_NONE;
private _known = [];
if (_hasLanguages) then {
    _languageId = [] call EFUNC(sys_core,getSpeakingLanguageId);
    // as the mission set them, so a switch of the current language sends nothing more
    _known = +ACRE_SPOKEN_LANGUAGES;
    _known pushBackUnique _languageId;
};

// a new unit may carry the old unit's values on this machine only, so they are sent again even if they look unchanged
private _isNewUnit = _unit isNotEqualTo (missionNamespace getVariable [QGVAR(publishedUnit), objNull]);
GVAR(publishedUnit) = _unit;

if (_languageId != (_unit getVariable [QGVAR(languageId), LANGUAGE_NONE]) || _isNewUnit && _languageId isNotEqualTo LANGUAGE_NONE) then {
    _unit setVariable [QGVAR(languageId), _languageId, true];
};

if (_known isNotEqualTo (_unit getVariable [QGVAR(knownLanguages), []]) || _isNewUnit && _known isNotEqualTo []) then {
    _unit setVariable [QGVAR(knownLanguages), _known, true];
};
