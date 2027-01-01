#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Removes the relay from an object. The radios in its racks stay there. Runs on the server, called elsewhere it is sent there.
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Accepted <BOOL>
 *
 * Example:
 * [tower1] call acre_api_fnc_removeRelay
 *
 * Public: Yes
 */

if (canSuspend) exitWith {[FUNC(removeRelay), _this] call CBA_fnc_directCall};

params [["_object", objNull, [objNull]]];

[_object] call EFUNC(sys_relay,removeRelay)
