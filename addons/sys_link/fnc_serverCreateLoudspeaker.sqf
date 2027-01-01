#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Publishes a new loudspeaker. Server only.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 * 1: Objects and positions <ARRAY>
 * 2: Settings that differ from the default, see acre_sys_link_fnc_serverUpdateLoudspeaker <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_loudspeaker_2_0", [speaker1], createHashMapFromArray [["range", 150]]] call acre_sys_link_fnc_serverCreateLoudspeaker
 *
 * Public: No
 */

params ["_loudspeakerId", "_outputs", "_changes"];
TRACE_1("serverCreateLoudspeaker",_this);

if (_loudspeakerId in GVAR(loudspeakers)) exitWith {};

private _loudspeaker = createHashMapFromArray [
    ["outputs", _outputs],
    ["sources", []],
    ["range", DEFAULT_RANGE],
    ["volume", 1],
    ["quality", 1],
    ["angle", 360],
    ["direction", []]
];

[_loudspeakerId, _changes, _loudspeaker] call FUNC(serverUpdateLoudspeaker);
