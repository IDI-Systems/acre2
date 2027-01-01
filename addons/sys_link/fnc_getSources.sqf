#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Returns what the local player hears of a speaking unit through voice links and loudspeakers.
 *
 * Arguments:
 * 0: Unit that is speaking <OBJECT>
 *
 * Return Value:
 * Sources, in the format of acre_sys_core_fnc_sendRadioSpeaker <ARRAY>
 *
 * Example:
 * [unit1] call acre_sys_link_fnc_getSources
 *
 * Public: No
 */

params ["_unit"];

// Started to speak with a type that is not transmitted
if !(_unit in GVAR(speakers)) exitWith { [] };
if (EGVAR(sys_core,isDeaf) || {IS_MUTED(_unit)} || {_unit getVariable [QEGVAR(sys_core,isDisabled), false]}) exitWith { [] };

private _sources = [];

if (alive acre_player && {!ACRE_IS_SPECTATOR}) then {
    {
        private _index = (_y get "units") find acre_player;
        if (_index != -1 && {_unit in (_y get "speakers")} && {acre_player in (_y get "listeners")}) then {
            _sources pushBack [
                (_y get "volume")^3 * EGVAR(sys_core,globalVolume),
                (_y get "quality") select _index,
                0,
                false,
                [((EARS find ((_y get "spatial") select _index)) - 1) * 2, 0, 0]
            ];
        };
    } forEach GVAR(links);
};

// Spectators hear loudspeakers near the camera, like radios on speaker
if (alive acre_player || {ACRE_IS_SPECTATOR}) then {
    _sources append ([_unit] call FUNC(getLoudspeakerSources));
};

_sources
