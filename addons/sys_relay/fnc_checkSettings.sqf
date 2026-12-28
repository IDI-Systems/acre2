#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks the settings of a relay. Unknown ones and those with an invalid value are left out, with a warning.
 *
 * Arguments:
 * 0: Settings, see acre_api_fnc_addRelay <HASHMAP or ARRAY>
 *
 * Return Value:
 * Valid settings <HASHMAP>
 *
 * Example:
 * [[["height", 12]]] call acre_sys_relay_fnc_checkSettings
 *
 * Public: No
 */

params ["_settings"];

if (_settings isEqualType []) then {
    _settings = createHashMapFromArray (_settings select {_x isEqualTypeParams ["", nil] && {count _x == 2}});
};

private _defaults = createHashMapFromArray [
    ["active", true],
    ["antenna", ""],
    ["channels", []],
    ["height", 0],
    ["power", 0],
    ["powerFactor", 0],
    ["preset", ""],
    ["radio", ""],
    ["rackObject", objNull],
    ["terminal", objNull] // Internal, see fnc_createTerminal
];

private _valid = createHashMap;
{
    private _isValid = !isNil "_y" && {_x in _defaults} && {_y isEqualType (_defaults get _x)} && {
        switch (_x) do {
            case "antenna": {isClass (configFile >> "CfgAcreComponents" >> _y)};
            case "channels": {_y isEqualTypeAll 0 || {_y isEqualTo []}};
            case "power";
            case "powerFactor": {_y > 0};
            default {true};
        }
    };

    if (_isValid) then {
        _valid set [_x, if (_x == "channels") then {_y apply {round _x}} else {_y}];
    } else {
        WARNING_1("Unknown relay setting or invalid value: %1",_x);
    };
} forEach _settings;

_valid
