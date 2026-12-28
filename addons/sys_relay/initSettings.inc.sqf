[
    QGVAR(enabled),
    "CHECKBOX",
    [localize LSTRING(enabled_displayName), localize LSTRING(enabled_description)],
    ["ACRE2", localize LSTRING(relays)],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(behaviour),
    "LIST",
    [localize LSTRING(behaviour_displayName), localize LSTRING(behaviour_description)],
    ["ACRE2", localize LSTRING(relays)],
    [
        [BEHAVIOUR_ALL, BEHAVIOUR_SELECTED],
        [localize LSTRING(behaviour_all), localize LSTRING(behaviour_selected)],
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
    [0, 0.5, 0.1, 0, true],
    true
] call CBA_fnc_addSetting;
