class RscText;
class RscButtonMenuOK;
class RscButtonMenuCancel;

// Settings of a station or connector box for Zeus, fnc_openEdit adds a line for each and puts everything in its place
class GVAR(edit) {
    idd = -1;
    movingEnable = 0;
    onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(editDisplay),_this select 0)]);

    class ControlsBackground {
        class title: RscText {
            idc = IDC_EDIT_TITLE;
            x = EDIT_X;
            y = 0.2;
            w = EDIT_W;
            h = 0.045;
            colorBackground[] = {"(profileNamespace getVariable ['GUI_BCG_RGB_R',0.13])", "(profileNamespace getVariable ['GUI_BCG_RGB_G',0.54])", "(profileNamespace getVariable ['GUI_BCG_RGB_B',0.21])", 1};
        };
        class background: title {
            idc = IDC_EDIT_BACKGROUND;
            y = 0.25;
            h = 0.5;
            colorBackground[] = {0, 0, 0, 0.7};
        };
    };
    class Controls {
        class ok: RscButtonMenuOK {
            x = 0.68;
            y = 0.76;
            w = 0.12;
            h = 0.045;
        };
        class cancel: RscButtonMenuCancel {
            x = EDIT_X;
            y = 0.76;
            w = 0.12;
            h = 0.045;
        };
    };
};
