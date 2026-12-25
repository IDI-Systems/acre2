---
title: Babel
---

ACRE2 introduces an exciting new voice feature for adversarial and cooperative play in the Babel System. This system allows mission makers to define a set of "languages" for players and assign players individually, however you choose, which languages from that set they speak, from one language to multiple languages. If a player speaks a language that another player doesn’t understand the voice of that speaker will be transformed into an unintelligible sound, but one that still retains the elements of language, such as inflection, tone of voice, and cadence of speech. If you speak multiple languages you are able to switch between which language you are speaking in, and will hear people speaking any of the languages you understand unaffected by the Babel System.

For adversarial play this allows you to hide all enemy communications from understanding unless there is someone defined as speaking that language. For cooperative play the use of interpreters between multiple language groups becomes essential, adding a new dynamic to the play experience.

## Visual feedback

When a mission uses Babel, ACRE2 shows who speaks which language:

- **Nearby speakers:** two settings decide how you see the language of players around you. You can combine them.
  - *Above the head*, for as long as they speak a language other than yours: an abbreviation of the language, or "?" if you don't understand it. Whispering makes it smaller, shouting makes it bigger, and it fades out with distance. Behind a wall it is fainter; a setting makes it stay as it is or hides it there.
    - *Speech bubble* (default)
    - *Plain text*: only the outlined text, covers the least.
    - *Marker with arrow*: the text above a small arrow. If the speaker is not on your screen, an arrow at its edge points to them.
  - *On the HUD* (off by default):
    - *Notification* at the bottom right: names the language and the speaker. It appears when you hear someone in another language than the last time, or for the first time in another language than the one you currently speak, not every time they talk. You don't have to see them. By default it is only shown for languages you understand; a setting adds the others.
    - *Subtitles with direction* at the bottom centre: one line for each of up to four speakers of another language than the one you currently speak, for as long as they speak. It names the language, or "Unknown", says if they whisper or shout, and its arrow points in their rough direction: up is ahead of you, down is behind you. Whoever started speaking first is at the bottom. You can move the lines in the game's layout editor.

  By default this includes every speaker within voice range, also enemies. A setting limits it to your own side, or to allied sides: your own and every side it is friendly to, which usually includes civilians.
- **Radio line:** when one of your radios receives a transmission in another language, a line on the left side of the screen shows the radio, the language, the ear, the channel and the push-to-talk key.
- **Zeus view:** hold the key *Show Babel language tags* (default *I*, under *ACRE2 Zeus* in the controls) while the Zeus interface is open, and small tags next to each player show the languages they know, with the one they currently speak highlighted and first, even if they are not talking. Zoomed out, only the current language is shown. Settings show the tags always or never, or only the current language. How you see who is talking has settings of its own here, speech bubbles by default: measured from the Zeus camera, with a longer range, through walls, for every side and with every language named.

While you are unconscious, all of this is hidden, unless you have the Zeus interface open. Unconscious or muted players are not shown as speakers.

Each part can be turned off and adjusted in the addon options, under *ACRE2 UI*.
