#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Sets who is heard from a loudspeaker. Can be called on any machine, the effect is global. Unknown and removed loudspeakers are ignored.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 * 1: Sources, units that are heard. Empty array to switch it off <OBJECT, ARRAY> (default: [])
 *
 * Return Value:
 * None
 *
 * Example:
 * [_loudspeakerId, [announcer]] call acre_api_fnc_setLoudspeakerSource
 * [_loudspeakerId, []] call acre_api_fnc_setLoudspeakerSource
 *
 * Public: Yes
 */

params [
    ["_loudspeakerId", "", [""]],
    ["_sources", [], [objNull, []]]
];

private _changes = createHashMapFromArray [["sources", [_sources] call EFUNC(sys_link,parseSources)]];
[QEGVAR(sys_link,updateLoudspeaker), [_loudspeakerId, _changes]] call CBA_fnc_serverEvent;
