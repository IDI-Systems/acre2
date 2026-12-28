#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Turns a relay tower placed in 3DEN, by Zeus or by a script into a relay, with the values from its config and its 3DEN attributes.
 *
 * Arguments:
 * 0: Tower <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_tower] call acre_sys_relay_fnc_initTower
 *
 * Public: No
 */

params ["_tower"];

if (is3DEN) exitWith {};

// The attributes are set after the init event
[{
    params ["_tower"];

    if (isNull _tower) exitWith {};

    private _config = configOf _tower;
    [_tower, [
        ["active", _tower getVariable [QGVAR(active), true]],
        ["mode", _tower getVariable [QGVAR(mode), MODE_SIMPLE]],
        ["antenna", getText (_config >> QGVAR(antenna))],
        ["height", getNumber (_config >> QGVAR(height))],
        ["power", getNumber (_config >> QGVAR(power))],
        ["powerFactor", getNumber (_config >> QGVAR(powerFactor))]
    ]] call FUNC(addRelay);

    private _channels = [1, 2, 3] apply {_tower getVariable [format [QGVAR(channel%1), _x], _x]};
    [_tower, _channels] call FUNC(createTerminal);
}, [_tower]] call CBA_fnc_execNextFrame;
