#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Creates a loudspeaker that plays the voice of its sources in 3D for everybody nearby. Without sources it is silent, they can be set at any time with acre_api_fnc_setLoudspeakerSource.
 * Can be called on any machine, the effect is global. The loudspeaker exists on the other machines (and in the getter) once "acre_loudspeakerCreated" is raised.
 *
 * Options (all optional):
 * - "range": Distance in meters at which it is barely audible <NUMBER> (default: 50)
 * - "volume": Volume from 0 to 1 <NUMBER> (default: 1)
 * - "quality": Quality from 0 (silent) to 1 (clear) <NUMBER> (default: 1)
 * - "angle": Opening angle in degrees in which it has its full volume, 360 for all directions <NUMBER> (default: 360)
 * - "direction": Where an angle below 360 points, relative to an object, a world vector for a position <ARRAY> (default: front of the object)
 *
 * Arguments:
 * 0: Where it is heard, an object, a position (ASL) or an array of both <OBJECT, ARRAY>
 * 1: Sources, units that are heard <OBJECT, ARRAY> (default: [])
 * 2: Options <HASHMAP> (default: empty)
 *
 * Return Value:
 * Loudspeaker ID, "" if there is no usable object or position <STRING>
 *
 * Example:
 * [speaker1, announcer] call acre_api_fnc_createLoudspeaker
 * [[speaker1, getPosASL tower], [], createHashMapFromArray [["range", 150]]] call acre_api_fnc_createLoudspeaker
 * [helicopter, pilot, createHashMapFromArray [["range", 300], ["angle", 120], ["direction", [0, 0, -1]]]] call acre_api_fnc_createLoudspeaker
 *
 * Public: Yes
 */

params [
    ["_outputs", [], [objNull, []]],
    ["_sources", [], [objNull, []]],
    ["_options", createHashMap, [createHashMap]]
];

private _fnc_isPosition = {_this isEqualType [] && {_this isEqualTypeArray [0, 0, 0]}};

if (_outputs isEqualType objNull || {_outputs call _fnc_isPosition}) then {
    _outputs = [_outputs];
};

if (_outputs isEqualTo [] || {_outputs findIf {!(_x call _fnc_isPosition) && {!(_x isEqualType objNull) || {isNull _x}}} != -1}) exitWith {
    ERROR_1("A loudspeaker needs objects or positions, but got %1.",_outputs);
    ""
};

private _loudspeakerId = format ["acre_loudspeaker_%1_%2", clientOwner, EGVAR(sys_link,nextId)];
EGVAR(sys_link,nextId) = EGVAR(sys_link,nextId) + 1;

private _changes = [_options] call EFUNC(sys_link,parseLoudspeakerOptions);
_changes set ["sources", [_sources] call EFUNC(sys_link,parseSources)];

[QEGVAR(sys_link,createLoudspeaker), [_loudspeakerId, +_outputs, _changes]] call CBA_fnc_serverEvent;

_loudspeakerId
