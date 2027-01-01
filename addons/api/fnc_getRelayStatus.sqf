#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the state of a relay. Only on machines with a player, as others don't know the radios.
 *
 * Status:
 * "active": Switched on and not destroyed <BOOL>
 * "works": Can forward something right now <BOOL>
 * "behaviour": What relays forward, the same for all of them: "all" or "selected" <STRING>
 * "frequencies": Lowest and highest frequency in MHz it forwards, per radio <ARRAY>
 * "radios": IDs of its radios <ARRAY>
 * "antenna": Class of the antenna <STRING>
 * "height": Height of the antenna in m <NUMBER>
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Status, empty if the object isn't a relay <HASHMAP>
 *
 * Example:
 * [tower1] call acre_api_fnc_getRelayStatus
 *
 * Public: Yes
 */

if (canSuspend) exitWith {[FUNC(getRelayStatus), _this] call CBA_fnc_directCall};

params [["_object", objNull, [objNull]]];

[_object] call EFUNC(sys_relay,getRelayStatus)
