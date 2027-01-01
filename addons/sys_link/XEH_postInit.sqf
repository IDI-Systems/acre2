#include "script_component.hpp"

if (isServer) then {
    addMissionEventHandler ["HandleDisconnect", {
        params ["_unit"];
        [_unit] call FUNC(handleDisconnect);
        false
    }];
};

if (!hasInterface) exitWith {};

["acre_remoteStartedSpeaking", {
    params ["_unit", "_speakingType"];
    if (_unit == acre_player) exitWith {};
    // A corpse keeps the ID of its player, it must not silence the respawned unit
    private _ts3id = _unit getVariable [QEGVAR(sys_core,ts3id), -1];
    GVAR(speakers) = GVAR(speakers) select {!isNull _x && {(_x getVariable [QEGVAR(sys_core,ts3id), -1]) != _ts3id}};
    // Not said by the unit itself, or only meant for certain players
    if (_speakingType in [SPEAKING_TYPE_GOD, SPEAKING_TYPE_ZEUS, SPEAKING_TYPE_SPECTATE]) exitWith {};
    GVAR(speakers) pushBack _unit;
}] call CBA_fnc_addEventHandler;

["acre_remoteStoppedSpeaking", {
    params ["_unit"];
    GVAR(speakers) = GVAR(speakers) - [_unit, objNull];
}] call CBA_fnc_addEventHandler;
