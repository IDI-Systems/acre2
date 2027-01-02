---
title: Radio Relays
---

This page is about relays for mission makers and scripters. See the [user guide](/wiki/user/radio-relays) for how they work in game.

## Relay Stations in 3DEN and Zeus

Everything is under **ACRE2 > Radio Relays**, the modules under **ACRE**.

| Object | What it is |
| ------ | ---------- |
| Utility Rack | Cabinet with 1 to 5 radios, always a relay |
| Desk Station | One radio, as a relay or used by players |
| Portable Station | The same as a case that players can carry |
| Connector Box | Sockets for the antennas of a tower |
| Radio Mast, Radio Tower, Communication Tower | Tower with its connector box, without a utility rack |
| Module Relay Tower | Tower, connector box and utility rack, already connected |
| Module Edit Relay Station (Zeus) | Placed on a station or connector box, changes the settings below |

### Utility Rack

| Attribute | Meaning | Default |
| --------- | ------- | ------- |
| Preset | Preset of its radios: `default` to `default4`, or the name of a preset of the mission | `default` |
| Radio 1 to 5 | Radio in each slot, or none | One AN/PRC-117F |
| Channel of Radio 1 to 5 | Channel at the start: 1 to 100 for the AN/PRC-117F and AN/PRC-152, 1 to 32 for the AN/PRC-148. Frequency in MHz for the AN/PRC-77 and SEM 70 | 1 to 5 |
| Connect To | Variable name of the connector box, tower or ground spike on its mast to connect to | Empty: the nearest one |

- A radio without the chosen channel or frequency is switched off, and there is a warning in the RPT file.
- A new preset is only used for radios created after the change.
- The radios are set up by the first player who is ready. Until then a utility rack doesn't forward anything.

At the start, a utility rack connects to the nearest free ground spike on its mast or connector box within 10 m. To choose another one within reach, give it a variable name and enter that under **Connect To**. The connectors are on the right side of the cabinet, seen from its door. Turn that side to the antenna, otherwise the cable goes through the cabinet.

### Desk Station and Portable Station

They have the attributes of a utility rack for one radio, and one more:

| Attribute | Meaning | Default |
| --------- | ------- | ------- |
| Mode | Relay Mode, or Radio Operator Mode: players use its radio like a shared one and it doesn't relay | Relay Mode |
| Radio 1 | Radio in it, or none | Desk station: AN/PRC-117F. Portable station: none |

- At the start, they connect to the nearest free antenna as a utility rack does, the desk station within 20 m. A portable station that a player has set up is connected by hand.
- The speaker is off at the start. `_station setVariable ["acre_sys_rack_speaker", true, true]` turns it on.
- The item for players is `ACRE_PortableStation`. It has a mass of 180 and needs a larger backpack.

### Connector Box

| Attribute | Meaning | Default |
| --------- | ------- | ------- |
| Sockets | 2 to 6 | Depends on the tower, 4 without one |
| Antenna Height | In metres, 0 for the height of the tower | 0, which is 12 m without a tower |
| Antenna of Socket 1 to 6 | Tower antenna, ground spike or ground spike on its mast | Tower antenna |

A box that is placed alone belongs to the nearest tower within 30 m. If that tower is destroyed, its antennas are gone.

The tower antenna has the gain data of the 1.23 m whip antenna for now.

## Relay Behaviour

What relays forward is one CBA setting for all of them, **Relay Behaviour** (`acre_sys_relay_behaviour`). It can be changed during a mission.

| Value | Name | Relays forward |
| ----- | ---- | -------------- |
| `"all"` (default) | Simple - All Channels | Everything in the range of their radios |
| `"selected"` | Simple - Selected Channels | Only the channels their radios are set to. Channels that receive and send on different frequencies are left out |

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
| `antennaObject` | OBJECT | `objNull` | The height is above this object, if the antenna isn't on the relay itself |
| `channels` | ARRAY | `[]` | Channels, see [below](#preset-and-channels) |
| `height` | NUMBER | `6` | Height of the antenna above the position of the object in m |
| `power` | NUMBER | `5000` | Transmit power in mW, for a relay without radios |
| `powerFactor` | NUMBER | `1` | Factor for the transmit power of its radios |
| `preset` | STRING | `""` | Preset, see [below](#preset-and-channels) |
| `radio` | STRING | `""` | ID of the radio it uses |
| `rackObject` | OBJECT | `objNull` | Object with racks, the relay uses the radios in them |

A relay with neither `radio` nor `rackObject` needs no radio. It forwards every frequency with "Simple - All Channels" and only its `channels` with "Simple - Selected Channels".

Calling the function again for a relay changes only the given settings.

### Preset and Channels

```sqf
// Channels 1 and 5 of the preset for BLUFOR
[myStation, [["preset", "default3"], ["channels", [1, 5]]]] call acre_api_fnc_addRelay;
```

| Relay | `preset` | `channels` |
| ----- | -------- | ---------- |
| With `rackObject` | Preset of the radios that are created in its racks from now on. Without it, the one set for the vehicle or that of the player who sets up the racks | Channel of each radio in the racks, in their order. Radios without one keep theirs |
| Without radios | Preset of the AN/PRC-117F, or of the AN/PRC-152 or AN/PRC-148 if only they have it. Without it, `default` | The channels it forwards with "Simple - Selected Channels" |
| With `radio` | Not used | Not used, see `acre_api_fnc_setRadioChannel` |

- A preset has to exist on the machine of every player before the radios are created.
- There is no replacement for a preset or channel that doesn't exist: the radio is switched off, or the channel isn't forwarded, and there is a warning in the RPT file.
- The AN/PRC-77 and the SEM 70 are tuned by hand. Use the frequency in MHz instead of a channel for them, `45.05` for example. Steps are 0.05 MHz for the AN/PRC-77 and 0.025 MHz for the SEM 70.
- The channels are set once. Players can change them at the radios, and calling the function again with the same channels doesn't reset them.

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
