#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Generates the actions to connect one of the player's radios to a connector box, as to a ground spike.
 *
 * Arguments:
 * 0: Connector box <OBJECT>
 * 1: Player <OBJECT>
 *
 * Return Value:
 * Array of actions <ARRAY>
 *
 * Example:
 * [_box, player] call acre_sys_station_fnc_connectChildrenActions
 *
 * Public: No
 */

params ["_target", "_player"];

private _sockets = _target getVariable [QGVAR(sockets), []];
private _index = _sockets findIf {[_x] call FUNC(isAntennaFree)};
if (_index == -1) exitWith {[]};

// The actions belong to the socket, not to the box
private _socket = _sockets select _index;
private _actions = [_player, _socket] call EFUNC(sys_gsa,connectChildrenActions);
_actions apply {
    _x params ["_action", "_children"];

    private _radioId = (_action select 6) select 0;
    _action set [3, {
        params ["", "", "_params"];
        _params params ["_radioId", "_socket"];

        [_socket, _radioId] call EFUNC(sys_gsa,connect);
    }];
    _action set [4, {
        params ["", "", "_params"];
        _params params ["_radioId", "_socket"];

        [_socket, _radioId] call EFUNC(sys_gsa,isRadioCompatible)
    }];
    _action set [6, [_radioId, _socket]];
    [_action, _children, _target]
}
