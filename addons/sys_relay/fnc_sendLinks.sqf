#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Asks the extension for the next links in the queue. Only a few at a time, so that a transmission doesn't have to wait behind them.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call acre_sys_relay_fnc_sendLinks
 *
 * Public: No
 */

while {count GVAR(linksOpen) < LINK_MAX_OPEN && {GVAR(linkQueue) isNotEqualTo []}} do {
    (GVAR(linkQueue) deleteAt 0) params ["_key", "_signature", "_from", "_to"];
    _key params ["_fromId", "_toId", "_frequency"];

    GVAR(linksOpen) set [_key, [_signature, diag_tickTime]];
    [
        format [QGVAR(link_%1_%2), _fromId, _toId],
        _from,
        _to,
        _frequency,
        _signature select 3,
        LINKFUNC(handleLinkReturn),
        [_key, _signature]
    ] call FUNC(requestSignal);
};
