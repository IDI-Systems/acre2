#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Takes the unit of a leaving player out of all voice links and loudspeakers. A link with fewer than two units left is removed. Server only.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [unit1] call acre_sys_link_fnc_handleDisconnect
 *
 * Public: No
 */

params ["_unit"];

private _links = GVAR(links);
{
    private _link = +(_links get _x);
    private _index = (_link get "units") find _unit;

    if (_index != -1) then {
        (_link get "units") deleteAt _index;
        (_link get "quality") deleteAt _index;
        (_link get "spatial") deleteAt _index;
        {
            _link set [_x, (_link get _x) - [_unit]];
        } forEach ["speakers", "listeners"];

        if (count (_link get "units") < 2) then {
            [_x, "disconnected"] call FUNC(serverRemove);
        } else {
            [QGVAR(state), [_x, _link], _x] call CBA_fnc_globalEventJIP;
        };
    };
} forEach keys _links;

{
    private _sources = GVAR(loudspeakers) get _x get "sources";
    [_x, createHashMapFromArray [["sources", _sources - [_unit]]]] call FUNC(serverUpdateLoudspeaker);
} forEach keys GVAR(loudspeakers);
