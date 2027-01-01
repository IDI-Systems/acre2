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
    private _dialogs = allDisplays select {ctrlIDD _x in [31337, 31532]};
    {
        _x closeDisplay 0;
    } forEach _dialogs;

    // Dialogs can disappear on death without running their onUnload, their open state would then block opening any dialog again
    // Intercom state is always reset, entering a vehicle with it set would close the topmost dialog, even if it is not ours
    [{
        if (EGVAR(sys_intercom,guiOpened)) then {
            call EFUNC(sys_intercom,closeGui);
        };
    }] call CBA_fnc_execNextFrame;

    private _fnc_resetRadio = {
        // Nothing is left to do if onUnload did run
        if (EGVAR(sys_radio,currentRadioDialog) != "") then {
            ["closeGui"] call EFUNC(sys_data,guiInteractEvent);
        };
    };

    // A dialog below another one stays on screen, close it once nothing is on top of it and keep the radio marked as open until then
    // Give up after a while, a dialog that never closes must not block opening radios
    [{
        private _openDialogs = allDisplays select {_x in _this};
        {
            _x closeDisplay 0;
        } forEach (_openDialogs select {isNull (displayChild _x)});

        _openDialogs isEqualTo []
    }, _fnc_resetRadio, _dialogs, 60, _fnc_resetRadio] call CBA_fnc_waitUntilAndExecute;

    LOG("enter self death");
    // its ourself, reset our consistent values
    GVAR(globalVolume) = 1.0;
    GVAR(isDeaf) = false;

    acre_player setVariable [QGVAR(isDisabled), false, true];
    acre_player setVariable [QGVAR(isDisabledRadio), false, true];
};

true
