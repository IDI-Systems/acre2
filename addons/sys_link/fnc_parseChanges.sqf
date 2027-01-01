#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Checks the changeable settings of a voice link and brings them into the form the server works with.
 *
 * Arguments:
 * 0: Quality for all units, or one per unit in the order of the units. Empty array for no change <NUMBER, ARRAY>
 * 1: Options, see acre_api_fnc_createVoiceLink <HASHMAP>
 *
 * Return Value:
 * Settings to change, unusable ones are left out <HASHMAP>
 *
 * Example:
 * [0.5, createHashMap] call acre_sys_link_fnc_parseChanges
 *
 * Public: No
 */

params ["_quality", "_options"];

private _changes = createHashMap;

if (_quality isEqualType 0) then {
    _changes set ["quality", 0 max _quality min 1];
} else {
    if (_quality isNotEqualTo [] && {_quality isEqualTypeAll 0}) then {
        _changes set ["quality", _quality apply {0 max _x min 1}];
    };
};

private _volume = _options getOrDefault ["volume", ""];
if (_volume isEqualType 0) then {
    _changes set ["volume", 0 max _volume min 1];
};

// One for all units, or one per unit in the order of the units
private _spatial = _options getOrDefault ["spatial", []];
private _forAll = !(_spatial isEqualType []);
if (_forAll) then {
    _spatial = [_spatial];
};
_spatial = _spatial apply {if (_x isEqualType "") then {toLowerANSI _x} else {""}};
if (_spatial isNotEqualTo [] && {_spatial findIf {!(_x in EARS)} == -1}) then {
    _changes set ["spatial", [_spatial, _spatial select 0] select _forAll];
};

{
    private _units = _options getOrDefault [_x, ""];
    if (_units isEqualType []) then {
        _changes set [_x, _units select {_x isEqualType objNull && {!isNull _x}}];
    };
} forEach ["speakers", "listeners"];

_changes
