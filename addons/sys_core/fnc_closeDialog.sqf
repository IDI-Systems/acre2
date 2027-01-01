#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Closes the given dialog without closing any other dialog.
 * A dialog below another one stays on screen, it is closed once nothing is on top of it.
 *
 * Arguments:
 * 0: Dialog <DISPLAY>
 * 1: Code to run after the dialog is closed or could not be closed in time <CODE> (default: {})
 *
 * Return Value:
 * None
 *
 * Example:
 * [uiNamespace getVariable "acre_sys_radio_dialog"] call acre_sys_core_fnc_closeDialog
 *
 * Public: No
 */

params [["_dialog", displayNull, [displayNull]], ["_onClosed", {}, [{}]]];

if (isNull _dialog) exitWith {
    call _onClosed;
};

_dialog closeDisplay 0;

private _fnc_onClosed = {
    params ["", "_onClosed"];
    call _onClosed;
};

[{
    params ["_dialog"];

    if !(_dialog in allDisplays) exitWith {true};

    if (isNull (displayChild _dialog)) then {
        _dialog closeDisplay 0;
    };

    false
}, _fnc_onClosed, [_dialog, _onClosed], 60, _fnc_onClosed] call CBA_fnc_waitUntilAndExecute;
