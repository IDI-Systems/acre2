#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Changes the sources or the options of a loudspeaker and publishes it if something is different. Server only.
 *
 * Arguments:
 * 0: Loudspeaker ID <STRING>
 * 1: Settings to change, "sources" and those of acre_sys_link_fnc_parseLoudspeakerOptions <HASHMAP>
 * 2: Loudspeaker that is about to be created, published in any case (default: nil) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_loudspeaker_2_0", createHashMapFromArray [["volume", 0.5]]] call acre_sys_link_fnc_serverUpdateLoudspeaker
 *
 * Public: No
 */

params ["_loudspeakerId", "_changes", "_newLoudspeaker"];
TRACE_1("serverUpdateLoudspeaker",_this);

// Unknown or already removed, a late update must not bring a loudspeaker back
if (isNil "_newLoudspeaker" && {!(_loudspeakerId in GVAR(loudspeakers))}) exitWith {};

private _publish = !isNil "_newLoudspeaker";
private _loudspeaker = if (_publish) then {_newLoudspeaker} else {+(GVAR(loudspeakers) get _loudspeakerId)};

{
    if (_y isNotEqualTo (_loudspeaker get _x)) then {
        _loudspeaker set [_x, _y];
        _publish = true;
    };
} forEach _changes;

if (!_publish) exitWith {};

if (
    "angle" in _changes
    && {_loudspeaker get "angle" < 360}
    && {_loudspeaker get "direction" isEqualTo []}
    && {(_loudspeaker get "outputs") findIf {_x isEqualType []} != -1}
) then {
    WARNING_1("Loudspeaker %1 has an angle but no direction, its positions play in all directions",_loudspeakerId);
};

// The complete loudspeaker under the same JIP ID, so a joining client gets exactly the current state
[QGVAR(loudspeakerState), [_loudspeakerId, _loudspeaker], _loudspeakerId] call CBA_fnc_globalEventJIP;
