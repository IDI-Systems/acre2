#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Stores the answer of the extension for a section, see fnc_calcSection.
 *
 * Arguments:
 * 0: Arguments <ARRAY>
 *   0: Section ID <STRING>
 *   1: What it was calculated for <ARRAY>
 *   2: Transmitting antenna <ARRAY>
 *   3: Receiving antenna <ARRAY>
 * 1: Result of the extension, empty if it doesn't know an antenna <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [["test", [], _from, _to], ["test", -80]] call acre_sys_relay_fnc_handleSectionReturn
 *
 * Public: No
 */

params ["_args", "_result"];
_args params ["_id", "_signature", "_from", "_to"];

private _section = GVAR(sections) get _id;
if (isNil "_section") exitWith {}; // Not used for a while and removed

private _signal = _result param [1, SIGNAL_NONE];
if (_result isEqualTo []) then {
    WARNING_2("No signal between the antennas %1 and %2, one of them is unknown",_from select 2,_to select 2);
};

_section set [0, _signal];
_section set [2, false];
_section set [3, diag_tickTime];
_section set [4, _signature];
_section set [5, _from];
_section set [6, _to];

GVAR(sectionRevision) = GVAR(sectionRevision) + 1;
