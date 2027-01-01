---
title: Events List
---

{% include important.html content="Following table lists only public API events!" %}

| Name  | Arguments | Type | Version |
| ----- |---------- | ---- | ------- |
| `acre_startedSpeaking`        | Unit <OBJECT>, On Radio <BOOL>, Radio ID <NUMBER>, Speaking Type <NUMBER> | Local | 2.7.0 |
| `acre_stoppedSpeaking`        | Unit <OBJECT>, On Radio <BOOL> | Local | 2.7.0 |
| `acre_remoteStartedSpeaking`  | Unit <OBJECT>, Speaking Type <NUMBER>, Radio ID <STRING> | Local | 2.7.2 |
| `acre_remoteStoppedSpeaking`  | Unit <OBJECT> | Local | 2.7.2 |
| `acre_relayAdded`             | Object <OBJECT> | Global | 2.15.0 |
| `acre_relayRemoved`           | Object <OBJECT>, `objNull` if it was deleted | Global | 2.15.0 |
| `acre_relaySwitched`          | Object <OBJECT>, On <BOOL> | Global | 2.15.0 |
| `acre_relayDestroyed`         | Object <OBJECT> | Global | 2.15.0 |
