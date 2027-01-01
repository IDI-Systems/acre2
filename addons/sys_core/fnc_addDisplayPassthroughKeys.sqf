#include "script_component.hpp"
#include "\a3\ui_f\hpp\defineDIKCodes.inc"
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

// Toggle Headset on release like the CBA keybind, KeyDown repeats while the key is held
// Repeated KeyDown can still report a modifier that was already released, ignore the key until it is released as well
_display displayAddEventHandler ["KeyDown", {
    params ["_display", "_key", "_shift", "_ctrl", "_alt"];

    if (_key != (_display getVariable [QGVAR(headsetIgnoredKey), -1]) && {[_key, [_shift, _ctrl, _alt]] in ((["ACRE2", "HeadSet"] call CBA_fnc_getKeybind) select 8)}) then {
        GVAR(headsetKeyDown) = true;
    };

    false
}];

// Releasing either the key or one of its modifiers counts, same as in CBA
_display displayAddEventHandler ["KeyUp", {
    params ["_display", "_key"];

    if (_key == (_display getVariable [QGVAR(headsetIgnoredKey), -1])) then {
        _display setVariable [QGVAR(headsetIgnoredKey), -1];
    };

    if (GVAR(headsetKeyDown)) then {
        private _keybinds = (["ACRE2", "HeadSet"] call CBA_fnc_getKeybind) select 8;
        private _index = _keybinds findIf {
            _x params ["_bindKey", "_bindModifiers"];
            _bindModifiers params ["_bindShift", "_bindCtrl", "_bindAlt"];

            _key == _bindKey
            || {_bindShift && {_key in [DIK_LSHIFT, DIK_RSHIFT]}}
            || {_bindCtrl && {_key in [DIK_LCONTROL, DIK_RCONTROL]}}
            || {_bindAlt && {_key in [DIK_LMENU, DIK_RMENU]}}
        };

        if (_index != -1) then {
            private _bindKey = (_keybinds select _index) select 0;
            if (_key != _bindKey) then {
                _display setVariable [QGVAR(headsetIgnoredKey), _bindKey];
            };

            GVAR(headsetKeyDown) = false;
            [] call FUNC(toggleHeadset);
        };
    };

    false
}];

private _return = true;

// God Mode
if (_addGodMode && {isClass (configFile >> "CfgPatches" >> "acre_sys_godmode")}) then {
    _return = [_display] call EFUNC(sys_godmode,addDisplayPassthroughKeys);
};

_return
