class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    class PORTABLE_ITEM: CBA_MiscItem {
        scope = 2;
        author = ECSTRING(main,Author);
        displayName = CSTRING(portableStation);
        descriptionShort = CSTRING(portableStation_description);
        model = QPATHTOF(data\portable_station_item.p3d);
        picture = QPATHTOF(data\portable_station_ca.paa);
        hiddenSelections[] = {"case"};
        hiddenSelectionsTextures[] = {QPATHTOF(data\portable_station_olive_light_co.paa)};

        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 180; // Fits into a larger backpack
        };
    };
};
