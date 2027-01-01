#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets a radio in a rack of a relay to its channel. A radio that doesn't have this channel is switched off, and on again once it gets one
 * that it has. Has to run on the machine of a player.
 *
 * Arguments:
 * 0: Object with the racks <OBJECT>
 * 1: Unique radio ID <STRING>
 * 2: Channel, or the frequency in MHz for a radio that is tuned by hand <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_terminal, "acre_prc117f_id_1", 2] call acre_sys_relay_fnc_setRadioChannel
 *
 * Public: No
 */

params ["_rackObject", "_radioId", "_channel"];

private _isSet = if (BASECLASS(_radioId) in HAND_TUNED_RADIOS) then {
    [_radioId, _channel] call FUNC(tuneRadio)
} else {
    _channel = round _channel;
    private _exists = _channel >= 1 && {_channel <= count ([_radioId, "getState", "channels"] call EFUNC(sys_data,dataEvent))};
    if (_exists) then {
        [_radioId, _channel] call EFUNC(api,setRadioChannel);
    };
    _exists
};

private _switchedOff = +(_rackObject getVariable [QGVAR(switchedOff), []]);
if (_isSet) then {
    if (_radioId in _switchedOff) then {
        [_radioId, "setOnOffState", 1] call EFUNC(sys_data,dataEvent);
        _rackObject setVariable [QGVAR(switchedOff), _switchedOff - [_radioId], true];
    };
} else {
    WARNING_2("Relay radio %1 has no channel or frequency %2 and is switched off",_radioId,_channel);
    if (([_radioId, "getOnOffState"] call EFUNC(sys_data,dataEvent)) isEqualTo 1) then {
        [_radioId, "setOnOffState", 0] call EFUNC(sys_data,dataEvent);
        _switchedOff pushBackUnique _radioId;
        _rackObject setVariable [QGVAR(switchedOff), _switchedOff, true];
    };
};
