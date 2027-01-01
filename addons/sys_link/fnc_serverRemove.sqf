#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Removes a voice link on all machines. Server only.
 *
 * Arguments:
 * 0: Link ID <STRING>
 * 1: Reason, "removed" or "disconnected" (default: "removed") <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_link_2_0"] call acre_sys_link_fnc_serverRemove
 *
 * Public: No
 */

params ["_linkId", ["_reason", "removed"]];
TRACE_1("serverRemove",_this);

if !(_linkId in GVAR(links)) exitWith {};

[_linkId] call CBA_fnc_removeGlobalEventJIP;
[QGVAR(removed), [_linkId, _reason]] call CBA_fnc_globalEvent;
