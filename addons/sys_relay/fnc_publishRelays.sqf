#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Sends the list of relays to every client. The list becomes a new array, which is how fnc_getNodes notices a change on the server too.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call acre_sys_relay_fnc_publishRelays
 *
 * Public: No
 */

GVAR(relays) = GVAR(relays) apply {_x};
publicVariable QGVAR(relays);
