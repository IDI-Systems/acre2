#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Changes the settings of a voice link and publishes it if something is different. Server only.
 *
 * Arguments:
 * 0: Link ID <STRING>
 * 1: Settings to change, see acre_sys_link_fnc_parseChanges <HASHMAP>
 * 2: Link that is about to be created, published in any case (default: nil) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_link_2_0", createHashMapFromArray [["volume", 0.5]]] call acre_sys_link_fnc_serverUpdate
 *
 * Public: No
 */

params ["_linkId", "_changes", "_newLink"];
TRACE_1("serverUpdate",_this);

private _links = GVAR(links);

// Unknown or already removed, a late update must not bring a link back
if (isNil "_newLink" && {!(_linkId in _links)}) exitWith {};

private _publish = !isNil "_newLink";
private _link = if (_publish) then {_newLink} else {+(_links get _linkId)};
private _units = _link get "units";

{
    private _old = _link get _x;
    private _new = _y;
    private _changed = false;

    switch (_x) do {
        case "quality": {
            if (_new isEqualType 0) then {
                _new = _units apply {_y};
            };
            if (count _new == count _units) then {
                {
                    // The ends always count, otherwise a link could stay slightly audible
                    private _difference = abs (_x - (_old select _forEachIndex));
                    if (_difference >= MIN_QUALITY_CHANGE || {_difference > 0 && _x in [0, 1]}) exitWith {
                        _changed = true;
                    };
                } forEach _new;
            } else {
                WARNING_3("Voice link %1 has %2 units, but got %3 quality values",_linkId,count _units,count _new);
            };
        };
        case "spatial": {
            if (_new isEqualType "") then {
                _new = _units apply {_y};
            };
            if (count _new == count _units) then {
                _changed = _new isNotEqualTo _old;
            } else {
                WARNING_3("Voice link %1 has %2 units, but got %3 ears",_linkId,count _units,count _new);
            };
        };
        case "speakers";
        case "listeners": {
            _new = _units select {_x in _new};
            _changed = _new isNotEqualTo _old;
        };
        default {
            _changed = _new isNotEqualTo _old;
        };
    };

    if (_changed) then {
        _link set [_x, _new];
        _publish = true;
    };
} forEach _changes;

if (_publish) then {
    // The complete link under the same JIP ID, so a joining client gets exactly the current state
    [QGVAR(state), [_linkId, _link], _linkId] call CBA_fnc_globalEventJIP;
};
