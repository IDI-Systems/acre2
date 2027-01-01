---
title: Voice Links
---

{% include important.html content="Available since version 2.16.0" %}

A voice link connects units by voice without radios. Linked units hear each other at any distance with the radio effect. It can be used for field telephones, door intercoms, command nets of a mission or drone operators.

- Direct speech is not affected: people nearby still hear the speaker, but not the other end.
- Everybody can speak at the same time and no radio key is needed. The voice is transmitted whenever TeamSpeak transmits it.
- When a linked unit speaks on a radio, the others hear it through the link as well. [God Mode](/wiki/frameworks/god-mode) and Zeus speech is not transmitted.
- [Babel](/wiki/frameworks/babel) languages apply as usual.
- As with radios, all players have to be in the same TeamSpeak channel.

## Create, change and remove

All three functions can be called on any machine and have a global effect, also for players who join later.

```sqf
// Both hear each other with 80 % quality
private _linkId = [[unit1, unit2], 0.8] call acre_api_fnc_createVoiceLink;

// The connection gets worse
[_linkId, 0.4] call acre_api_fnc_updateVoiceLink;

// Hang up
[_linkId] call acre_api_fnc_removeVoiceLink;
```

The quality goes from 0 (silent) to 1 (clear). It can also be an array in the order of the units, with what each of them receives:

```sqf
[_linkId, [1, 0.3]] call acre_api_fnc_updateVoiceLink; // unit1 hears well, unit2 does not
```

In the init field of an object, create links on the server only (`if (isServer) then {...}`). The field runs on every machine, and each of them would create its own link.

The link ID is returned immediately, but the server creates the link. Other machines, and the getters, know it once the `acre_voiceLinkCreated` event is raised.

{% include note.html content="Every change is sent to all machines. Update the quality a few times per second at most, not in every frame. Changes below 0.01 are ignored." %}

## Options

| Option | Description | Default |
| ------ | ----------- | ------- |
| `volume` | Volume from 0 to 1 | 1 |
| `spatial` | Ear: `"left"`, `"right"` or `"center"` for both (not case-sensitive). One for all units, or an array in the order of the units | `"center"` |
| `speakers` | Units that are heard | all units |
| `listeners` | Units that hear the others | all units |

```sqf
// Announcement: only the officer is heard
[[officer, soldier1, soldier2], 1, createHashMapFromArray [
    ["speakers", [officer]],
    ["volume", 0.7]
]] call acre_api_fnc_createVoiceLink;

// Phone call: unit1 holds the phone to the left ear, unit2 to the right one
[[unit1, unit2], 1, createHashMapFromArray [["spatial", ["left", "right"]]]] call acre_api_fnc_createVoiceLink;

// Change an option, keep the quality
[_linkId, [], createHashMapFromArray [["volume", 0.5]]] call acre_api_fnc_updateVoiceLink;
```

## Death, respawn and disconnect

- Dead units neither speak nor hear, unconscious units (`acre_sys_core_isDisabled`) don't speak. The link stays until it is removed.
- A link contains units, not players. After a respawn, create a new one.
- When a player disconnects, their unit is taken out. A link with fewer than two units left is removed.

## Getters and events

`acre_api_fnc_getVoiceLinks` returns the link IDs of a unit, `acre_api_fnc_getVoiceLink` the current state of a link. The events are in the [Events List](/wiki/frameworks/events-list).

```sqf
["acre_voiceLinkRemoved", {
    params ["_linkId", "_units", "_reason"];
    if (player in _units) then { hint "Call ended"; };
}] call CBA_fnc_addEventHandler;
```
