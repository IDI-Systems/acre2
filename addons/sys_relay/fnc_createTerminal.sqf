#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Creates the terminal with the radios of a relay tower. ACRE2 sets up racks on the machine of a player, so this waits for the first
 * one who is ready. If that player leaves in the middle of it, it starts again with a new terminal.
 *
 * Arguments:
 * 0: Tower <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_tower] call acre_sys_relay_fnc_createTerminal
 *
 * Public: No
 */

params ["_tower"];

private _terminal = createVehicle [getText (configOf _tower >> QGVAR(terminal)), [0, 0, 0], [], 0, "CAN_COLLIDE"];
_terminal allowDamage false;
[_tower, _terminal] call FUNC(placeTerminal);

[_tower, [["rackObject", _terminal], ["terminal", _terminal]]] call FUNC(addRelay);

[{
    params ["_terminal"];

    isNull _terminal || {([] call CBA_fnc_players) findIf {[_x] call FUNC(isPlayerReady)} != -1}
}, {
    params ["_terminal"];

    if (isNull _terminal) exitWith {}; // Relay removed or destroyed

    [_terminal, LINKFUNC(isPlayerReady)] call EFUNC(api,initVehicleRacks);

    [{
        params ["_terminal"];

        if (isNull _terminal || {[_terminal] call EFUNC(api,areVehicleRacksInitialized)}) exitWith {true};

        private _player = _terminal getVariable QEGVAR(sys_rack,initPlayer);
        !isNil "_player" && {!isPlayer _player}
    }, {
        params ["_terminal", "_tower"];

        if (isNull _terminal) exitWith {};

        if !([_terminal] call EFUNC(api,areVehicleRacksInitialized)) then {
            deleteVehicle _terminal;
            [_tower] call FUNC(createTerminal);
        };
    }, _this] call CBA_fnc_waitUntilAndExecute;
}, [_terminal, _tower]] call CBA_fnc_waitUntilAndExecute;
