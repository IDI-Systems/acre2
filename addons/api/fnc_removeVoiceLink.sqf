#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Removes a voice link. Can be called on any machine, the effect is global. Unknown links are ignored.
 *
 * Arguments:
 * 0: Link ID <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_linkId] call acre_api_fnc_removeVoiceLink
 *
 * Public: Yes
 */

params [["_linkId", "", [""]]];

[QEGVAR(sys_link,remove), [_linkId]] call CBA_fnc_serverEvent;
