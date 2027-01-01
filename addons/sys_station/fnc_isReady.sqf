#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks if a player's machine can create racks and radios. Condition for the rack functions of the API.
 *
 * Arguments:
 * 0: Player <OBJECT>
 *
 * Return Value:
 * Is ready <BOOL>
 *
 * Example:
 * [player] call acre_sys_station_fnc_isReady
 *
 * Public: No
 */

_this call EFUNC(sys_relay,isPlayerReady)
