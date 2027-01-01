#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Returns the current state of a voice link: "units", "quality" and "spatial" (one per unit), "volume", "speakers" and "listeners".
 *
 * Arguments:
 * 0: Link ID <STRING>
 *
 * Return Value:
 * Copy of the link, empty if there is no such link <HASHMAP>
 *
 * Example:
 * [_linkId] call acre_api_fnc_getVoiceLink
 *
 * Public: Yes
 */

params [["_linkId", "", [""]]];

+(EGVAR(sys_link,links) getOrDefault [_linkId, createHashMap])
