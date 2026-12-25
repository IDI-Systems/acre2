[
    QGVAR(speakerIcon),
    "LIST",
    [LSTRING(speakerIcon_displayName), LSTRING(speakerIcon_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [
        [STYLE_OFF, STYLE_BUBBLE, STYLE_TEXT, STYLE_MARKER],
        [LSTRING(speakerIcon_off), LSTRING(speakerIcon_bubble), LSTRING(speakerIcon_text), LSTRING(speakerIcon_marker)],
        STYLE_DEFAULT // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(speakerHud),
    "LIST",
    [LSTRING(speakerHud_displayName), LSTRING(speakerHud_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [
        [HUD_OFF, HUD_NOTIFICATION, HUD_SUBTITLES],
        [LSTRING(speakerHud_off), LSTRING(speakerHud_notification), LSTRING(speakerHud_subtitles)],
        HUD_OFF // default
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
    QGVAR(speakerSides),
    "LIST",
    [LSTRING(speakerSides_displayName), LSTRING(speakerSides_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    [
        [SIDES_OWN, SIDES_ALLIED, SIDES_EVERYONE],
        [LSTRING(speakerSides_own), LSTRING(speakerSides_allied), LSTRING(speakerSides_everyone)],
        SIDES_EVERYONE // default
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
    QGVAR(colorUnknown),
    "COLOR",
    [LSTRING(colorUnknown_displayName), LSTRING(colorUnknown_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    COLOR_UNKNOWN,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusIcon),
    "LIST",
    [LSTRING(zeusIcon_displayName), LSTRING(zeusIcon_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [
        [STYLE_OFF, STYLE_BUBBLE, STYLE_TEXT, STYLE_MARKER],
        [LSTRING(speakerIcon_off), LSTRING(speakerIcon_bubble), LSTRING(speakerIcon_text), LSTRING(speakerIcon_marker)],
        STYLE_DEFAULT // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusHud),
    "LIST",
    [LSTRING(zeusHud_displayName), LSTRING(zeusHud_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [
        [HUD_OFF, HUD_NOTIFICATION, HUD_SUBTITLES],
        [LSTRING(speakerHud_off), LSTRING(speakerHud_notification), LSTRING(speakerHud_subtitles)],
        HUD_OFF // default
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

[
    QGVAR(zeusTags),
    "LIST",
    [LSTRING(zeusTags_displayName), LSTRING(zeusTags_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [
        [ZEUS_TAGS_OFF, ZEUS_TAGS_KEY, ZEUS_TAGS_ALWAYS],
        [LSTRING(zeusTags_off), LSTRING(zeusTags_key), LSTRING(zeusTags_always)],
        ZEUS_TAGS_KEY // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusTagsAll),
    "CHECKBOX",
    [LSTRING(zeusTagsAll_displayName), LSTRING(zeusTagsAll_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    true,
    false
] call CBA_fnc_addSetting;
