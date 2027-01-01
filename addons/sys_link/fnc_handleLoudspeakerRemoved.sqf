#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Forgets a loudspeaker that the server has removed. Runs on all machines.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_loudspeaker_2_0"] call acre_sys_link_fnc_handleLoudspeakerRemoved
 *
 * Public: No
 */

params ["_loudspeakerId"];
TRACE_1("handleLoudspeakerRemoved",_this);

private _loudspeaker = GVAR(loudspeakers) deleteAt _loudspeakerId;
if (isNil "_loudspeaker") exitWith {};

["acre_loudspeakerRemoved", [_loudspeakerId]] call CBA_fnc_localEvent;
