#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Changes the quality or the options of a voice link. What is not given stays as it is.
 * Can be called on any machine, the effect is global. Unknown and removed links are ignored.
 *
 * Arguments:
 * 0: Link ID <STRING>
 * 1: Quality from 0 to 1, one for all or an array in the order of the units. Empty array to keep it <NUMBER, ARRAY> (default: [])
 * 2: Options, see acre_api_fnc_createVoiceLink <HASHMAP> (default: empty)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_linkId, 0.4] call acre_api_fnc_updateVoiceLink
 * [_linkId, [], createHashMapFromArray [["volume", 0.5]]] call acre_api_fnc_updateVoiceLink
 *
 * Public: Yes
 */

params [
    ["_linkId", "", [""]],
    ["_quality", [], [0, []]],
    ["_options", createHashMap, [createHashMap]]
];

private _changes = [_quality, _options] call EFUNC(sys_link,parseChanges);
if (count _changes == 0) exitWith {};

[QEGVAR(sys_link,update), [_linkId, _changes]] call CBA_fnc_serverEvent;
