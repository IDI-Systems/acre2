---
title: Radio Relays
---

A radio relay receives a transmission and sends it on. Radios that can't reach each other directly, because of a hill between them or the distance, can talk over a relay that both of them reach.

Nothing has to be done on your own radio: if a relay in reach forwards the frequency, ACRE2 uses the better one of the direct signal and the way over relays.

## Relay Towers

Mission makers and Zeus can place two relay towers. They are found under **ACRE2 > Radio Relays**.

| Tower | Antenna | Radios |
| ----- | ------- | ------ |
| Radio Relay Tower (Medium) | 12 m above the ground | 1 AN/PRC-117F |
| Radio Relay Tower (Large) | 40 m above the ground, double transmit power | 3 AN/PRC-117F |

The radios are in a terminal at the foot of the tower. They work like the radios in a [vehicle rack](/wiki/user/vehicle-racks) that is used from the outside.

{% include important.html content="Using the radios of a tower requires ACE3 Interaction Menu! The relay itself works without it." %}

- A relay doesn't forward over a radio that is switched off.
- A destroyed tower doesn't forward anything, and its radios are gone.

## What a Relay Forwards

The setting **Relay Behaviour** decides this for all relays:

- **Simple - All Channels**: everything in the frequency range of its radios, whatever they are set to. For an AN/PRC-117F this is 30 to 512 MHz.
- **Simple - Selected Channels**: only the channels its radios are set to. Someone has to set the right channel at the tower. Channels that receive and send on different frequencies are left out. A relay without a radio forwards the channels the mission maker has chosen.

A relay sends on the frequency it receives. It doesn't connect two different channels.

## Several Relays

A transmission can go over several relays, if each of them reaches the next one. ACRE2 looks for the best way by itself. Every relay on the way makes the transmission sound a little worse, so a shorter way is preferred when both are equally good.

## Configuration

These can be setup via [CBA Settings](https://github.com/CBATeam/CBA_A3/wiki/CBA-Settings-System) and are the same for everyone on a server.

| Setting | Meaning | Default |
| ------- | ------- | ------- |
| Enable radio relays | Turns all relays on or off | Enabled |
| Relay Behaviour | What relays forward, see [above](#what-a-relay-forwards) | Simple - All Channels |
| Relays per transmission | How many relays a transmission can go over at most. With 1, relays don't forward to each other | 3 |
| Signal loss per relay | How much worse a transmission sounds after each relay | 10% |
