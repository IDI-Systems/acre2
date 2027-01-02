---
title: Radio Relays
---

A radio relay receives a transmission and sends it on. Radios that can't reach each other directly, because of a hill between them or the distance, can talk over a relay that both of them reach.

Nothing has to be done on your own radio: if a relay in reach forwards the frequency, ACRE2 uses the better one of the direct signal and the way over relays.

Mission makers decide what is a relay. It can be any object, such as a vehicle or a building. A relay may use radios in its racks, which work like the radios in any [vehicle rack](/wiki/user/vehicle-racks).

- A relay doesn't forward over a radio that is switched off.
- A destroyed relay doesn't forward anything.

## Utility Rack

The utility rack is a cabinet with 1 to 5 radios that only relays. Nobody can talk over its radios, but they can be opened and set to another channel. Mission makers and Zeus find it under **ACRE2 > Radio Relays**.

- **Mount Radio** puts one of your radios into a free slot. It fits the AN/PRC-117F, AN/PRC-152, AN/PRC-148, AN/PRC-77 and SEM 70. The cabinet grows with the number of slots in use.
- Under **Racks**, a radio can be opened or taken out again.
- **Connect Antenna** connects it to a ground spike on its mast or to a connector box within 10 m. All of its radios use this antenna. Without one, it uses its own short antenna, which doesn't reach as far.

If the antenna is destroyed or taken away, the utility rack goes on with its own antenna. A destroyed utility rack relays nothing.

## Desk Station and Portable Station

Both hold one radio and can be used in two ways. Players change this at the station, and it can be set in the editor and by Zeus.

- **Relay Mode**: the station relays, like a utility rack with one radio. Nobody can talk over it.
- **Radio Operator Mode**: the station doesn't relay. Players near it use its radio like a shared one: **Racks**, the radio, then **Use**. Who switches the station to Relay Mode ends this for everyone.

In both modes the radio uses the antenna the station is connected to, or the short one of the station. The cable of the desk station is 20 m long, that of the portable station 10 m.

In Radio Operator Mode, **Turn Speaker On** lets everyone nearby hear the radio, enemies too. Right after a radio is put in, this can take up to 10 seconds to work.

The desk station stays where it was placed. The portable station is a case that is carried as an item:

- It only fits into a larger backpack.
- **Set Up Portable Station** is in the self interaction under **Equipment**. The case is placed in front of you, without a radio and in Relay Mode.
- Put a radio in with **Mount Radio** and connect an antenna with **Connect Antenna**.
- **Pack Up** turns it into an item again. The radio has to be taken out and the antenna disconnected before.

## Towers and the Connector Box

A connector box makes the antennas of a tower usable. It has 2 to 6 sockets. A station takes one socket, however many radios are in it.

Your own radio can use a socket too: **Connect Radio** at the box works like a [ground spike antenna](/wiki/user/ground-spike-antenna), with the same 10 m of cable. A connector box alone doesn't relay anything.

{% include important.html content="Using the stations and the connector box requires ACE3 Interaction Menu! What was set up in the editor or by Zeus works without it." %}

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
