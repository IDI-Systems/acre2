#include "script_component.hpp"
#include "\a3\editor_f\data\scripts\dikCodes.h"
/*
 * Author: ACRE2Team
 * Adds God Mode key handling support to a custom display, which otherwise does not pass through CBA keybinds.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 *
 * Return Value:
 * Successfully added passthrough key handling <BOOL>
 *
 * Example:
 * [display] call acre_sys_godmode_fnc_addDisplayPassthroughKeys
 *
 * Public: No
 */

// Indexed by group
#define KEYBIND_ACTIONS ["GodModePTTKeyCurrentChannel", "GodModePTTKeyGroup1", "GodModePTTKeyGroup2", "GodModePTTKeyGroup3"]

params ["_display"];

_display displayAddEventHandler ["KeyDown", {
    params ["_display", "_key", "_shift", "_ctrl", "_alt"];

    // KeyDown repeats while the key is held
    // It can still report a modifier that was already released, ignore the key until it is released as well
    if (GVAR(pressedGroup) == -1 && {_key != (_display getVariable [QGVAR(ignoredKey), -1])}) then {
        private _category = format ["ACRE2 %1", localize LSTRING(godMode)];
        private _group = KEYBIND_ACTIONS findIf {
            [_key, [_shift, _ctrl, _alt]] in (([_category, _x] call CBA_fnc_getKeybind) select 8)
        };

        if (_group != -1) then {
            _display setVariable [QGVAR(pressed), true];
            [_group] call FUNC(handlePttKeyPress);
        };
    };

    false
}];

// Releasing either the key or one of its modifiers counts, same as in CBA
// Group may have been pressed through the CBA keybind before this display opened
_display displayAddEventHandler ["KeyUp", {
    params ["_display", "_key"];

    if (_key == (_display getVariable [QGVAR(ignoredKey), -1])) then {
        _display setVariable [QGVAR(ignoredKey), -1];
    };

    if (GVAR(pressedGroup) != -1) then {
        private _category = format ["ACRE2 %1", localize LSTRING(godMode)];
        private _keybinds = ([_category, KEYBIND_ACTIONS select GVAR(pressedGroup)] call CBA_fnc_getKeybind) select 8;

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
                _display setVariable [QGVAR(ignoredKey), _bindKey];
            };

            _display setVariable [QGVAR(pressed), false];
            [GVAR(pressedGroup)] call FUNC(handlePttKeyPressUp);
        };
    };

    false
}];

// Key release is not received anymore after closing, CBA only handles it if it was also pressed there
_display displayAddEventHandler ["Unload", {
    params ["_display"];

    if (_display getVariable [QGVAR(pressed), false] && {GVAR(pressedGroup) != -1}) then {
        [GVAR(pressedGroup)] call FUNC(handlePttKeyPressUp);
    };

    false // Returning true can keep other handlers of the display from running
}];

true
