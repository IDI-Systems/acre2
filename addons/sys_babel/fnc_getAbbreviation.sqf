#include "script_component.hpp"
/*
 * Author: Zorn
 * Returns the short text shown in the icon for an ACRE language id.
 * Uses the abbreviation a mission set with acre_api_fnc_babelSetLanguageAbbreviation,
 * otherwise the first three letters of the language key in upper case ("ru" -> "RU").
 *
 * Arguments:
 * 0: ACRE language id <NUMBER>
 *
 * Return Value:
 * Abbreviation, "?" for an unknown id <STRING>
 *
 * Example:
 * [1] call acre_sys_babel_fnc_getAbbreviation;
 *
 * Public: No
 */

params [["_languageId", -1, [0]]];

private _cached = GVAR(abbreviationCache) get _languageId;
if (!isNil "_cached") exitWith {_cached};

private _languages = EGVAR(sys_core,languages);
private _abbreviation = "?";

if (_languageId >= 0 && {_languageId < count _languages}) then {
    (_languages select _languageId) params ["_key"];

    _abbreviation = GVAR(abbreviations) getOrDefault [toLower _key, ""];
    if (_abbreviation isEqualTo "") then {
        _abbreviation = toUpper (_key select [0, 3]);
    };

    // only cache known ids - a mission may add languages later
    GVAR(abbreviationCache) set [_languageId, _abbreviation];
};

_abbreviation
