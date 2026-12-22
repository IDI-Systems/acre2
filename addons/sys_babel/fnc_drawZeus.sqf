#include "script_component.hpp"
/*
 * Author: Zorn
 * While the Zeus interface is open, draws the language tags next to every player, see FUNC(getZeusIcons).
 * Called by the Draw3D handler FUNC(draw) before the speech bubbles, so these are drawn on top.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call acre_sys_babel_fnc_drawZeus;
 *
 * Public: No
 */

if (GVAR(zeusTags) isEqualTo ZEUS_TAGS_OFF || {isNull findDisplay ZEUS_DISPLAY}) exitWith {};

{drawIcon3D (_x select 2)} forEach ([allPlayers] call FUNC(getZeusIcons));
