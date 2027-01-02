#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks whether the machine of a player can set up racks. Only on the server.
 *
 * Arguments:
 * 0: Player <OBJECT>
 *
 * Return Value:
 * Ready <BOOL>
 *
 * Example:
 * [player] call acre_sys_relay_fnc_isPlayerReady
 *
 * Public: No
 */

params ["_player"];

// With the owner, as the unit of a player who has left can be taken by another one
(_player getVariable [QGVAR(readyOwner), -1]) == ([0, owner _player] select isMultiplayer)
