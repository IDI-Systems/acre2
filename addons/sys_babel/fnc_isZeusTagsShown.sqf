#include "script_component.hpp"
/*
 * Author: Zorn
 * Whether the Zeus tags are shown right now, by their setting: never, while the key is held, or always.
 * Only with the Zeus interface open. The game reports no key release once Zeus is closed, another display takes
 * the keyboard or the window loses the focus, so the key counts as released then.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Shown <BOOL>
 *
 * Example:
 * call acre_sys_babel_fnc_isZeusTagsShown;
 *
 * Public: No
 */

private _inZeus = !isNull findDisplay ZEUS_DISPLAY;

// the key handler notes the number of open displays: one more means that something opened on top of Zeus
if (GVAR(zeusTagsKey) >= 0 && {!_inZeus || !isGameFocused || {count allDisplays > GVAR(zeusTagsKey)}}) then {
    GVAR(zeusTagsKey) = -1;
};

_inZeus && {GVAR(zeusTags) isEqualTo ZEUS_TAGS_ALWAYS || {GVAR(zeusTags) isEqualTo ZEUS_TAGS_KEY && GVAR(zeusTagsKey) >= 0}}
