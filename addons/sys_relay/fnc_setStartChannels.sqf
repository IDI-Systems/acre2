#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets the channels of the radios in the racks of a relay, on the machine of a player. Waits until all radios are there.
 * A radio that doesn't have its channel is switched off, with a warning. A later call with a channel it has switches it on again.
 *
 * Arguments:
 * 0: Rack object <OBJECT>
 * 1: Channel of each radio, in their order. Radios without one keep theirs <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_terminal, [1, 2, 3]] call acre_sys_relay_fnc_setStartChannels
 *
 * Public: No
 */

params ["_rackObject", "_channels"];

// "" for an empty rack, only the base class for a radio that is still being created, nil for a rack this machine doesn't know yet
private _fnc_getMounted = {
    params ["_rackObject"];
    ([_rackObject] call EFUNC(sys_rack,getVehicleRacks)) apply {
        private _radio = [_x, "getState", "mountedRadio"] call EFUNC(sys_data,dataEvent);
        if (isNil "_radio") then {"pending"} else {toLowerANSI _radio}
    }
};

[{
    params ["_rackObject", "", "_fnc_getMounted"];

    isNull _rackObject || {
        private _mounted = [_rackObject] call _fnc_getMounted;
        _mounted isNotEqualTo [] && {_mounted findIf {_x != "" && {!("_id_" in _x)}} == -1}
    }
}, {
    params ["_rackObject", "_channels", "_fnc_getMounted"];

    if (isNull _rackObject) exitWith {};

    {
        if (_forEachIndex >= count _channels) exitWith {};

        [_rackObject, _x, _channels select _forEachIndex] call FUNC(setRadioChannel);
    } forEach (([_rackObject] call _fnc_getMounted) select {_x != ""});
}, [_rackObject, _channels, _fnc_getMounted], START_CHANNELS_TIMEOUT, {
    WARNING_1("The radios of the relay racks on %1 were not ready in time, they keep their channels",_this select 0);
}] call CBA_fnc_waitUntilAndExecute;
