---
title: Radio Relays
---

This page is about relays for mission makers and scripters. See the [user guide](/wiki/user/radio-relays) for how they work in game.

## Relay Towers in 3DEN

The towers `acre_sys_relay_towerMedium` and `acre_sys_relay_towerLarge` have these attributes:

| Attribute | Meaning | Default |
| --------- | ------- | ------- |
| Relay On | Whether the relay is switched on at the start | On |
| Channel of Radio 1 to 3 | Channel of each radio at the start | 1, 2, 3 |

The radios are set up by the first player who is ready, with that player's preset. Until then a tower doesn't forward anything.

## Relay Behaviour

What relays forward is one CBA setting for all of them, **Relay Behaviour** (`acre_sys_relay_behaviour`). It can be changed during a mission.

| Value | Name | Relays forward |
| ----- | ---- | -------------- |
| `"all"` (default) | Simple - All Channels | Everything in the range of their radios |
| `"selected"` | Simple - Selected Channels | Only the channels their radios are set to |

## Any Object as a Relay

`acre_api_fnc_addRelay` turns any object into a relay, a vehicle for example. All functions can be called on any machine, they run on the server.

```sqf
// Antenna 20 m above the ground, 20 W, needs no radio
[myTower, [["height", 20], ["power", 20000]]] call acre_api_fnc_addRelay;

// Uses the radios in the racks of a vehicle
[myTruck, [["rackObject", myTruck], ["height", 3]]] call acre_api_fnc_addRelay;
```

| Setting | Type | Default | Meaning |
| ------- | ---- | ------- | ------- |
| `active` | BOOL | `true` | On from the start. Ignored for an object that already is a relay |
| `antenna` | STRING | `"ACRE_643CM_VHF_TNC"` | Class of the antenna, see [Class Names](/wiki/class-names) |
| `height` | NUMBER | `6` | Height of the antenna above the position of the object in m |
| `power` | NUMBER | `5000` | Transmit power in mW, for a relay without radios |
| `powerFactor` | NUMBER | `1` | Factor for the transmit power of its radios |
| `radio` | STRING | `""` | ID of the radio it uses |
| `rackObject` | OBJECT | `objNull` | Object with racks, the relay uses the radios in them |

A relay with neither `radio` nor `rackObject` needs no radio. It forwards every frequency with "Simple - All Channels" and nothing with "Simple - Selected Channels".

Calling the function again for a relay changes only the given settings.

## Other Functions

| Function | Arguments | Return value |
| -------- | --------- | ------------ |
| `acre_api_fnc_removeRelay` | Object | Accepted <BOOL> |
| `acre_api_fnc_setRelayActive` | Object, On <BOOL> | Accepted <BOOL> |
| `acre_api_fnc_isRelayActive` | Object | Switched on and not destroyed <BOOL> |
| `acre_api_fnc_getRelayStatus` | Object | Status <HASHMAP>, only on machines with a player |

There are events for added, removed, switched and destroyed relays, see [Events List](/wiki/frameworks/events-list).

## More Radios

With "Simple - All Channels", a relay forwards the frequency range that is listed for its radio. A radio that isn't listed only forwards the frequency it is set to. Other addons can add theirs:

```cpp
class acre_sys_relay_radios {
    class MY_RADIO { // Base class of the radio
        frequencyMin = 30; // MHz
        frequencyMax = 88;
    };
};
```

## Custom Signal Functions

Relays are part of `acre_sys_signal_fnc_getSignalCore`. A [custom signal function](/wiki/frameworks/custom-signal-processing) that calls it gets the signal with relays and has the last word. One that doesn't call it works without relays.
