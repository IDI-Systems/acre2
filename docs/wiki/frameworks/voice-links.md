---
title: Voice Links and Loudspeakers
---

{% include important.html content="Available since version 2.16.0" %}

A voice link connects units by voice without radios. Linked units hear each other at any distance with the radio effect. It can be used for field telephones, door intercoms, command nets of a mission or drone operators.

- Direct speech is not affected: people nearby still hear the speaker, but not the other end. To play a voice for everybody nearby, use a [loudspeaker](#loudspeakers).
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

In the init field of an object, create links and loudspeakers on the server only (`if (isServer) then {...}`). The field runs on every machine, and each of them would create its own.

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

## Loudspeakers

A loudspeaker plays the voice of its sources in 3D for everybody nearby, for example for a PA system, a speakerphone or a megaphone. The sound gets quieter with the distance, and walls and vehicles muffle it. Place it once and change who is heard:

```sqf
// Object or position (ASL), sources, options
private _loudspeakerId = [speaker1, [], createHashMapFromArray [["range", 150]]] call acre_api_fnc_createLoudspeaker;

[_loudspeakerId, [announcer]] call acre_api_fnc_setLoudspeakerSource; // On
[_loudspeakerId, []] call acre_api_fnc_setLoudspeakerSource;          // Off

[_loudspeakerId] call acre_api_fnc_removeLoudspeaker;
```

Several objects and positions can be one loudspeaker, and the sources can be set from the start:

```sqf
[[speaker1, speaker2, getPosASL tower], [announcer]] call acre_api_fnc_createLoudspeaker;
```

| Option | Description | Default |
| ------ | ----------- | ------- |
| `range` | Distance in meters at which it is barely audible | 50 |
| `volume` | Volume from 0 to 1 | 1 |
| `quality` | Quality from 0 (silent) to 1 (clear) | 1 |
| `angle` | Opening angle in degrees in which it has its full volume, 360 for all directions | 360 |
| `direction` | Where it points, for an `angle` below 360 | front of the object |

The options can be changed at any time, also while somebody speaks. What is not given stays as it is:

```sqf
[_loudspeakerId, createHashMapFromArray [["range", 300], ["volume", 0.5]]] call acre_api_fnc_updateLoudspeaker;
```

### Direction

With an `angle` below 360 the loudspeaker has its full volume only inside this angle. Beside it the sound gets quieter, and behind it a faint rest stays audible.

- For an object, `direction` is relative to it: `[0, 1, 0]` is its front, `[1, 0, 0]` its right side and `[0, 0, -1]` its underside. It turns and tilts with the object.
- For a position, `direction` is a vector in the world: `[0, 1, 0]` is north. Without a `direction`, a position plays in all directions.
- An empty array sets `direction` back to the default.

```sqf
// The pilot speaks to the people below the helicopter
[helicopter, [pilot], createHashMapFromArray [
    ["range", 300],
    ["angle", 120],
    ["direction", [0, 0, -1]]
]] call acre_api_fnc_createLoudspeaker;
```

### Good to know

- Any object that exists on all machines can be used, also vehicles. The sound follows a moving object.
- The sound comes from the center of an object. For another spot, attach a small object there with `attachTo` and use that one.
- When a script turns an object that stands still, other players can see and hear the old direction for up to 10 seconds. To turn the sound at once, change the `direction` of the loudspeaker instead.
- Inside a vehicle that is a loudspeaker itself, it is heard at full volume, whatever its direction.
- A position inside an object is muffled by that object. Use the object itself or a position in front of it.
- Every player hears a voice from the 3 nearest objects or positions at most. One that points away counts as farther away.
- Players don't hear their own voice from loudspeakers.
- Spectators hear loudspeakers near their camera.

## Death, respawn and disconnect

- Dead units neither speak nor hear, unconscious units (`acre_sys_core_isDisabled`) don't speak. The link stays until it is removed.
- Links and loudspeakers contain units, not players. After a respawn, create a new link or set the source again.
- When a player disconnects, their unit is taken out. A link with fewer than two units left is removed, a loudspeaker stays.

## Getters and events

`acre_api_fnc_getVoiceLinks` returns the link IDs of a unit, `acre_api_fnc_getVoiceLink` the current state of a link and `acre_api_fnc_getLoudspeaker` that of a loudspeaker. The events are in the [Events List](/wiki/frameworks/events-list).

```sqf
["acre_voiceLinkRemoved", {
    params ["_linkId", "_units", "_reason"];
    if (player in _units) then { hint "Call ended"; };
}] call CBA_fnc_addEventHandler;
```
