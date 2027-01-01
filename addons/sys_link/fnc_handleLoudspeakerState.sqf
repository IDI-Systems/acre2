#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Takes over the state of a loudspeaker from the server. Runs on all machines.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 * 1: Loudspeaker <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_loudspeaker_2_0", _loudspeaker] call acre_sys_link_fnc_handleLoudspeakerState
 *
 * Public: No
 */

params ["_loudspeakerId", "_loudspeaker"];
TRACE_1("handleLoudspeakerState",_this);

private _isNew = !(_loudspeakerId in GVAR(loudspeakers));
GVAR(loudspeakers) set [_loudspeakerId, _loudspeaker];

private _event = ["acre_loudspeakerUpdated", "acre_loudspeakerCreated"] select _isNew;
[_event, [_loudspeakerId, +(_loudspeaker get "sources")]] call CBA_fnc_localEvent;
