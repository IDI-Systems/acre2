#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Generates the actions to put one of the player's radios into a station.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Player <OBJECT>
 *
 * Return Value:
 * Array of actions <ARRAY>
 *
 * Example:
 * [_station, player] call acre_sys_station_fnc_mountChildrenActions
 *
 * Public: No
 */

params ["_target"];

if (([_target] call FUNC(getFreeSlot)) == -1) exitWith {[]};

private _radios = ([] call EFUNC(api,getCurrentRadioList)) select {isClass (configFile >> QGVAR(radios) >> BASECLASS(_x))};
_radios apply {
    private _action = [
        _x,
        [_x] call EFUNC(sys_core,getDescriptiveName),
        getText (configFile >> "CfgWeapons" >> BASECLASS(_x) >> "picture"),
        {
            params ["_target", "_player", "_radioId"];

            [QGVAR(requestMount), [_target, toLowerANSI _radioId, _player]] call CBA_fnc_serverEvent;
        },
        {true},
        {},
        _x
    ] call ace_interact_menu_fnc_createAction;
    [_action, [], _target]
}
