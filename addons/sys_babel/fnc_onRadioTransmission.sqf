#include "script_component.hpp"
/*
 * Author: Zorn
 * A remote unit started a radio transmission: adds it to the radio HUD list, together with the own radios
 * that receive it. Same check ACRE does in its remoteStartSpeaking (sys_modes checkAvailability: own radios
 * on the transmitter's channel and switched on). Signal strength is not checked.
 * A radio this client has no data for (e.g. while joining) has no receivers: ACRE sends the speaking event before
 * it checks the radio, and checkAvailability throws a script error for such a radio.
 *
 * Arguments:
 * 0: Speaking unit <OBJECT>
 * 1: Transmitting radio ID <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_unit, "ACRE_PRC152_ID_3"] call acre_sys_babel_fnc_onRadioTransmission
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_radioId", "", [""]]];

if (isNull _unit) exitWith {};

// own radios that receive the transmission
private _receivers = [];
if (_radioId isNotEqualTo "" && {[_radioId] call EFUNC(sys_data,isRadioInitialized)}) then {
    private _ownRadios = ([] call EFUNC(sys_data,getPlayerRadioList)) select {[_x] call EFUNC(sys_data,isRadioInitialized)};
    if (_ownRadios isEqualTo []) exitWith {};
    private _found = [[_radioId], _ownRadios, false] call EFUNC(sys_modes,checkAvailability);
    _receivers = (_found param [0, []]) param [1, []];
};

// one entry per unit: [unit, transmitting radio, receiving own radios, until]
// until: the stop event sets the linger time, the timeout only matters if that event never comes
private _index = GVAR(radioTransmissions) findIf {(_x select 0) isEqualTo _unit};
private _entry = [_unit, _radioId, _receivers, CBA_missionTime + SPEAKING_TIMEOUT];
if (_index isEqualTo -1) then {
    GVAR(radioTransmissions) pushBack _entry;
} else {
    GVAR(radioTransmissions) set [_index, _entry];
};
