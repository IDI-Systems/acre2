#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Switches a relay on or off, no matter what its radios are set to. Runs on the server, called elsewhere it is sent there.
 *
 * Arguments:
 * 0: Object <OBJECT>
 * 1: On <BOOL>
 *
 * Return Value:
 * Accepted <BOOL>
 *
 * Example:
 * [cursorObject, false] call acre_sys_relay_fnc_setRelayActive
 *
 * Public: No
 */

params ["_object", "_active"];

if (isNull _object) exitWith {false};

if (!isServer) exitWith {
    [QGVAR(setRelayActive), [_object, _active]] call CBA_fnc_serverEvent;
    true
};

private _relay = [_object] call FUNC(getRelay);
if (_relay isEqualTo createHashMap) exitWith {false};

if ((_relay get "active") isNotEqualTo _active) then {
    _relay set ["active", _active];
    call FUNC(publishRelays);
    ["acre_relaySwitched", [_object, _active]] call CBA_fnc_globalEvent;
};

true
