#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Removes a loudspeaker on all machines. Server only.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_loudspeaker_2_0"] call acre_sys_link_fnc_serverRemoveLoudspeaker
 *
 * Public: No
 */

params ["_loudspeakerId"];
TRACE_1("serverRemoveLoudspeaker",_this);

if !(_loudspeakerId in GVAR(loudspeakers)) exitWith {};

[_loudspeakerId] call CBA_fnc_removeGlobalEventJIP;
[QGVAR(loudspeakerRemoved), [_loudspeakerId]] call CBA_fnc_globalEvent;
