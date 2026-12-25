[
    QGVAR(speakerMode),
    "LIST",
    [LSTRING(speakerMode_displayName), LSTRING(speakerMode_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [
        [SPEAKER_OFF, SPEAKER_NOTIFICATION, SPEAKER_BUBBLE, SPEAKER_BOTH],
        [LSTRING(speakerMode_off), LSTRING(speakerMode_notification), LSTRING(speakerMode_bubble), LSTRING(speakerMode_both)],
        SPEAKER_BUBBLE // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(range),
    "SLIDER",
    [LSTRING(range_displayName), LSTRING(range_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [5, 100, 30, 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(notifyFor),
    "LIST",
    [LSTRING(notifyFor_displayName), LSTRING(notifyFor_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [
        [NOTIFY_EVERYONE, NOTIFY_SIDE, NOTIFY_GROUP],
        [LSTRING(notifyFor_everyone), LSTRING(notifyFor_side), LSTRING(notifyFor_group)],
        NOTIFY_EVERYONE // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(notifyUnknown),
    "CHECKBOX",
    [LSTRING(notifyUnknown_displayName), LSTRING(notifyUnknown_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    false,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(wallOpacity),
    "SLIDER",
    [LSTRING(wallOpacity_displayName), LSTRING(wallOpacity_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [0, 1, 0.35, 0, true],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(iconSize),
    "SLIDER",
    [LSTRING(iconSize_displayName), LSTRING(iconSize_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [0.5, 3, 1.25, 2],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(alphaMax),
    "SLIDER",
    [LSTRING(alphaMax_displayName), LSTRING(alphaMax_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [0.1, 1, 0.8, 0, true],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(radioHud),
    "CHECKBOX",
    [LSTRING(radioHud_displayName), LSTRING(radioHud_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryRadio)],
    true,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(radioHudName),
    "CHECKBOX",
    [LSTRING(radioHudName_displayName), LSTRING(radioHudName_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryRadio)],
    false,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(showUnknownName),
    "CHECKBOX",
    [LSTRING(showUnknownName_displayName), LSTRING(showUnknownName_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryShared)],
    false,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(colorBase),
    "COLOR",
    [LSTRING(colorBase_displayName), LSTRING(colorBase_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryShared)],
    COLOR_SAND_LIGHT,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(colorContrast),
    "COLOR",
    [LSTRING(colorContrast_displayName), LSTRING(colorContrast_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryShared)],
    COLOR_SAND_DARK,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusTags),
    "LIST",
    [LSTRING(zeusTags_displayName), LSTRING(zeusTags_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [
        [ZEUS_TAGS_ALL, ZEUS_TAGS_CURRENT, ZEUS_TAGS_OFF],
        [LSTRING(zeusTags_all), LSTRING(zeusTags_current), LSTRING(zeusTags_off)],
        0
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusRange),
    "SLIDER",
    [LSTRING(zeusRange_displayName), LSTRING(zeusRange_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [50, 500, 200, 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusThroughWalls),
    "CHECKBOX",
    [LSTRING(zeusThroughWalls_displayName), LSTRING(zeusThroughWalls_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    true,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusOwnLanguage),
    "CHECKBOX",
    [LSTRING(zeusOwnLanguage_displayName), LSTRING(zeusOwnLanguage_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    false,
    false
] call CBA_fnc_addSetting;
