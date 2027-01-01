#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Checks the options of a loudspeaker and brings them into the form the server works with.
 *
 * Arguments:
 * 0: Options, see acre_api_fnc_createLoudspeaker <HASHMAP>
 *
 * Return Value:
 * Settings to change, unusable ones are left out <HASHMAP>
 *
 * Example:
 * [createHashMapFromArray [["range", 150]]] call acre_sys_link_fnc_parseLoudspeakerOptions
 *
 * Public: No
 */

params ["_options"];

private _changes = createHashMap;

{
    private _name = _x;
    private _value = _y;

    switch (_name) do {
        case "range";
        case "volume";
        case "quality";
        case "angle": {
            if !(_value isEqualType 0) exitWith {
                WARNING_2("Loudspeaker option %1 has to be a number, but got %2",_name,_value);
            };

            private _limits = switch (_name) do {
                case "range": {[1, 1e5]};
                case "angle": {[0, 360]};
                default {[0, 1]};
            };
            private _limited = (_limits select 0) max _value min (_limits select 1);
            if (_limited != _value) then {
                WARNING_3("Loudspeaker option %1 was changed from %2 to %3",_name,_value,_limited);
            };
            _changes set [_name, _limited];
        };
        case "direction": {
            // An empty array is the default, the front of an object
            if (_value isEqualTo []) exitWith {
                _changes set [_name, []];
            };
            if !(_value isEqualType [] && {_value isEqualTypeArray [0, 0, 0]} && {vectorMagnitude _value > 0}) exitWith {
                WARNING_1("Loudspeaker option direction has to be a vector, but got %1",_value);
            };
            _changes set [_name, vectorNormalized _value];
        };
        default {
            WARNING_1("Unknown loudspeaker option %1",_name);
        };
    };
} forEach _options;

_changes
