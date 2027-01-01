#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Returns the current state of a loudspeaker: "outputs" (objects and positions), "sources", "range", "volume", "quality", "angle" and "direction" (length 1, empty for the front of an object).
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 *
 * Return Value:
 * Copy of the loudspeaker, empty if there is no such loudspeaker <HASHMAP>
 *
 * Example:
 * [_loudspeakerId] call acre_api_fnc_getLoudspeaker
 *
 * Public: Yes
 */

params [["_loudspeakerId", "", [""]]];

+(EGVAR(sys_link,loudspeakers) getOrDefault [_loudspeakerId, createHashMap])
