#include "script_component.hpp"
/*
 * Author: Zorn
 * Whether a station has no radio and no cable, so that it can be packed up. The server also knows about radios on their way into it.
 *
 * Arguments:
 * 0: Station <OBJECT>
 *
 * Return Value:
 * Is empty <BOOL>
 *
 * Example:
 * [cursorObject] call acre_sys_station_fnc_isEmpty
 *
 * Public: No
 */

params ["_station"];

(_station getVariable [QGVAR(slots), []]) findIf {(_x select SLOT_CLASS) != ""} == -1
&& {(_station getVariable [QGVAR(jobs), []]) isEqualTo []}
&& {isNull (_station getVariable [QGVAR(antenna), objNull])}
