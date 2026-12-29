#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// language key -> abbreviation, set by missions through acre_api_fnc_babelSetLanguageAbbreviation
GVAR(abbreviations) = createHashMap;

// language id -> abbreviation shown in the icon
GVAR(abbreviationCache) = createHashMap;

ADDON = true;
