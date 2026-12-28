#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Handles death of unit, primarily for handling local player death.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [player] call acre_sys_core_fnc_onPlayerKilled
 *
 * Public: No
 */

params ["_unit"];

if (_unit == acre_player) then {
    // Close radio and intercom dialogs only, closing any dialog could also close the team switch
    // They share IDDs and can be open at the same time, findDisplay would only find one of them
    {
        _x closeDisplay 0;
    } forEach (allDisplays select {ctrlIDD _x in [31337, 31532]});
    LOG("enter self death");
    // its ourself, reset our consistent values
    GVAR(globalVolume) = 1.0;
    GVAR(isDeaf) = false;

    acre_player setVariable [QGVAR(isDisabled), false, true];
    acre_player setVariable [QGVAR(isDisabledRadio), false, true];
};

true
