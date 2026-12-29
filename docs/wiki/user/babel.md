---
title: Babel
---

ACRE2 introduces an exciting new voice feature for adversarial and cooperative play in the Babel System. This system allows mission makers to define a set of "languages" for players and assign players individually, however you choose, which languages from that set they speak, from one language to multiple languages. If a player speaks a language that another player doesn’t understand the voice of that speaker will be transformed into an unintelligible sound, but one that still retains the elements of language, such as inflection, tone of voice, and cadence of speech. If you speak multiple languages you are able to switch between which language you are speaking in, and will hear people speaking any of the languages you understand unaffected by the Babel System.

For adversarial play this allows you to hide all enemy communications from understanding unless there is someone defined as speaking that language. For cooperative play the use of interpreters between multiple language groups becomes essential, adding a new dynamic to the play experience.

## Visual feedback

When a mission uses Babel, ACRE2 shows who speaks which language. Only languages other than the one you currently speak are shown, and only for as long as somebody speaks. If you don't understand a language, you see "?", "???" or "Unknown" instead of its name.

### Default displays

- **ACE name tags:** the abbreviation of the language in a small speech bubble next to the sound wave of the speaker's name tag, in the size and color of the tag. A setting shows it as text only. ACE shows no tag for other sides or farther away; there you see the same sound wave with the bubble next to it, in Babel's color and without a name. This follows ACE: if its name tags are switched off, it is off too. The setting can also be *Always* or *Never*.
- **Hint for direct speech** at the bottom right, for speakers who are not in sight: they are off your screen, or something is between you and them. It shows the language, "Spoken nearby" and the name of the speaker. Speakers of other sides are "Unknown speaker". If nothing is shown at the ACE name tags, for example because you play without ACE, the hint appears for every speaker. The setting can also be *Always* or *Never*.
- **Hint for radio transmissions** at the bottom right: when one of your radios receives another language, it shows the language, the ear, the push-to-talk key, the radio and the channel. It doesn't say who is speaking.

There are at most three hints at the same time. Behind a wall, the bubble at the name tag is only faint, and the hint appears as well.

### Other displays

These are off by default. Each one replaces a hint, the language at the ACE name tags stays.

- **3D icon above the head**, instead of the hint for direct speech: the abbreviation of the language as a *speech bubble*, as *plain text*, or as a *marker with arrow*. Whispering makes it smaller, shouting makes it bigger, and it fades out with distance. The marker also points to speakers who are not on your screen, with an arrow at its edge. With ACE name tags switched on, the icon sits above the name tag.
- **Subtitles**, instead of the hint for direct speech: one line at the bottom centre for each of up to four speakers. It names the language and says if they whisper or shout. *With arrow*, it also shows their rough direction: up is ahead of you, down is behind you. You can move the lines in the game's layout editor.
- **Radio line**, instead of the hint for radio transmissions: a line on the left side of the screen for each of your radios that receives another language, with the language, the ear, the channel and the push-to-talk key, and the name of the radio if you choose so.

### Who is shown

By default this includes every speaker within the range you set, also enemies. A closed vehicle between you and the speaker shortens that range, the same way it muffles their voice. A setting limits it to your own side, or to allied sides: your own and every side it is friendly to, which usually includes civilians.

While you are unconscious, all of this is hidden, unless you have the Zeus interface open. Unconscious or muted players are not shown as speakers.

### Zeus view

Hold the key *Show Babel language tags* (default *I*, under *ACRE2 Zeus* in the controls) while the Zeus interface is open, and small tags next to each player show the languages they know, with the one they currently speak highlighted and first, even if they are not talking. Zoomed out, only the current language is shown. Settings show the tags always or never, or only the current language.

How you see who is talking nearby has settings of its own here, by default speech bubbles above their heads: measured from the Zeus camera, with a longer range, through walls, for every side and with every language named.

### Settings

You find them in the addon options, under *ACRE2 UI*:

- **Babel 1 - Global** is the same for everyone and set by the server or mission. It allows or rules out the 3D icons and the language at the ACE name tags, and limits the range, the sides and the visibility behind walls: players can choose less, but not more. It also decides if speakers in vehicles are shown, if languages a player doesn't understand are named, and if only players who speak more than one language see nearby speakers.
- **Babel 2 - General** has your own range and sides, the opacity behind walls, and the colors, size and opacity.
- **Babel 3 - ACE Name Tags** and **Babel 4 - ACRE Hints** have the default displays.
- **Babel 5 - Other Integrations** has the 3D icons, the subtitles and the radio line.
- **Babel 6 - Zeus View** has everything for the Zeus interface. The global limits don't apply there.
