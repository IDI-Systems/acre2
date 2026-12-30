class CfgWeapons {
    class ACRE_BaseRadio;
    class CBA_MiscItem_ItemInfo;

    class ACRE_SCR300: ACRE_BaseRadio {
        displayName = QUOTE(NAME_SCR300);
        useActionTitle = QUOTE(NAME_SCR300);
        picture = QPATHTOF(Data\static\scr300_icon_co.paa);
        model = QPATHTOF(Data\Models\acre_scr300.p3d);
        descriptionShort = "SCR-300 VHF Radio";

        scopeCurator = 2;
        scope = 2;

        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 125;
            allowedSlots[] = {901};
            scope = 0;
        };

        class Library {
            libTextDesc = QUOTE(NAME_SCR300);
        };

        EGVAR(arsenalStats,frequencyMin) = 40000e3;
        EGVAR(arsenalStats,frequencyMax) = 48000e3;
        EGVAR(arsenalStats,transmitPower) = 500;
        EGVAR(arsenalStats,effectiveRange) = "4-5km";
        EGVAR(arsenalStats,externalSpeaker) = 0;
    };

    RADIO_ID_LIST(ACRE_SCR300)
};
