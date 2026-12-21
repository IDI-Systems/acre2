#include "script_component.hpp"
/*
 * Author: Zorn
 * Keybind: while the Zeus interface is open, switches the Zeus tags setting to the next mode
 * (all languages -> current language -> off -> all languages) and tells Zeus the mode now in use.
 * Changes the own client setting, as in the addon options; a mode the server or mission forces stays.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * call acre_sys_babel_fnc_cycleZeusTags;
 *
 * Public: No
 */

if (isNull findDisplay ZEUS_DISPLAY) exitWith {false};

private _modes = [ZEUS_TAGS_ALL, ZEUS_TAGS_CURRENT, ZEUS_TAGS_OFF];
private _next = _modes select (((_modes find GVAR(zeusTags)) + 1) % count _modes);
[QGVAR(zeusTags), _next, nil, "client", true] call CBA_settings_fnc_set;

private _name = [LLSTRING(zeusTags_all), LLSTRING(zeusTags_current), LLSTRING(zeusTags_off)] select ((_modes find GVAR(zeusTags)) max 0);
[objNull, format ["%1: %2", LLSTRING(zeusTags_displayName), _name]] call BIS_fnc_showCuratorFeedbackMessage;

true
