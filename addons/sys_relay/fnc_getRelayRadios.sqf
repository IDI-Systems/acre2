#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the radios of a relay: the one from its settings, otherwise those mounted in the racks of its rack object.
 *
 * Arguments:
 * 0: Relay <HASHMAP>
 *
 * Return Value:
 * Radio IDs in lower case <ARRAY>
 *
 * Example:
 * [_relay] call acre_sys_relay_fnc_getRelayRadios
 *
 * Public: No
 */

params ["_relay"];

private _radio = _relay get "radio";
if (_radio != "") exitWith {[toLowerANSI _radio]};

private _rackObject = _relay get "rackObject";
if (isNull _rackObject) exitWith {[]};

// An empty rack has "", a radio that is still being created only its base class
private _radios = ([_rackObject] call EFUNC(sys_rack,getVehicleRacks)) apply {toLowerANSI ([_x] call EFUNC(sys_rack,getMountedRadio))};
_radios select {"_id_" in _x}
