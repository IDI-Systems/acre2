#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Returns all voice links a unit is part of.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Link IDs <ARRAY>
 *
 * Example:
 * [player] call acre_api_fnc_getVoiceLinks
 *
 * Public: Yes
 */

params [["_unit", objNull, [objNull]]];

private _links = EGVAR(sys_link,links);
keys _links select {_unit in (_links get _x get "units")}
