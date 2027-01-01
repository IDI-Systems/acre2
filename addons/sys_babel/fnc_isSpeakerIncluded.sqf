#include "script_component.hpp"
/*
 * Author: Zorn
 * Whether a nearby speaker's language is shown to the player at all, by the settings for sides and vehicles.
 * Sides: own side, allied sides or everyone, whichever is less of the player's setting and the global limit.
 * Allied: the own side and every side it is friendly to, as the engine sees it (getFriend). Civilians are friendly
 * to nearly everyone, so they count as allied unless the mission changed that.
 * Uses the side of the group: a captive, unconscious or renegade unit still counts for its own side.
 * Vehicles: with the global setting off nobody in a vehicle, except in the player's own. Static weapons don't count.
 *
 * Arguments:
 * 0: Speaking unit <OBJECT>
 *
 * Return Value:
 * Included <BOOL>
 *
 * Example:
 * [_unit] call acre_sys_babel_fnc_isSpeakerIncluded;
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

private _vehicle = objectParent _unit;
if (
    !GVAR(showInVehicles)
    && {!isNull _vehicle}
    && {_vehicle isNotEqualTo objectParent acre_player}
    && {!(_vehicle isKindOf "StaticWeapon")}
) exitWith {false};

private _sides = NEARBY_SIDES;
if (_sides isEqualTo SIDES_EVERYONE) exitWith {true};

private _ownSide = side group acre_player;
private _unitSide = side group _unit;

_unitSide isEqualTo _ownSide || {_sides isEqualTo SIDES_ALLIED && {_ownSide getFriend _unitSide >= SIDE_FRIENDLY}}
