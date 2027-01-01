#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gets the settings of a station or connector box that Zeus can change.
 *
 * Arguments:
 * 0: Station or connector box <OBJECT>
 *
 * Return Value:
 * Settings in format [variable, name, [value, name] of each choice ([] for a text), value] <ARRAY>
 *
 * Example:
 * [_station] call acre_sys_station_fnc_getEditLines
 *
 * Public: No
 */

params ["_object"];

private _radios = [_object] call FUNC(getRadioClasses);
private _config = configOf _object >> "Attributes";
(configProperties [_config, "isClass _x"]) apply {
    private _name = configName _x;
    private _isNumber = getText (_x >> "typeName") == "NUMBER";
    private _choices = ("true" configClasses (_x >> "Values")) apply {
        [[getText (_x >> "value"), getNumber (_x >> "value")] select _isNumber, getText (_x >> "name")]
    };
    private _value = _object getVariable [_name, call compile getText (_x >> "defaultValue")];

    // Players may have changed the radios
    private _slot = [1, 2, 3, 4, 5] findIf {format [QGVAR(radio%1), _x] == _name};
    if (_slot != -1) then {
        _value = _radios param [_slot, ""];
    };

    [_name, getText (_x >> "displayName"), _choices, _value]
}
