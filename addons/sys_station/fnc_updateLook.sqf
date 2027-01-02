#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Shows the size of a station and the radios in it. On the server, or in 3DEN.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station] call acre_sys_station_fnc_updateLook
 *
 * Public: No
 */

params ["_station"];

private _classes = [_station] call FUNC(getRadioClasses);
if (_classes isEqualTo []) exitWith {}; // The module has the same attributes, but no slots

private _hasSizes = isClass (configOf _station >> "AnimationSources" >> "size_1");
private _size = [_station] call FUNC(getSize);
private _radios = "true" configClasses (configFile >> QGVAR(radios));

private _fnc_show = {
    params ["_part", "_isShown"];

    if (is3DEN) then {
        _station animateSource [_part, parseNumber !_isShown, true];
    } else {
        _station animate [_part, parseNumber !_isShown, true];
    };
};

{
    private _number = _forEachIndex + 1;
    private _class = _x;

    if (_hasSizes) then {
        [format ["size_%1", _number], _number == _size] call _fnc_show;
        if (!is3DEN) then {
            [format ["door_%1_hide", _number], _number == _size] call _fnc_show; // Has the same source as the size
        };
    };

    [format ["mount_%1_empty", _number], _number <= _size && {_class == ""}] call _fnc_show;
    {
        [format ["mount_%1_%2", _number, getText (_x >> "mount")], _class == configName _x] call _fnc_show;
    } forEach _radios;
} forEach _classes;

if (is3DEN) exitWith {};

// Also for players who join later
private _jipId = _station getVariable [QGVAR(jipId), ""];
if (_jipId == "") then {
    GVAR(nextJipId) = GVAR(nextJipId) + 1;
    _jipId = format [QGVAR(radios_%1), GVAR(nextJipId)];
    _station setVariable [QGVAR(jipId), _jipId];
    [QGVAR(showRadios), [_station, _classes], _jipId] call CBA_fnc_globalEventJIP;
    [_jipId, _station] call CBA_fnc_removeGlobalEventJIP;
} else {
    [QGVAR(showRadios), [_station, _classes], _jipId] call CBA_fnc_globalEventJIP;
};

// The plug is at another height on each size
if (_station getVariable [QGVAR(cable), []] isNotEqualTo []) then {
    [_station] call FUNC(createCable);
};
