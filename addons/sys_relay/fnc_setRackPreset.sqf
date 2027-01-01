#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Gives the rack object of a relay the preset of the relay. It counts for radios that are created afterwards.
 *
 * Arguments:
 * 0: Relay <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_relay] call acre_sys_relay_fnc_setRackPreset
 *
 * Public: No
 */

params ["_relay"];

private _rackObject = _relay get "rackObject";
private _preset = _relay get "preset";

if (!isNull _rackObject && {_preset != ""}) then {
    [_rackObject, _preset] call EFUNC(api,setVehicleRacksPreset);
};
