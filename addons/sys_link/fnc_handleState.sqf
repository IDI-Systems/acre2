#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Takes over the state of a voice link from the server. Runs on all machines.
 *
 * Arguments:
 * 0: Link ID <STRING>
 * 1: Link <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_link_2_0", _link] call acre_sys_link_fnc_handleState
 *
 * Public: No
 */

params ["_linkId", "_link"];
TRACE_1("handleState",_this);

private _links = GVAR(links);
private _isNew = !(_linkId in _links);
_links set [_linkId, _link];

if (_isNew) then {
    ["acre_voiceLinkCreated", [_linkId, +(_link get "units")]] call CBA_fnc_localEvent;
} else {
    ["acre_voiceLinkUpdated", [_linkId]] call CBA_fnc_localEvent;
};
