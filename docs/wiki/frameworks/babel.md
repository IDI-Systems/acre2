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

The speech bubbles (or text and markers) above speakers, the radio line and the Zeus view show the first three letters of the language ID, in upper case. To use something else, set an abbreviation on all clients after adding the language:

```C++
["pashtu", "Pashtu"] call acre_api_fnc_babelAddLanguageType;
["pashtu", "PS"] call acre_api_fnc_babelSetLanguageAbbreviation;
```

The notification and the subtitles for nearby speakers show the display name of the language instead ("Pashtu").

## Visual feedback on a server

CBA settings decide how players see the language of nearby speakers; a server or mission can force them. By default they include enemies within voice range: what is above the head also shows through walls (fainter), the marker style points at speakers who are not on the screen, the notification shows the speaker's name, and the subtitles show the rough direction to every speaker, also behind you. For adversarial play you may want to limit that:

```C++
force acre_sys_babel_speakerIcon = 1; // above the head, 0: off, 1: speech bubble, 2: plain text, 3: marker with arrow
force acre_sys_babel_speakerHud = 0; // on the HUD, 0: off, 1: notification, 2: subtitles with direction
force acre_sys_babel_wallOpacity = 0; // above the head behind walls, 0: hidden to 1: no difference; subtitles are only hidden at 0
force acre_sys_babel_speakerSides = 1; // speakers of 0: own side, 1: allied sides (getFriend, usually includes civilians), 2: everyone
```
