#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Forgets a voice link that the server has removed. Runs on all machines.
 *
 * Arguments:
 * 0: Link ID <STRING>
 * 1: Reason <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_link_2_0", "removed"] call acre_sys_link_fnc_handleRemoved
 *
 * Public: No
 */

params ["_linkId", "_reason"];
TRACE_1("handleRemoved",_this);

private _link = GVAR(links) deleteAt _linkId;
if (isNil "_link") exitWith {};

["acre_voiceLinkRemoved", [_linkId, _link get "units", _reason]] call CBA_fnc_localEvent;
