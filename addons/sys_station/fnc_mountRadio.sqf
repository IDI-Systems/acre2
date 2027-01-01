#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Puts a radio of the local player into the rack that was made for it.
 *
 * Arguments:
 * 0: Unique rack ID <STRING>
 * 1: Unique radio ID <STRING>
 * 2: Player <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_vrc110_id_1", "acre_prc152_id_1", player] call acre_sys_station_fnc_mountRadio
 *
 * Public: No
 */

[{
    params ["_rackId"];

    [_rackId] call EFUNC(sys_radio,radioExists)
}, {
    params ["_rackId", "_radioId", "_unit"];

    if (alive _unit && {_radioId in (([] call EFUNC(api,getCurrentRadioList)) apply {toLowerANSI _x})}) then {
        [_rackId, _radioId, _unit] call EFUNC(sys_rack,mountRadio);
    } else {
        [QEGVAR(sys_rack,radioMounted), [_rackId, ""]] call CBA_fnc_serverEvent;
    };
}, _this, 10, {
    params ["_rackId"];

    [QEGVAR(sys_rack,radioMounted), [_rackId, ""]] call CBA_fnc_serverEvent;
}] call CBA_fnc_waitUntilAndExecute;
