#include "script_component.hpp"
/*
 * Author: Zorn
 * Sets the short text that stands for a language in the Babel speech bubbles, the radio line and the Zeus view.
 * Without it, the first three letters of the language key are used. Run it on every client, next to babelAddLanguageType.
 *
 * Arguments:
 * 0: Language ID, as given to babelAddLanguageType <STRING>
 * 1: Abbreviation, ideally up to three characters <STRING>
 *
 * Return Value:
 * Setup successful <BOOL>
 *
 * Example:
 * ["pashtu", "PS"] call acre_api_fnc_babelSetLanguageAbbreviation;
 *
 * Public: Yes
 */

// Babel is not maintained on non-clients.
if (!hasInterface) exitWith {false};

params [
    ["_languageKey", "", [""]],
    ["_abbreviation", "", [""]]
];

if (_languageKey isEqualTo "" || {_abbreviation isEqualTo ""}) exitWith {false};

[_languageKey, _abbreviation] call EFUNC(sys_babel,setAbbreviation)
