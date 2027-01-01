#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out all icons above the heads to draw this frame, of the display at the ACE name tags and of the 3D icons, see
 * FUNC(getDisplays) and FUNC(getStyleIcons).
 * None while the player is unconscious, or while the setting for players with several languages is on and the player speaks
 * fewer than two. Neither counts in the Zeus interface.
 * Like ACE's name tags, the display there is hidden in the pause menu.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Icons, far to near, see FUNC(getStyleIcons) <ARRAY>
 *
 * Example:
 * private _icons = call acre_sys_babel_fnc_getIcons;
 *
 * Public: No
 */

// babel not in use
if (EGVAR(sys_core,languages) isEqualTo []) exitWith {[]};

if (isNull findDisplay ZEUS_DISPLAY && {IS_UNCONSCIOUS(acre_player) || {GVAR(onlyMultilingual) && {count ACRE_SPOKEN_LANGUAGES < 2}}}) exitWith {[]};

(call FUNC(getDisplays)) params ["_tagStyle", "_iconStyle"];
if (!isNull findDisplay PAUSE_DISPLAY) then {_tagStyle = STYLE_OFF};

private _icons = [];
if (_tagStyle isNotEqualTo STYLE_OFF) then {
    _icons append ([_tagStyle] call FUNC(getStyleIcons));
};
if (_iconStyle isNotEqualTo STYLE_OFF) then {
    _icons append ([_iconStyle, _tagStyle isNotEqualTo STYLE_OFF] call FUNC(getStyleIcons));
};

// far to near, so the nearest speaker's icon is drawn on top
_icons sort false;

_icons
