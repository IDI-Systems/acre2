---
title: Radio Relays
---

A radio relay receives a transmission and sends it on. Radios that can't reach each other directly, because of a hill between them or the distance, can talk over a relay that both of them reach.

Nothing has to be done on your own radio: if a relay in reach forwards the frequency, ACRE2 uses the better one of the direct signal and the way over relays.

Mission makers decide what is a relay. It can be any object, such as a vehicle or a building. A relay may use radios in its racks, which work like the radios in any [vehicle rack](/wiki/user/vehicle-racks).

- A relay doesn't forward over a radio that is switched off.
- A destroyed relay doesn't forward anything.

## What a Relay Forwards

The setting **Relay Behaviour** decides this for all relays:

- **Simple - All Channels**: everything in the frequency range of its radios, whatever they are set to. For an AN/PRC-117F this is 30 to 512 MHz.
- **Simple - Selected Channels**: only the channels its radios are set to. Someone has to set the right channel there. Channels that receive and send on different frequencies are left out. A relay without a radio forwards the channels the mission maker has chosen.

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
