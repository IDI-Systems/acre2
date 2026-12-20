[
    QGVAR(volumeColorScale),
    "LIST",
    [LSTRING(VolumeColorScale_DisplayName), LSTRING(VolumeColorScale_Description)],
    ELSTRING(sys_core,CategoryUI),
    [
        [
            VOLUME_COLOR_SCALE_YELLOW_ORANGE_RED,
            VOLUME_COLOR_SCALE_GREEN_ORANGE_RED,
            VOLUME_COLOR_SCALE_BLUE_MAGENTA_RED
        ],
        [
            LSTRING(YellowOrangeRed),
            LSTRING(GreenOrangeRed),
            LSTRING(BlueMagentaRed)
        ],
        0
    ],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(showVehicleInfo),
    "CHECKBOX",
    [LSTRING(ShowVehicleInfo_DisplayName), LSTRING(ShowVehicleInfo_Description)],
    ELSTRING(sys_core,CategoryUI),
    true,
    false,
    {
        params ["_value"];
        if (!hasInterface || {isNil "acre_player"} || {isNull acre_player}) exitWith {};
        if (_value) then {
            [vehicle acre_player, acre_player] call EFUNC(sys_intercom,updateVehicleInfoText);
        } else {
            [false] call FUNC(showVehicleInfo);
        };
    }
] call CBA_fnc_addSetting;

[
    QGVAR(initialVolumeLevel),
    "LIST",
    [LSTRING(InitialVolumeLevel_DisplayName), LSTRING(InitialVolumeLevel_Description)],
    "ACRE2",
    [
        [0, 0.25, 0.5, 0.75, 1],
        [LSTRING(VolumeWhisper), LSTRING(VolumeQuiet), LSTRING(VolumeNormal), LSTRING(VolumeLoud), LSTRING(VolumeShout)],
        2
    ],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(initialVolumeLevelLeader),
    "LIST",
    [LSTRING(InitialVolumeLevelLeader_DisplayName), LSTRING(InitialVolumeLevelLeader_Description)],
    "ACRE2",
    [
        [0, 0.25, 0.5, 0.75, 1],
        [LSTRING(VolumeWhisper), LSTRING(VolumeQuiet), LSTRING(VolumeNormal), LSTRING(VolumeLoud), LSTRING(VolumeShout)],
        2
    ],
    true
] call CBA_fnc_addSetting;
