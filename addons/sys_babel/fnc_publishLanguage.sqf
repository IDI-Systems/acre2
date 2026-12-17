#include "script_component.hpp"
/*
 * Author: Zorn
 * Publishes the own current Babel language on the own unit, for the Zeus view.
 * ACRE only sends a player's language when they start speaking - this fills that gap.
 * Only sends when the language changed (or the unit changed, e.g. after respawn); players who join later
 * get the value with the unit.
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
private _languageId = if (_hasLanguages) then {[] call EFUNC(sys_core,getSpeakingLanguageId)} else {LANGUAGE_NONE};

// a new unit may carry the old unit's value on this machine only, so it is sent again even if it looks unchanged
private _isNewUnit = _unit isNotEqualTo (missionNamespace getVariable [QGVAR(publishedUnit), objNull]);
GVAR(publishedUnit) = _unit;

if (_languageId != (_unit getVariable [QGVAR(languageId), LANGUAGE_NONE]) || {_isNewUnit && {_languageId != LANGUAGE_NONE}}) then {
    _unit setVariable [QGVAR(languageId), _languageId, true];
};
