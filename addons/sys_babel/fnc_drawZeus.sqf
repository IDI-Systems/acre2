#include "script_component.hpp"
/*
 * Author: Zorn
 * Draws the language tags next to every player in the Zeus interface, see FUNC(getZeusIcons),
 * while they are to be shown, see FUNC(isZeusTagsShown).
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

if (!(call FUNC(isZeusTagsShown))) exitWith {};

{drawIcon3D (_x select 2)} forEach ([allPlayers] call FUNC(getZeusIcons));
