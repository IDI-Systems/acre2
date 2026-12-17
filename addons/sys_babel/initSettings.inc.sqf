[
    QGVAR(enabled),
    "CHECKBOX",
    [LSTRING(enabled_displayName), LSTRING(enabled_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    true,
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
    QGVAR(lineOfSight),
    "CHECKBOX",
    [LSTRING(lineOfSight_displayName), LSTRING(lineOfSight_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categorySpeaker)],
    true,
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
    QGVAR(zeusView),
    "CHECKBOX",
    [LSTRING(zeusView_displayName), LSTRING(zeusView_description)],
    [ELSTRING(sys_core,CategoryUI), LSTRING(categoryZeus)],
    true,
    false
] call CBA_fnc_addSetting;
