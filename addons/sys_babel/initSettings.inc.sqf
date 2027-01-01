// CBA sorts the groups by name (hence the numbers), the settings in a group stay in this order

// global: the same for everyone. Limits - players choose within them, see NEARBY_RANGE and the like
[
    QGVAR(allowIcon),
    "CHECKBOX",
    [LSTRING(allowIcon_displayName), LSTRING(allowIcon_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    true,
    true // isGlobal
] call CBA_fnc_addSetting;

[
    QGVAR(allowNameTag),
    "CHECKBOX",
    [LSTRING(allowNameTag_displayName), LSTRING(allowNameTag_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    true,
    true // isGlobal
] call CBA_fnc_addSetting;

[
    QGVAR(maxRange),
    "SLIDER",
    [LSTRING(maxRange_displayName), LSTRING(maxRange_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    [5, 100, 100, 0],
    true // isGlobal
] call CBA_fnc_addSetting;

[
    QGVAR(maxSides),
    "LIST",
    [LSTRING(maxSides_displayName), LSTRING(maxSides_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    [
        [SIDES_OWN, SIDES_ALLIED, SIDES_EVERYONE],
        [LSTRING(speakerSides_own), LSTRING(speakerSides_allied), LSTRING(speakerSides_everyone)],
        SIDES_EVERYONE // default
    ],
    true // isGlobal
] call CBA_fnc_addSetting;

[
    QGVAR(maxWallOpacity),
    "SLIDER",
    [LSTRING(maxWallOpacity_displayName), LSTRING(maxWallOpacity_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    [0, 1, 1, 0, true],
    true // isGlobal
] call CBA_fnc_addSetting;

[
    QGVAR(showInVehicles),
    "CHECKBOX",
    [LSTRING(showInVehicles_displayName), LSTRING(showInVehicles_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    true,
    true // isGlobal
] call CBA_fnc_addSetting;

[
    QGVAR(showUnknownName),
    "CHECKBOX",
    [LSTRING(showUnknownName_displayName), LSTRING(showUnknownName_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    false,
    true // isGlobal
] call CBA_fnc_addSetting;

[
    QGVAR(onlyMultilingual),
    "CHECKBOX",
    [LSTRING(onlyMultilingual_displayName), LSTRING(onlyMultilingual_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGlobal)],
    false,
    true // isGlobal
] call CBA_fnc_addSetting;

// general: for all of them
[
    QGVAR(range),
    "SLIDER",
    [LSTRING(range_displayName), LSTRING(range_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    [5, 100, 30, 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(speakerSides),
    "LIST",
    [LSTRING(speakerSides_displayName), LSTRING(speakerSides_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    [
        [SIDES_OWN, SIDES_ALLIED, SIDES_EVERYONE],
        [LSTRING(speakerSides_own), LSTRING(speakerSides_allied), LSTRING(speakerSides_everyone)],
        SIDES_EVERYONE // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(wallOpacity),
    "SLIDER",
    [LSTRING(wallOpacity_displayName), LSTRING(wallOpacity_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    [0, 1, 0.35, 0, true],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(colorBase),
    "COLOR",
    [LSTRING(colorBase_displayName), LSTRING(colorBase_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    COLOR_SAND_LIGHT,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(colorContrast),
    "COLOR",
    [LSTRING(colorContrast_displayName), LSTRING(colorContrast_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    COLOR_SAND_DARK,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(colorUnknown),
    "COLOR",
    [LSTRING(colorUnknown_displayName), LSTRING(colorUnknown_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    COLOR_UNKNOWN,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(iconSize),
    "SLIDER",
    [LSTRING(iconSize_displayName), LSTRING(iconSize_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    [0.5, 3, 1.25, 2],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(alphaMax),
    "SLIDER",
    [LSTRING(alphaMax_displayName), LSTRING(alphaMax_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryGeneral)],
    [0.1, 1, 0.8, 0, true],
    false
] call CBA_fnc_addSetting;

// what each player sees, see FUNC(getDisplays). ACE name tags: the main display
[
    QGVAR(nameTag),
    "LIST",
    [LSTRING(nameTag_displayName), LSTRING(nameTag_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryNameTags)],
    [
        [NAMETAG_NEVER, NAMETAG_ACE, NAMETAG_ALWAYS],
        [LSTRING(never), LSTRING(nameTag_ace), LSTRING(always)],
        NAMETAG_ACE // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(nameTagLook),
    "LIST",
    [LSTRING(nameTagLook_displayName), LSTRING(nameTagLook_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryNameTags)],
    [
        [NAMETAG_LOOK_TEXT, NAMETAG_LOOK_BUBBLE],
        [LSTRING(nameTagLook_text), LSTRING(nameTagLook_bubble)],
        NAMETAG_LOOK_BUBBLE // default
    ],
    false
] call CBA_fnc_addSetting;

// ACRE's own hints
[
    QGVAR(speechHint),
    "LIST",
    [LSTRING(speechHint_displayName), LSTRING(speechHint_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryHints)],
    [
        [HINT_NEVER, HINT_HIDDEN, HINT_ALWAYS],
        [LSTRING(never), LSTRING(speechHint_hidden), LSTRING(always)],
        HINT_HIDDEN // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(radioHint),
    "CHECKBOX",
    [LSTRING(radioHint_displayName), LSTRING(radioHint_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryHints)],
    true,
    false
] call CBA_fnc_addSetting;

// other integrations: each replaces one of the hints
[
    QGVAR(speakerIcon),
    "LIST",
    [LSTRING(speakerIcon_displayName), LSTRING(speakerIcon_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryOther)],
    [
        [STYLE_OFF, STYLE_BUBBLE, STYLE_TEXT, STYLE_MARKER],
        [LSTRING(off), LSTRING(speakerIcon_bubble), LSTRING(speakerIcon_text), LSTRING(speakerIcon_marker)],
        STYLE_OFF // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(subtitles),
    "LIST",
    [LSTRING(subtitles_displayName), LSTRING(subtitles_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryOther)],
    [
        [SUBTITLES_OFF, SUBTITLES_ARROW, SUBTITLES_PLAIN],
        [LSTRING(off), LSTRING(subtitles_arrow), LSTRING(subtitles_plain)],
        SUBTITLES_OFF // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(radioHud),
    "LIST",
    [LSTRING(radioHud_displayName), LSTRING(radioHud_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryOther)],
    [
        [RADIO_LINE_OFF, RADIO_LINE_ON, RADIO_LINE_NAME],
        [LSTRING(off), LSTRING(radioHud_on), LSTRING(radioHud_name)],
        RADIO_LINE_OFF // default
    ],
    false
] call CBA_fnc_addSetting;

// Zeus interface: not bound by the global limits
[
    QGVAR(zeusTags),
    "LIST",
    [LSTRING(zeusTags_displayName), LSTRING(zeusTags_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [
        [ZEUS_TAGS_OFF, ZEUS_TAGS_KEY, ZEUS_TAGS_ALWAYS],
        [LSTRING(off), LSTRING(zeusTags_key), LSTRING(always)],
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

[
    QGVAR(zeusHud),
    "LIST",
    [LSTRING(zeusHud_displayName), LSTRING(zeusHud_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [
        [HUD_OFF, HUD_NOTIFICATION, HUD_SUBTITLES],
        [LSTRING(off), LSTRING(zeusHud_notification), LSTRING(zeusHud_subtitles)],
        HUD_OFF // default
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(zeusIcon),
    "LIST",
    [LSTRING(zeusIcon_displayName), LSTRING(zeusIcon_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    [
        [STYLE_OFF, STYLE_BUBBLE, STYLE_TEXT, STYLE_MARKER],
        [LSTRING(off), LSTRING(speakerIcon_bubble), LSTRING(speakerIcon_text), LSTRING(speakerIcon_marker)],
        STYLE_BUBBLE // default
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
