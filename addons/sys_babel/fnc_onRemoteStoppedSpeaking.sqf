#include "script_component.hpp"
/*
 * Author: Zorn
 * Handles ACRE's "acre_remoteStoppedSpeaking" event: keeps the icon for the linger time, then FUNC(draw) drops the unit.
 *
 * Arguments:
 * 0: Unit that stopped speaking <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_unit] call acre_sys_babel_fnc_onRemoteStoppedSpeaking;
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

// radio HUD: the transmission lingers like the icon
{
    if ((_x select 0) isEqualTo _unit) then {_x set [3, CBA_missionTime + LINGER_TIME]};
} forEach GVAR(radioTransmissions);

if (!(_unit in GVAR(speakers))) exitWith {};

_unit setVariable [QGVAR(speakingUntil), CBA_missionTime + LINGER_TIME];
