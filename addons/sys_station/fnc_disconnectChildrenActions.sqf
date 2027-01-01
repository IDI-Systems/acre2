#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Generates the actions to disconnect a radio from a connector box. Stations are disconnected at the station.
 *
 * Arguments:
 * 0: Connector box <OBJECT>
 * 1: Player <OBJECT>
 *
 * Return Value:
 * Array of actions <ARRAY>
 *
 * Example:
 * [_box, player] call acre_sys_station_fnc_disconnectChildrenActions
 *
 * Public: No
 */

params ["_target"];

private _sockets = (_target getVariable [QGVAR(sockets), []]) select {(_x getVariable [QEGVAR(sys_gsa,connectedRadio), ""]) != ""};
_sockets apply {
    private _radioId = _x getVariable QEGVAR(sys_gsa,connectedRadio);
    private _action = [
        _radioId,
        [_radioId] call EFUNC(sys_core,getDescriptiveName),
        getText (configFile >> "CfgWeapons" >> BASECLASS(_radioId) >> "picture"),
        {
            params ["", "_player", "_socket"];

            [_player, _socket] call EFUNC(sys_gsa,disconnect);
        },
        {true},
        {},
        _x
    ] call ace_interact_menu_fnc_createAction;
    [_action, [], _target]
}
