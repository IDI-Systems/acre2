#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Changes the radio in a slot of a station. ACRE2 creates racks and radios on the machine of a player, so this takes a moment, and only
 * one slot is changed at a time. Server only.
 *
 * Arguments:
 * 0: Station <OBJECT>
 * 1: Slot, from 0 <NUMBER>
 * 2: Radio class, "" for none <STRING>
 * 3: Channel or frequency a new radio starts with <NUMBER> (default: 0)
 * 4: Unique radio ID of a radio that a player puts in, "" for a new one <STRING> (default: "")
 * 5: Player who puts the radio in <OBJECT> (default: objNull)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_station, 0, "ACRE_PRC152", 3] call acre_sys_station_fnc_addJob
 *
 * Public: No
 */

params ["_station", "_slot", "_class", ["_channel", 0], ["_radioId", ""], ["_unit", objNull]];

if (_class != "" && {!isClass (configFile >> QGVAR(radios) >> _class)}) exitWith {
    WARNING_2("Radio %1 doesn't fit into a station, slot %2 stays as it is",_class,_slot + 1);
};

(_station getVariable QGVAR(jobs)) pushBack createHashMapFromArray [
    ["channel", _channel],
    ["class", _class],
    ["player", objNull], // Whose machine creates or removes the rack
    ["racks", []], // Racks the station had before
    ["radio", _radioId],
    ["slot", _slot],
    ["stage", "clear"],
    ["unit", _unit]
];

[_station] call FUNC(runJobs);
