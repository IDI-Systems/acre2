#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Removes a loudspeaker. Can be called on any machine, the effect is global. Unknown loudspeakers are ignored.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_loudspeakerId] call acre_api_fnc_removeLoudspeaker
 *
 * Public: Yes
 */

params [["_loudspeakerId", "", [""]]];

[QEGVAR(sys_link,removeLoudspeaker), [_loudspeakerId]] call CBA_fnc_serverEvent;
