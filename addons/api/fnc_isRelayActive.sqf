#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks whether an object is a relay that is switched on and not destroyed.
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Active <BOOL>
 *
 * Example:
 * [tower1] call acre_api_fnc_isRelayActive
 *
 * Public: Yes
 */

params [["_object", objNull, [objNull]]];

[_object] call EFUNC(sys_relay,isRelayActive)
