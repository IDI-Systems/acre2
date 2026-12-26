#include "script_component.hpp"
/*
 * Author: Zorn
 * Whether a nearby speaker's language is shown to the player, by the side setting: own side, allied sides or everyone.
 * Allied: the own side and every side it is friendly to, as the engine sees it (getFriend). Civilians are friendly
 * to nearly everyone, so they count as allied unless the mission changed that.
 * Uses the side of the group: a captive, unconscious or renegade unit still counts for its own side.
 *
 * Arguments:
 * 0: Speaking unit <OBJECT>
 *
 * Return Value:
 * Included <BOOL>
 *
 * Example:
 * [_unit] call acre_sys_babel_fnc_isSideIncluded;
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (GVAR(speakerSides) isEqualTo SIDES_EVERYONE) exitWith {true};

private _ownSide = side group acre_player;
private _unitSide = side group _unit;

_unitSide isEqualTo _ownSide || {GVAR(speakerSides) isEqualTo SIDES_ALLIED && {_ownSide getFriend _unitSide >= SIDE_FRIENDLY}}
