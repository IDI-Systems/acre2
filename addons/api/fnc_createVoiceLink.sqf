#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Connects units by voice without radios. They hear each other at any distance with the radio effect, direct speech is not affected.
 * Can be called on any machine, the effect is global. The link exists on the other machines (and in the getters) once "acre_voiceLinkCreated" is raised.
 *
 * Options (all optional):
 * - "volume": Volume from 0 to 1 <NUMBER> (default: 1)
 * - "spatial": Ear, "left", "right" or "center" for both (not case-sensitive), one for all or an array with one per unit <STRING, ARRAY> (default: "center")
 * - "speakers": Units that are heard <ARRAY> (default: all units)
 * - "listeners": Units that hear the others <ARRAY> (default: all units)
 *
 * Arguments:
 * 0: At least two units <ARRAY>
 * 1: Quality from 0 (silent) to 1 (clear), one for all or an array with what each unit receives <NUMBER, ARRAY> (default: 1)
 * 2: Options <HASHMAP> (default: empty)
 *
 * Return Value:
 * Link ID, "" if there are not enough units <STRING>
 *
 * Example:
 * [[unit1, unit2], 0.8] call acre_api_fnc_createVoiceLink
 * [[pilot, soldier1, soldier2], 1, createHashMapFromArray [["speakers", [pilot]]]] call acre_api_fnc_createVoiceLink
 *
 * Public: Yes
 */

params [
    ["_units", [], [[]]],
    ["_quality", 1, [0, []]],
    ["_options", createHashMap, [createHashMap]]
];

if (_units findIf {!(_x isEqualType objNull) || {isNull _x}} != -1 || {count (_units arrayIntersect _units) != count _units} || {count _units < 2}) exitWith {
    ERROR_1("A voice link needs at least two different units, but got %1.",_units);
    ""
};

private _linkId = format ["acre_link_%1_%2", clientOwner, EGVAR(sys_link,nextId)];
EGVAR(sys_link,nextId) = EGVAR(sys_link,nextId) + 1;

[QEGVAR(sys_link,create), [_linkId, +_units, [_quality, _options] call EFUNC(sys_link,parseChanges)]] call CBA_fnc_serverEvent;

_linkId
