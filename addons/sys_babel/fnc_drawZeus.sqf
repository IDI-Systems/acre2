#include "script_component.hpp"
/*
 * Author: Zorn
 * Draw3D handler: while the Zeus interface is open, draws the language tags next to every player,
 * see FUNC(getZeusIcons).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * addMissionEventHandler ["Draw3D", {call acre_sys_babel_fnc_drawZeus}];
 *
 * Public: No
 */

if (GVAR(zeusTags) == ZEUS_TAGS_OFF || {isNull (findDisplay ZEUS_DISPLAY)}) exitWith {};

{drawIcon3D (_x select 2)} forEach ([allPlayers] call FUNC(getZeusIcons));
