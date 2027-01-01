#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets the antenna of a station, for it and for its relay. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Ground spike with mast or socket of a connector box, objNull for the station's own antenna <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, _socket] call acre_sys_station_fnc_setAntenna
 *
 * Public: No
 */

params ["_station", "_antenna"];

private _before = _station getVariable [QGVAR(antenna), objNull];
if (!isNull _before && {(_before getVariable [QGVAR(station), objNull]) == _station}) then {
    _before setVariable [QGVAR(station), objNull, true];
};

_station setVariable [QGVAR(antenna), _antenna, true];
_station setVariable [QGVAR(isConnected), !isNull _antenna];
_station setVariable [QGVAR(connectTries), 0];

private _component = OWN_ANTENNA;
private _height = OWN_ANTENNA_HEIGHT;
private _object = objNull;
if (!isNull _antenna) then {
    _antenna setVariable [QGVAR(station), _station, true];
    _component = [_antenna] call EFUNC(sys_gsa,getAntennaComponent);

    private _box = _antenna getVariable [QGVAR(box), objNull];
    if (isNull _box) then {
        _object = _antenna;
        _height = getNumber (configFile >> "CfgAcreComponents" >> _component >> "height");
    } else {
        _object = _box getVariable [QGVAR(tower), _box];
        _height = _box getVariable [QGVAR(height), DEFAULT_BOX_HEIGHT];
    };
};

[_station, [
    ["antenna", _component],
    ["antennaObject", _object],
    ["height", _height]
]] call EFUNC(sys_relay,addRelay);

[_station] call FUNC(createCable);
