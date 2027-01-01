#include "script_component.hpp"
#include "\a3\editor_f\data\scripts\dikCodes.h"

if (!hasInterface) exitWith {};

// remote units that speak or spoke a moment ago
GVAR(speakers) = [];

// icon layout - variables instead of macros, so they can be tuned live in the debug console
GVAR(iconHeight)    = 0.45;     // metres above the head
GVAR(textSize)      = 0.03;     // per icon size unit
GVAR(textOffsetY)   = -0.047;   // per icon size unit, negative = up - in UI units, see FUNC(getIconScale)
// style "ACE name tag", per unit of ACE's tag scale: beside the sound wave or rank icon, and level with it
GVAR(nameTagOffsetX) = 0.01;
GVAR(nameTagOffsetY) = -0.054;
// the same with speech bubble: middle of the bubble. The x offset is for a 16:9 screen
GVAR(tagBubbleOffsetX) = 0.0464;
GVAR(tagBubbleOffsetY) = -0.05;

["acre_remoteStartedSpeaking", {_this call FUNC(onRemoteStartedSpeaking)}] call CBA_fnc_addEventHandler;
["acre_remoteStoppedSpeaking", {_this call FUNC(onRemoteStoppedSpeaking)}] call CBA_fnc_addEventHandler;

addMissionEventHandler ["Draw3D", {call FUNC(draw)}];

// ACE's name tags are there. Whether they are switched on is looked up later, see FUNC(getDisplays)
GVAR(hasNameTags) = isClass (configFile >> "CfgPatches" >> "ace_nametags");

// hints for speakers of another language, for as long as they speak. By place: [unit, texts, display], [] is free
GVAR(hints) = [];
GVAR(hints) resize [HINTS_MAX, []];
[{call FUNC(updateHints)}, 0.1] call CBA_fnc_addPerFrameHandler;

// Zeus interface: notification when a speaker is heard in another language than before
GVAR(notificationIndex) = 0;
[{call FUNC(notifyLanguages)}, 0.25] call CBA_fnc_addPerFrameHandler;

// subtitles: speakers with a line, from the bottom up, and what the controls show
GVAR(subtitleUnits) = [];
GVAR(subtitleState) = [];
GVAR(subtitleLook)  = [];
[{call FUNC(updateSubtitles)}, 0.1] call CBA_fnc_addPerFrameHandler;

// radio HUD: own radios receiving a transmission in another language, one line each, left side of the screen
// [unit, transmitting radio, receiving own radios, until]
GVAR(radioTransmissions) = [];
GVAR(radioHudState)      = [];
GVAR(radioHudLook)       = [];
// layout - variables so they can be tuned live in the debug console
GVAR(radioHudX)          = 0.01;     // left edge, share of the screen width
GVAR(radioHudY)          = 0.33;     // top edge of the first line, share of the screen height (8 lines end near the middle-low)
GVAR(radioHudWidth)      = 0.5;      // info text width, per screen height
GVAR(radioHudHeight)     = 0.035;    // line and icon height, per screen height
GVAR(radioHudBubbleTextSize) = 0.75;
GVAR(radioHudHeadsetSize) = 0.7;     // headset icon, share of the line height
GVAR(radioHudLineSize)   = 1;

[{call FUNC(updateRadioHud)}, 0.1] call CBA_fnc_addPerFrameHandler;

// share the own voice volume, the icon fades by the speaker's volume
[{call FUNC(publishVoiceScale)}, PUBLISH_INTERVAL] call CBA_fnc_addPerFrameHandler;

// Zeus view: every client shares its own current and known languages, Zeus sees them next to each player
[{call FUNC(publishLanguage)}, PUBLISH_INTERVAL] call CBA_fnc_addPerFrameHandler;
// the tags are drawn by FUNC(draw), before the speech bubbles

// open displays when the key was last reported as held, -1 while it is not - see FUNC(isZeusTagsShown)
GVAR(zeusTagsKey) = -1;
// next to ACRE's own Zeus keys. Fires again and again while held, so it recovers by itself from a release that was missed.
// Default key I: not used in the Zeus interface by the game, ACE, ACRE or Zeus Enhanced
[
    format ["ACRE2 %1", localize "str_a3_cfghints_curator_curator_displayname"],
    QGVAR(showZeusTags),
    [LLSTRING(showZeusTags_displayName), LLSTRING(showZeusTags_description)],
    {
        private _display = findDisplay ZEUS_DISPLAY;
        if (isNull _display) exitWith {false};
        // typing in the search box (the game keeps this variable for it) or another text field: the letter belongs there
        if (missionNamespace getVariable ["RscDisplayCurator_search", false] || {ctrlType focusedCtrl _display == CTRL_TYPE_EDIT}) exitWith {false};
        GVAR(zeusTagsKey) = count allDisplays;
        true
    },
    {
        GVAR(zeusTagsKey) = -1;
        false
    },
    [DIK_I, [false, false, false]],
    true
] call CBA_fnc_addKeybind;
