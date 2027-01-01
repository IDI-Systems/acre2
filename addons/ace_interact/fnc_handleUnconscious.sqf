#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Adds key handling compatibility to the ACE dialog that blocks input while the controlled unit is unconscious.
 *
 * Arguments:
 * 0: Unconscious <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [true] call acre_ace_interact_fnc_handleUnconscious
 *
 * Public: No
 */

params ["_unconscious"];

// Existing handler follows ACE_player, only one is ever needed
if (!_unconscious || {!isNil QGVAR(unconsciousPFH)}) exitWith {};

// Dialog is recreated after using Zeus, pause menu etc., so keep checking for a new one
GVAR(unconsciousPFH) = [{
    if (!alive ACE_player || {!(ACE_player getVariable ["ACE_isUnconscious", false])}) exitWith {
        [GVAR(unconsciousPFH)] call CBA_fnc_removePerFrameHandler;
        GVAR(unconsciousPFH) = nil;
    };

    private _display = uiNamespace getVariable ["ace_common_dlgDisableMouse", displayNull];
    if (isNull _display || {_display getVariable [QGVAR(passthroughKeysAdded), false]}) exitWith {};

    _display setVariable [QGVAR(passthroughKeysAdded), true];

    // No God Mode, key release would be missed if dialog closes while transmitting
    [_display, false] call EFUNC(sys_core,addDisplayPassthroughKeys);
}, 0.25] call CBA_fnc_addPerFrameHandler;
