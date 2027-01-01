#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Calculates the signal strength between two antennas at any position, without the need for radios.
 * The calculation runs in the extension, the result is passed to the callback once it is done.
 * All calculations, including those for ongoing transmissions, share one queue. Avoid sending many requests at once.
 * A custom signal function (acre_api_fnc_setCustomSignalFunc) is not applied.
 * Must be called on a machine with an interface, after the map has been loaded by ACRE2.
 *
 * Arguments:
 * 0: Frequency in MHz <NUMBER>
 * 1: Transmitter power in mW <NUMBER>
 * 2: Transmitting antenna in format [antenna classname, position ASL, direction vector] <ARRAY>
 * 3: Receiving antenna in format [antenna classname, position ASL, direction vector] <ARRAY>
 * 4: Callback, executed unscheduled with [signal strength in dBm (-1000 if there is no usable path), callback arguments] <CODE>
 * 5: Callback arguments <ANY> (default: [])
 * 6: Signal model (-1: Current setting, 0: Arcade, 1: LOS Simple, 2: LOS Multipath, 3: Longley-Rice) <NUMBER> (default: -1)
 *
 * Return Value:
 * Calculation requested <BOOL>
 *
 * Example:
 * [60, 5000, ["ACRE_123CM_VHF_TNC", eyePos player, vectorDir player], ["ACRE_123CM_VHF_TNC", getPosASL hq, vectorDir hq], {params ["_signal", "_args"]; _args params ["_name"]; systemChat format ["%1: %2 dBm", _name, _signal]}, ["HQ"]] call acre_api_fnc_calculateSignal
 *
 * Public: Yes
 */

params [
    ["_frequency", 0, [0]],
    ["_power", 0, [0]],
    ["_transmitter", [], [[]], 3],
    ["_receiver", [], [[]], 3],
    ["_callback", {}, [{}]],
    ["_callbackArgs", []],
    ["_model", -1, [0]]
];

if (_frequency <= 0 || _power <= 0 || _callback isEqualTo {}) exitWith {
    WARNING_1("Invalid frequency, power or callback: %1",_this);
    false
};

if (!hasInterface || {!(missionNamespace getVariable ["ACRE_MAP_LOADED", false])}) exitWith {
    WARNING("Signal can only be calculated with an interface and after the map has been loaded.");
    false
};

// Data for a side: classname in config case (as known by the extension), position, direction
private _fnc_parseAntenna = {
    params [["_class", "", [""]], ["_position", [], [[]], 3], ["_direction", [], [[]], 3]];
    private _config = configFile >> "CfgAcreComponents" >> _class;
    if (_class == "" || {getNumber (_config >> "type") != ACRE_COMPONENT_ANTENNA} || _position isEqualTo [] || _direction isEqualTo [] || {vectorMagnitude _direction == 0}) exitWith {[]};
    [_position, _direction, configName _config]
};

private _txData = _transmitter call _fnc_parseAntenna;
private _rxData = _receiver call _fnc_parseAntenna;

if (_txData isEqualTo [] || _rxData isEqualTo []) exitWith {
    WARNING_2("Invalid antenna data: %1 - %2",_transmitter,_receiver);
    false
};

if (_model == -1) then {
    _model = EGVAR(sys_signal,signalModel);
};

// Same fallback as the default signal calculation (LOS Multipath)
if !(_model in [0, 1, 2, 3]) then {
    _model = 2;
};

// Unscheduled, the result could otherwise arrive before the callback is stored
isNil {
    [
        "process_signal",
        [_model, QGVAR(calculateSignal)] + _txData + _rxData + [
            _frequency,
            _power,
            EGVAR(sys_signal,terrainScaling),
            diag_tickTime,
            ACRE_SIGNAL_DEBUGGING,
            EGVAR(sys_signal,omnidirectionalRadios)
        ],
        2,
        {
            params ["_args", "_result"];
            _args params ["_callback", "_callbackArgs"];

            // No result if the extension does not know an antenna, 9000 if the result was not a finite number
            private _signal = _result param [1, -1000];
            if (_signal < -900 || {_signal >= 9000}) then {
                _signal = -1000;
            };

            [_signal, _callbackArgs] call _callback;
        },
        [_callback, _callbackArgs]
    ] call EFUNC(sys_core,callExt);
};

true
