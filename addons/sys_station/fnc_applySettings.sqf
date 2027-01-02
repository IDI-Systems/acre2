#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Changes settings of a station or connector box during the mission. A new preset is only used for radios created after that. Server only.
 *
 * Arguments:
 * 0: Station or connector box <OBJECT>
 * 1: Changed settings in format [variable, value] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, [["acre_sys_station_radio2", "ACRE_PRC152"], ["acre_sys_station_channel2", 5]]] call acre_sys_station_fnc_applySettings
 *
 * Public: No
 */

params ["_object", "_changes"];

if (!alive _object) exitWith {};

{
    _x params ["_name", "_value"];

    if (_name == QGVAR(mode)) then {
        [_object, _value] call FUNC(setMode);
    } else {
        _object setVariable [_name, _value, true];
    };
} forEach _changes;

if (_object in GVAR(boxes)) exitWith {
    [_object] call FUNC(updateBox);
};
if !(_object in GVAR(stations)) exitWith {};

private _names = _changes apply {_x select 0};
if (QGVAR(preset) in _names) then {
    [_object, [["preset", _object getVariable QGVAR(preset)]]] call EFUNC(sys_relay,addRelay);
};

private _players = ([] call CBA_fnc_players) select {[_x] call EFUNC(sys_relay,isPlayerReady)};
for "_i" from 1 to SLOT_COUNT(_object) do {
    private _class = _object getVariable [format [QGVAR(radio%1), _i], ["", DEFAULT_RADIO(_object)] select (_i == 1)];
    private _channel = _object getVariable [format [QGVAR(channel%1), _i], _i];
    private _radioId = ((_object getVariable QGVAR(slots)) select (_i - 1)) select SLOT_RADIO;

    if (format [QGVAR(radio%1), _i] in _names) then {
        [_object, _i - 1, _class, _channel] call FUNC(addJob);
    } else {
        if (format [QGVAR(channel%1), _i] in _names && {_radioId != ""} && {_players isNotEqualTo []}) then {
            [QEGVAR(sys_relay,setRadioChannel), [_object, _radioId, _channel], _players select 0] call CBA_fnc_targetEvent;
        };
    };
};
