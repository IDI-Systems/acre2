#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Generates the actions to connect a station to an antenna close by.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Player <OBJECT>
 *
 * Return Value:
 * Array of actions <ARRAY>
 *
 * Example:
 * [_station, player] call acre_sys_station_fnc_antennaChildrenActions
 *
 * Public: No
 */

params ["_target"];

private _actions = [];
{
    private _name = getText (configOf (_x getVariable [QGVAR(box), _x]) >> "displayName");
    private _action = [
        format [QGVAR(antenna_%1), _forEachIndex],
        format ["%1 (%2 m)", _name, round (_target distance _x)],
        QPATHTOEF(ace_interact,data\icons\antenna.paa),
        {
            params ["_target", "", "_antenna"];

            [QGVAR(connect), [_target, _antenna]] call CBA_fnc_serverEvent;
        },
        {true},
        {},
        _x
    ] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], _target];
} forEach ([_target] call FUNC(getFreeAntennas));

_actions
