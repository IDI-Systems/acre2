#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the radios the player can currently hear a transmission on. If they are not the ones the speaking cache was built with, the
 * whole cache is dropped.
 *
 * Arguments:
 * 0: The player's own radios, see acre_sys_data_fnc_getPlayerRadioList <ARRAY>
 *
 * Return Value:
 * Unique radio IDs <ARRAY>
 *
 * Example:
 * [[] call acre_sys_data_fnc_getPlayerRadioList] call acre_sys_core_fnc_checkPlayerRadios
 *
 * Public: No
 */

params ["_personalRadios"];

private _playerRadios = _personalRadios - GVAR(nearRadios);
_playerRadios append GVAR(nearRadios);

if (HASH_HASKEY(GVAR(coreCache),"playerRadios") && {_playerRadios isNotEqualTo HASH_GET(GVAR(coreCache),"playerRadios")}) then {
    GVAR(speaking_cache_valid) = false;
};

_playerRadios
