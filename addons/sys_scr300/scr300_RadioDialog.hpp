#define CODE_SPACING    0.0245

#define CONTROL_SetRelativePos(xpos,ypos) x = H_OFFSET + (xpos * 0.001); y = H_OFFSET + (ypos * 0.001);
#define CONTROL_SetDimensions(width, height) w = width * 0.001; h = height * 0.001;

#define BEGIN_CONTROL(name, parent, idval) class name: parent { idc = idval;
#define END_CONTROL        };

#define NEW_SCALE 0.85
#define SCALE (NEW_SCALE/0.8)


class SCR300_RadioDialog {
    idd = 31337;
    MovingEnable = 0;
    onUnload = QUOTE(['closeGui'] call GUI_INTERACT_EVENT);
    onLoad = QUOTE(_this call FUNC(render));
    controlsBackground[] = {"SCR300Background"};
    objects[] = {};
    class SCR300Background {
        type = CT_STATIC;
        idc = 99999;
        style = QUOTE(ST_PICTURE + ST_KEEP_ASPECT_RATIO);
        colorBackground[] = {0, 0, 0, 0};
        colorText[] = {1, 1, 1, 1};
        font = FontM;
        sizeEx = 0.04;
        x = "safezoneX";
        y = QUOTE((0.5-((1*safezoneW)/2)));
        w = QUOTE(1*safezoneW);
        h = QUOTE(1*safezoneW);

        text = QPATHTOF(Data\static\scr300_base.paa);
    };
    class controls {
        BEGIN_CONTROL(ChannelKnob,SCR300_RscPicture,106)
            x = "safezoneX";
            y = QUOTE((0.5-((1*safezoneW)/2)));
            w = QUOTE(1*safezoneW);
            h = QUOTE(1*safezoneW);
            text = QPATHTOF(Data\knobs\channel\scr300_frequency_0.paa);
        END_CONTROL

        BEGIN_CONTROL(VolumeKnob,SCR300_RscPicture,107)
            x = "safezoneX";
            y = QUOTE((0.5-((1*safezoneW)/2)));
            w = QUOTE(1*safezoneW);
            h = QUOTE(1*safezoneW);
            text = QPATHTOF(Data\knobs\volume\scr300_volume_5.paa);
        END_CONTROL

        BEGIN_CONTROL(SquelchKnob,SCR300_RscPicture,108)
            x = "safezoneX";
            y = QUOTE((0.5-((1*safezoneW)/2)));
            w = QUOTE(1*safezoneW);
            h = QUOTE(1*safezoneW);
            text = QPATHTOF(Data\knobs\squelch\scr300_squelch_0.paa);
        END_CONTROL

        BEGIN_CONTROL(ChannelKnobButton,SCR300_RscButton,201)
            x = QUOTE(safeZoneX + safeZoneW * 0.34277344);
            y = QUOTE(safeZoneY + safeZoneH * 0.44444445);
            w = QUOTE(safeZoneW * 0.09472657);
            h = QUOTE(safeZoneH * 0.15972223);
            colorBackground[] = {1, 0, 0, 0};
            text = "";
            onMouseButtonUp = "[_this,0] call acre_sys_scr300_fnc_onChannelKnobPress";
            toolTip = ECSTRING(sys_radio,ui_ChangeChannel);
        END_CONTROL

        BEGIN_CONTROL(VolumeKnobButton,SCR300_RscButton,202)
            x = QUOTE(safeZoneX + safeZoneW * 0.29394532);
            y = QUOTE(safeZoneY + safeZoneH * 0.61458334);
            w = QUOTE(safeZoneW * 0.04589844);
            h = QUOTE(safeZoneH * 0.08680556);
            colorBackground[] = {0, 1, 0, 0};
            text = "";
            onMouseButtonUp = QUOTE(_this call FUNC(onVolumeKnobPress));
            toolTip = ECSTRING(sys_radio,ui_ChangeVolume);
        END_CONTROL

        BEGIN_CONTROL(SquelchKnobButton,SCR300_RscButton,203)
            x = QUOTE(safeZoneX + safeZoneW * 0.3671875);
            y = QUOTE(safeZoneY + safeZoneH * 0.37152778);
            w = QUOTE(safeZoneW * 0.04589844);
            h = QUOTE(safeZoneH * 0.08680556);
            colorBackground[] = {0, 1, 0, 0};
            text = "";
            onMouseButtonUp = "[_this,0] call acre_sys_scr300_fnc_onSquelchKnobPress";
            toolTip = ECSTRING(sys_radio,ui_ChangeSquelch);
        END_CONTROL
    };
};
