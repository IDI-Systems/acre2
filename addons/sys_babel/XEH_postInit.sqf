#include "script_component.hpp"

if (!hasInterface) exitWith {};

// remote units that speak or spoke a moment ago
GVAR(speakers) = [];

// icon layout - variables instead of macros, so they can be tuned live in the debug console
GVAR(iconHeight)    = 0.45;     // metres above the head
GVAR(textSize)      = 0.03;     // per icon size unit
GVAR(textOffsetY)   = -0.047;   // per icon size unit, negative = up - in UI units, see FUNC(getIconScale)

["acre_remoteStartedSpeaking", {_this call FUNC(onRemoteStartedSpeaking)}] call CBA_fnc_addEventHandler;
["acre_remoteStoppedSpeaking", {_this call FUNC(onRemoteStoppedSpeaking)}] call CBA_fnc_addEventHandler;

addMissionEventHandler ["Draw3D", {call FUNC(draw)}];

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

// Zeus view: every client shares its own current language, Zeus sees it next to each player
[{call FUNC(publishLanguage)}, PUBLISH_INTERVAL] call CBA_fnc_addPerFrameHandler;
addMissionEventHandler ["Draw3D", {call FUNC(drawZeus)}];
