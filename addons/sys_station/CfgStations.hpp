// Radios that fit into a station
//   rack       ACRE2 rack for it
//   mount      what holds it in the model
//   model      shown in its slot, its origin is the middle of its front
class GVAR(radios) {
    class ACRE_PRC117F {
        rack = "ACRE_VRC103";
        mount = "prc117f";
        model = QPATHTOF(data\radio_prc117f.p3d);
    };
    class ACRE_PRC152 {
        rack = "ACRE_VRC110";
        mount = "prc152";
        model = QPATHTOF(data\radio_prc152.p3d);
    };
    class ACRE_PRC148 {
        rack = "ACRE_VRC111";
        mount = "prc148";
        model = QPATHTOF(data\radio_prc148.p3d);
    };
    class ACRE_PRC77 {
        rack = "ACRE_VRC64";
        mount = "prc77";
        model = QPATHTOF(data\radio_prc77.p3d);
    };
    class ACRE_SEM70 {
        rack = "ACRE_SEM90";
        mount = "sem70";
        model = QPATHTOF(data\radio_sem70.p3d);
    };
};

// Towers a connector box belongs to
//   height         tip of the antenna above the tower's position, in metres
//   sockets        the box has as many, unless the mission says otherwise
//   mounting       what the box hangs on: its own "post", or clamps on a "mast" of the tower
//   boxPosition[]  place of the box in the tower's model space, it always stands on the ground. {}: beside the tower
class GVAR(towers) {
    class Land_TTowerBig_1_F {
        height = 40;
        sockets = 6;
        mounting = "post";
        boxPosition[] = {};
    };
    class Land_TTowerBig_2_F: Land_TTowerBig_1_F {
        height = 48;
    };
    class Land_TTowerSmall_1_F {
        height = 12;
        sockets = 2;
        mounting = "mast";
        boxPosition[] = {0.02, 0.185};
    };
    class Land_TTowerSmall_2_F: Land_TTowerSmall_1_F {
        height = 16;
        boxPosition[] = {0.38, -0.365};
    };
    class Land_Communication_F: Land_TTowerBig_1_F {
        height = 30;
        sockets = 4;
    };
};
