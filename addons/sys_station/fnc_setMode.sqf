#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets what a station does: relay, or be used by players like a shared radio. Server only, so that the last of several
 * requests counts for everyone.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Mode, "relay" or "operator" <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, "operator"] call acre_sys_station_fnc_setMode
 *
 * Public: No
 */

params ["_station", "_mode"];

if (!alive _station || {!(_mode in [MODE_RELAY, MODE_OPERATOR])} || {getNumber (configOf _station >> QGVAR(hasModes)) != 1}) exitWith {};
if ((_station getVariable [QGVAR(mode), MODE_RELAY]) == _mode) exitWith {};

private _isRelay = _mode == MODE_RELAY;
_station setVariable [QGVAR(mode), _mode, true];
_station setVariable [QEGVAR(sys_rack,relayOnly), _isRelay, true];
[_station, _isRelay] call EFUNC(sys_relay,setRelayActive);

if (_isRelay) then {
    [QGVAR(stopUsing), [_station]] call CBA_fnc_globalEvent;
};
