[
    QGVAR(enabled),
    "CHECKBOX",
    [localize LSTRING(enabled_displayName), localize LSTRING(enabled_description)],
    ["ACRE2", localize LSTRING(relays)],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(mode),
    "LIST",
    [localize LSTRING(mode_displayName), localize LSTRING(mode_description)],
    ["ACRE2", localize LSTRING(relays)],
    [
        [MODE_ALL, MODE_SELECTED],
        [localize LSTRING(mode_all), localize LSTRING(mode_selected)],
        0
    ],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(maxRelays),
    "SLIDER",
    [localize LSTRING(maxRelays_displayName), localize LSTRING(maxRelays_description)],
    ["ACRE2", localize LSTRING(relays)],
    [1, 8, 3, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(loss),
    "SLIDER",
    [localize LSTRING(loss_displayName), localize LSTRING(loss_description)],
    ["ACRE2", localize LSTRING(relays)],
    [0, 0.5, 0.15, 0, true],
    true
] call CBA_fnc_addSetting;
