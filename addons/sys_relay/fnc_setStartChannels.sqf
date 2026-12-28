#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sets the channels of the radios of a relay tower, on the machine that has set up its racks. Waits until all radios are there.
 *
 * Arguments:
 * 0: Terminal <OBJECT>
 * 1: Channel of each radio <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_terminal, [1, 2, 3]] call acre_sys_relay_fnc_setStartChannels
 *
 * Public: No
 */

params ["_terminal", "_channels"];

private _fnc_getRadios = {
    params ["_terminal"];
    ([_terminal] call EFUNC(sys_rack,getVehicleRacks)) apply {[_x] call EFUNC(sys_rack,getMountedRadio)}
};

[{
    params ["_terminal", "", "_fnc_getRadios"];

    isNull _terminal || {
        private _radios = [_terminal] call _fnc_getRadios;
        _radios isNotEqualTo [] && {_radios findIf {!("_id_" in toLowerANSI _x)} == -1}
    }
}, {
    params ["_terminal", "_channels", "_fnc_getRadios"];

    {
        private _last = count ([_x, "getState", "channels"] call EFUNC(sys_data,dataEvent));
        [_x, round (_channels select _forEachIndex) max 1 min _last] call EFUNC(api,setRadioChannel);
    } forEach ([_terminal] call _fnc_getRadios);
}, [_terminal, _channels, _fnc_getRadios], START_CHANNELS_TIMEOUT, {
    WARNING_1("The radios of the relay terminal %1 were not ready in time, they keep their channels",_this select 0);
}] call CBA_fnc_waitUntilAndExecute;
