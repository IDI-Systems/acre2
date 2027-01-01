---
title: Babel
---

The Babel System uses a local API system that must be executed on all clients equally except for where the definition of a individual persons language is concerned, which can differ between clients. Language IDs are sent during the start of speaking events, with non-timely updates applied if a person changes languages in the middle of a conversation. It is imperative that languages be added in the same order on all machines, including JIP, otherwise the numerical values sent during speaking events will not match their literal values on the client. It is best to avoid manipulating the list of languages available after mission init or JIP init.

The following code snippet, will take care of unit side switching. It can be useful for Zeus controlled AI that need to speak a different language than the actual player unit.

```C++
["unit", {
    params ["_player"];
    switch ((getNumber (configFile >> "CfgVehicles" >> (typeOf _player) >> "side"))) do {
        case 1: { ["en"] call acre_api_fnc_babelSetSpokenLanguages; };
        case 0: { ["ru"] call acre_api_fnc_babelSetSpokenLanguages; };
        case 2: { ["ab"] call acre_api_fnc_babelSetSpokenLanguages; };
        default {  ["ab","en","ru"] call acre_api_fnc_babelSetSpokenLanguages; };
    };
}, true] call CBA_fnc_addPlayerEventHandler;
```

## Abbreviations

The ACE name tags, the 3D icons above speakers, the radio line and the Zeus view show the first three letters of the language ID, in upper case. To use something else, set an abbreviation on all clients after adding the language:

```C++
["pashtu", "Pashtu"] call acre_api_fnc_babelAddLanguageType;
["pashtu", "PS"] call acre_api_fnc_babelSetLanguageAbbreviation;
```

The hints and the subtitles show the display name of the language instead ("Pashtu").

## Visual feedback on a server

CBA settings decide how players see the language of nearby speakers. By default they include enemies within voice range:

- The speech bubble at the ACE name tags also shows through walls, but fainter. Enemies get no name.
- The hint for direct speech appears for speakers behind a wall or off the screen. It says "Unknown speaker" for other sides and gives no direction.

The other displays are off by default, except the speech bubbles in the Zeus interface, but players can switch them on: the marker and the subtitles with arrow also show the rough direction to speakers who are not on the screen.

The settings under *Babel 1 - Global* are the same for everyone. They are limits: players can still choose less for themselves. For adversarial play you may want to set some of them on the server or in the mission:

```C++
force acre_sys_babel_allowIcon = false; // 3D icons above the head: speech bubble, plain text and marker, true: allowed, false: not allowed
force acre_sys_babel_allowNameTag = true; // language at the ACE name tags, true: allowed, false: not allowed, the hint then counts for every speaker
force acre_sys_babel_maxRange = 30; // meters at normal voice volume, less for a whisper, more for a shout
force acre_sys_babel_maxSides = 1; // at most speakers of 0: own side, 1: allied sides (getFriend, usually includes civilians), 2: everyone
force acre_sys_babel_maxWallOpacity = 0; // behind walls, 0: hidden to 1: no difference; subtitles are only hidden at 0, hints never
force acre_sys_babel_showInVehicles = false; // speakers in vehicles other than the player's own, true: shown, false: hidden
force acre_sys_babel_showUnknownName = false; // languages the player doesn't understand, true: named, false: "?"
force acre_sys_babel_onlyMultilingual = false; // true: only players who speak more than one language see nearby speakers
```

To choose the displays for everyone, force the players' own settings:

```C++
force acre_sys_babel_nameTag = 1; // language at the ACE name tags, 0: never, 1: while ACE's name tags are switched on, 2: always
force acre_sys_babel_nameTagLook = 1; // 0: text only, 1: small speech bubble
force acre_sys_babel_speechHint = 1; // hint for direct speech, 0: never, 1: only when not in sight, 2: always
force acre_sys_babel_radioHint = true; // hint for radio transmissions
force acre_sys_babel_speakerIcon = 0; // 3D icon above the head, 0: off, 1: speech bubble, 2: plain text, 3: marker with arrow
force acre_sys_babel_subtitles = 0; // 0: off, 1: with arrow, 2: without arrow
force acre_sys_babel_radioHud = 0; // radio line, 0: off, 1: on, 2: on, with radio name
```

The 3D icon and the subtitles replace the hint for direct speech, the radio line replaces the hint for radio transmissions.
