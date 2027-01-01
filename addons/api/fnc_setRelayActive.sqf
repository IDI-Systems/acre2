#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Switches a relay on or off, no matter what its radios are set to. Runs on the server, called elsewhere it is sent there.
 *
 * Arguments:
 * 0: Object <OBJECT>
 * 1: On <BOOL> (default: true)
 *
 * Return Value:
 * Accepted <BOOL>
 *
 * Example:
 * [tower1, false] call acre_api_fnc_setRelayActive
 *
 * Public: Yes
 */

if (canSuspend) exitWith {[FUNC(setRelayActive), _this] call CBA_fnc_directCall};

params [
    ["_object", objNull, [objNull]],
    ["_active", true, [true]]
];

[_object, _active] call EFUNC(sys_relay,setRelayActive)
