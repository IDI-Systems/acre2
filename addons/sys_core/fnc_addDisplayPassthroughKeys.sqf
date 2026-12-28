#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Adds key handling compatibility to a custom display, which otherwise does not pass through CBA keybinds.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 * 1: Add God Mode keys <BOOL> (default: true)
 *
 * Return Value:
 * Successfully added passthrough key handling <BOOL>
 *
 * Example:
 * [display] call acre_sys_core_fnc_addDisplayPassthroughKeys
 *
 * Public: Yes
 */

params ["_display", ["_addGodMode", true]];

if (isNull _display) exitWith {false};

// Toggle Headset
_display displayAddEventHandler ["KeyDown", {
    params ["", "_key", "_shift", "_ctrl", "_alt"];

    if ([_key, [_shift, _ctrl, _alt]] in ((["ACRE2", "HeadSet"] call CBA_fnc_getKeybind) select 8)) then {
        [] call FUNC(toggleHeadset);
    };

    false
}];

private _return = true;

// God Mode
if (_addGodMode && {isClass (configFile >> "CfgPatches" >> "acre_sys_godmode")}) then {
    _return = [_display] call EFUNC(sys_godmode,addDisplayPassthroughKeys);
};

_return
