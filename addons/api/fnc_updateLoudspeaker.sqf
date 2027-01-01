#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Changes the options of a loudspeaker. What is not given stays as it is.
 * Can be called on any machine, the effect is global. Unknown and removed loudspeakers are ignored.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 * 1: Options, see acre_api_fnc_createLoudspeaker <HASHMAP> (default: empty)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_loudspeakerId, createHashMapFromArray [["range", 300], ["volume", 0.5]]] call acre_api_fnc_updateLoudspeaker
 *
 * Public: Yes
 */

params [
    ["_loudspeakerId", "", [""]],
    ["_options", createHashMap, [createHashMap]]
];

private _changes = [_options] call EFUNC(sys_link,parseLoudspeakerOptions);
if (count _changes == 0) exitWith {};

[QEGVAR(sys_link,updateLoudspeaker), [_loudspeakerId, _changes]] call CBA_fnc_serverEvent;
