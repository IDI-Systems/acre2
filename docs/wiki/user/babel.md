---
title: Babel
---

ACRE2 introduces an exciting new voice feature for adversarial and cooperative play in the Babel System. This system allows mission makers to define a set of "languages" for players and assign players individually, however you choose, which languages from that set they speak, from one language to multiple languages. If a player speaks a language that another player doesn’t understand the voice of that speaker will be transformed into an unintelligible sound, but one that still retains the elements of language, such as inflection, tone of voice, and cadence of speech. If you speak multiple languages you are able to switch between which language you are speaking in, and will hear people speaking any of the languages you understand unaffected by the Babel System.

For adversarial play this allows you to hide all enemy communications from understanding unless there is someone defined as speaking that language. For cooperative play the use of interpreters between multiple language groups becomes essential, adding a new dynamic to the play experience.

## Visual feedback

When a mission uses Babel, ACRE2 shows who speaks which language:

- **Nearby speakers:** a setting decides how you see the language of players around you.
  - *Notification*: the ACRE2 notification at the bottom right names the language and the speaker. It appears when you hear someone in another language than the last time, or for the first time in another language than the one you currently speak, not every time they talk. You don't have to see them. By default it is only shown for languages you understand. It names every speaker within voice range, also those of the other side; settings limit it to your side or your group, or add the languages you don't understand.
  - *Speech bubble* (default): a bubble above the speaker's head for as long as they speak a language other than yours. It shows an abbreviation of the language, or "?" if you don't understand it. Whispering makes it smaller, shouting makes it bigger, and it fades out with distance. Behind a wall it is fainter; a setting makes it stay as it is or hides it there.
  - *Notification and speech bubble*, or *Off*.
- **Radio line:** when one of your radios receives a transmission in another language, a line on the left side of the screen shows the radio, the language, the ear, the channel and the push-to-talk key.
- **Zeus view:** while the Zeus interface is open, small tags next to each player show the languages they know, with the one they currently speak highlighted and first, even if they are not talking. Zoomed out, only the current language is shown. They can also show only the current language, or be off; a key (unbound by default, under *ACRE2 Zeus* in the controls) switches between these. Speech bubbles are measured from the Zeus camera, with a longer range, through walls and with every language named; they are shown unless the setting for nearby speakers is *Off*.

While you are unconscious, the notification, the speech bubbles and the radio line are hidden, unless you have the Zeus interface open. Unconscious or muted players get no notification or speech bubble.

Each part can be turned off and adjusted in the addon options, under *ACRE2 UI*.
