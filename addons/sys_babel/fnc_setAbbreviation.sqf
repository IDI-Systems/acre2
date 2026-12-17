#include "script_component.hpp"
/*
 * Author: Zorn
 * Sets the short text shown in the icon for an ACRE language, instead of the first letters of its key.
 * Run it on every client, e.g. in init.sqf, next to the acre_api_fnc_babelAddLanguageType calls.
 *
 * Arguments:
 * 0: ACRE language key, as given to acre_api_fnc_babelAddLanguageType <STRING>
 * 1: Abbreviation, ideally up to three characters <STRING>
 *
 * Return Value:
 * Success <BOOL>
 *
 * Example:
 * ["pashtu", "PS"] call acre_sys_babel_fnc_setAbbreviation;
 *
 * Public: No
 */

params [["_languageKey", "", [""]], ["_abbreviation", "", [""]]];

if (_languageKey isEqualTo "" || {_abbreviation isEqualTo ""}) exitWith {false};

GVAR(abbreviations) set [toLower _languageKey, _abbreviation];
GVAR(abbreviationCache) = createHashMap;

true
