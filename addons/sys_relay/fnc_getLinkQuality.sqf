#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Returns the quality of a link, the path between two relays. Links are calculated ahead by fnc_checkLinks.
 *
 * Arguments:
 * 0: ID of the transmitting relay <NUMBER>
 * 1: ID of the receiving relay <NUMBER>
 * 2: Frequency in MHz <NUMBER>
 * 3: Radio ID of the receiving relay, "" if it has none <STRING>
 *
 * Return Value:
 * Quality between 0 and 1, 0 while it isn't calculated <NUMBER>
 *
 * Example:
 * [0, 1, 60, ""] call acre_sys_relay_fnc_getLinkQuality
 *
 * Public: No
 */

params ["_from", "_to", "_frequency", "_radioId"];

private _link = GVAR(links) get [_from, _to, _frequency];
if (isNil "_link") exitWith {0};

[_link select 0, _radioId] call FUNC(getQuality)
