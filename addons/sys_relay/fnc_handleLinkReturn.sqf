#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Stores the answer of the extension for a link and asks for the next one, see fnc_checkLinks.
 *
 * Arguments:
 * 0: Arguments <ARRAY>
 *   0: Link [ID of the transmitting relay, ID of the receiving relay, frequency] <ARRAY>
 *   1: What it was calculated for <ARRAY>
 * 1: Result of the extension, empty if it doesn't know an antenna <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [[[0, 1, 60], []], ["test", -80]] call acre_sys_relay_fnc_handleLinkReturn
 *
 * Public: No
 */

params ["_args", "_result"];
_args params ["_key", "_signature"];

if (_result isEqualTo []) then {
    WARNING_1("No signal for the link %1, one of the antennas is unknown",_key);
};

GVAR(links) set [_key, [_result param [1, SIGNAL_NONE], _signature]];
GVAR(linkRevision) = GVAR(linkRevision) + 1;

if ((GVAR(linksOpen) getOrDefault [_key, []]) param [0, []] isEqualTo _signature) then {
    GVAR(linksOpen) deleteAt _key;
};

call FUNC(sendLinks);
