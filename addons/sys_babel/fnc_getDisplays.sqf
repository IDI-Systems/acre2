#include "script_component.hpp"
/*
 * Author: Zorn
 * Decides which displays are in use, from the player's settings, the global ones and ACE. The only place that does.
 * Normal play:
 * - ACE name tags are the main display: never, while ACE's name tags are switched on (whichever mode), or always, also
 *   while they are switched off. Never without ACE.
 * - ACRE's hints are next to it, for direct speech by default only for speakers who are not in sight. Without the display
 *   at the ACE name tags they are the only one, and count for every speaker.
 * - The other integrations replace a hint: icons above the head and subtitles the one for direct speech, the radio line the
 *   one for radio transmissions. They don't replace the display at the ACE name tags.
 * Zeus interface: icons and HUD have settings of their own, no ACE name tags and no hints for direct speech. Radio
 * transmissions as in normal play.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Displays <ARRAY>
 * - 0: Style at the ACE name tags, STYLE_OFF for none <NUMBER>
 * - 1: Style of the icons above the head, STYLE_OFF for none <NUMBER>
 * - 2: Subtitles <NUMBER>
 * - 3: Hints for direct speech <NUMBER>
 * - 4: Hints for radio transmissions <BOOL>
 * - 5: Radio line <BOOL>
 *
 * Example:
 * (call acre_sys_babel_fnc_getDisplays) params ["_tagStyle", "_iconStyle"];
 *
 * Public: No
 */

private _radioLine = GVAR(radioHud) isNotEqualTo RADIO_LINE_OFF;
private _radioHint = GVAR(radioHint) && !_radioLine;

if (!isNull findDisplay ZEUS_DISPLAY) exitWith {
    private _subtitles = SUBTITLES_OFF;
    if (GVAR(zeusHud) isEqualTo HUD_SUBTITLES) then {_subtitles = SUBTITLES_ARROW};
    [STYLE_OFF, GVAR(zeusIcon), _subtitles, HINT_NEVER, _radioHint, _radioLine]
};

private _tagStyle = STYLE_OFF;
if (GVAR(allowNameTag) && {GVAR(hasNameTags)}) then {
    // 0: switched off, the others are modes: always, only under the cursor, only while a key is held...
    private _aceMode = missionNamespace getVariable ["ace_nametags_showPlayerNames", 0];
    if (GVAR(nameTag) isEqualTo NAMETAG_ALWAYS || {GVAR(nameTag) isEqualTo NAMETAG_ACE && _aceMode > 0}) then {
        _tagStyle = [STYLE_NAMETAG, STYLE_NAMETAG_BUBBLE] select (GVAR(nameTagLook) isEqualTo NAMETAG_LOOK_BUBBLE);
    };
};

private _iconStyle = [STYLE_OFF, GVAR(speakerIcon)] select GVAR(allowIcon);

private _speechHint = GVAR(speechHint);
if (_iconStyle isNotEqualTo STYLE_OFF || GVAR(subtitles) isNotEqualTo SUBTITLES_OFF) then {
    _speechHint = HINT_NEVER;
};
if (_speechHint isEqualTo HINT_HIDDEN && _tagStyle isEqualTo STYLE_OFF) then {
    _speechHint = HINT_ALWAYS;
};

[_tagStyle, _iconStyle, GVAR(subtitles), _speechHint, _radioHint, _radioLine]
