#include "attributes.hpp"

class CBA_Extended_EventHandlers;

#define USER_SOURCE(name,phase) class name { source = "user"; animPeriod = 0; initPhase = phase; }
#define PLUG_SOURCE(number) USER_SOURCE(plug_##number,1)

// What holds the radio in a slot, one for each kind
#define MOUNT_SOURCES(slot,phase) \
    USER_SOURCE(mount_##slot##_empty,phase); \
    USER_SOURCE(mount_##slot##_prc117f,1); \
    USER_SOURCE(mount_##slot##_prc152,1); \
    USER_SOURCE(mount_##slot##_prc148,1); \
    USER_SOURCE(mount_##slot##_prc77,1); \
    USER_SOURCE(mount_##slot##_sem70,1)

#define TOWER(name,base,text) \
    class base; \
    class GVAR(name): base { \
        scope = 2; \
        scopeCurator = 2; \
        displayName = text; \
        editorCategory = QGVAR(category); \
        editorSubcategory = QGVAR(relays); \
        SLX_XEH_DISABLED = 0; \
        class EventHandlers { \
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers {}; \
        }; \
        class Attributes { \
            BOX_ATTRIBUTES; \
        }; \
    }

class CfgVehicles {
    class Static;
    class GVAR(base): Static {
        scope = 1;
        scopeCurator = 0;
        author = ECSTRING(main,Author);
        side = 3; // Zeus doesn't list objects of an unknown side
        simulation = "house";
        armor = 150;
        destrType = "DestructDefault";
        icon = "iconObject_1x1";
        mapSize = 0.6;
        vehicleClass = "Objects";
        editorCategory = QGVAR(category);
        editorSubcategory = QGVAR(relays);

        SLX_XEH_DISABLED = 0; // CBA disables it for static objects
        class EventHandlers {
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers {};
        };
    };

    class GVAR(utilityRack): GVAR(base) {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(utilityRack);
        model = QPATHTOF(data\utility_rack.p3d);
        hiddenSelections[] = {"cabinet", "lamp"};
        hiddenSelectionsTextures[] = {QPATHTOF(data\utility_rack_gray_light_co.paa), "#(argb,8,8,3)color(0.06,0.09,0.03,1,CO)"};
        hiddenSelectionsMaterials[] = {QPATHTOF(data\utility_rack_light.rvmat), QPATHTOF(data\lamp_off.rvmat)};

        EGVAR(sys_rack,relayOnly) = 1; // Nobody talks over its radios

        // The model has a box, a bracket for a mast and a post for each size. Only the box is used
        class AnimationSources {
            USER_SOURCE(size_1,0);
            USER_SOURCE(size_2,1);
            USER_SOURCE(size_3,1);
            USER_SOURCE(size_4,1);
            USER_SOURCE(size_5,1);
            PLUG_SOURCE(1);
            PLUG_SOURCE(2);
            PLUG_SOURCE(3);
            PLUG_SOURCE(4);
            PLUG_SOURCE(5);
            USER_SOURCE(bracket_1,1);
            USER_SOURCE(bracket_2,1);
            USER_SOURCE(bracket_3,1);
            USER_SOURCE(bracket_4,1);
            USER_SOURCE(bracket_5,1);
            USER_SOURCE(post_1,1);
            USER_SOURCE(post_2,1);
            USER_SOURCE(post_3,1);
            USER_SOURCE(post_4,1);
            USER_SOURCE(post_5,1);
            MOUNT_SOURCES(1,0);
            MOUNT_SOURCES(2,1);
            MOUNT_SOURCES(3,1);
            MOUNT_SOURCES(4,1);
            MOUNT_SOURCES(5,1);
            USER_SOURCE(ground,0);
            USER_SOURCE(lift,0);
            class door { source = "user"; animPeriod = 1; initPhase = 0; };
        };

        class Attributes {
            STATION_ATTRIBUTES;
            LINK_ATTRIBUTE;
        };

        class ACE_Actions {
            class ACE_MainActions {
                displayName = CSTRING(utilityRack);
                selection = "";
                distance = 4;
                condition = "true";
                position = "[0, 0.2, 0.5]";

                class GVAR(mountRadio) {
                    displayName = CSTRING(mountRadio);
                    condition = "alive _target";
                    statement = "";
                    insertChildren = QUOTE(_this call FUNC(mountChildrenActions));
                    icon = QPATHTOEF(ace_interact,data\icons\connector4.paa);
                };
                class GVAR(connectAntenna) {
                    displayName = CSTRING(connectAntenna);
                    condition = QUOTE(alive _target && {isNull (_target getVariable [ARR_2(QQGVAR(antenna),objNull)])});
                    statement = "";
                    insertChildren = QUOTE(_this call FUNC(antennaChildrenActions));
                    icon = QPATHTOEF(ace_interact,data\icons\connect.paa);
                };
                class GVAR(disconnectAntenna) {
                    displayName = CSTRING(disconnectAntenna);
                    condition = QUOTE(!isNull (_target getVariable [ARR_2(QQGVAR(antenna),objNull)]));
                    statement = QUOTE([ARR_2(QQGVAR(disconnect),[_target])] call CBA_fnc_serverEvent);
                    icon = QPATHTOEF(ace_interact,data\icons\disconnect.paa);
                };
                class GVAR(openDoor) {
                    displayName = CSTRING(openDoor);
                    condition = "alive _target && {_target animationSourcePhase 'door' < 0.5}";
                    statement = "_target animateSource ['door', 1]";
                };
                class GVAR(closeDoor) {
                    displayName = CSTRING(closeDoor);
                    condition = "alive _target && {_target animationSourcePhase 'door' >= 0.5}";
                    statement = "_target animateSource ['door', 0]";
                };
            };
        };
    };

    class GVAR(connectorBox): GVAR(base) {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(connectorBox);
        model = QPATHTOF(data\connector_box.p3d);

        class AnimationSources {
            USER_SOURCE(socket_1,0);
            USER_SOURCE(socket_2,0);
            USER_SOURCE(socket_3,0);
            USER_SOURCE(socket_4,0);
            USER_SOURCE(socket_5,1);
            USER_SOURCE(socket_6,1);
            PLUG_SOURCE(1);
            PLUG_SOURCE(2);
            PLUG_SOURCE(3);
            PLUG_SOURCE(4);
            PLUG_SOURCE(5);
            PLUG_SOURCE(6);
            USER_SOURCE(cover_1,1);
            USER_SOURCE(cover_2,1);
            USER_SOURCE(cover_3,1);
            USER_SOURCE(cover_4,1);
            USER_SOURCE(cover_5,0);
            USER_SOURCE(cover_6,0);
            USER_SOURCE(post,0);
            USER_SOURCE(clamps,1);
            USER_SOURCE(wall,1);
        };

        class Attributes {
            BOX_ATTRIBUTES;
        };

        class ACE_Actions {
            class ACE_MainActions {
                displayName = CSTRING(connectorBox);
                selection = "action";
                distance = 4;
                condition = "true";

                class GVAR(connectRadio) {
                    displayName = CSTRING(connectRadio);
                    condition = "alive _target";
                    statement = "";
                    insertChildren = QUOTE(_this call FUNC(connectChildrenActions));
                    icon = QPATHTOEF(ace_interact,data\icons\connect.paa);
                };
                class GVAR(disconnectRadio) {
                    displayName = CSTRING(disconnectRadio);
                    condition = "true";
                    statement = "";
                    insertChildren = QUOTE(_this call FUNC(disconnectChildrenActions));
                    icon = QPATHTOEF(ace_interact,data\icons\disconnect.paa);
                };
            };
        };
    };

    // One for each socket of a connector box, so that a radio is connected to it as to a ground spike
    class House;
    class GVAR(socket): House {
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(connectorBox);
        model = "\A3\Weapons_F\empty.p3d";
        destrType = "DestructNo";
        acre_antennaPosFnc = QFUNC(getSocketPosition);

        class AcreComponents {
            componentName = "ACRE_123CM_VHF_TNC";
            compatibleRadios[] = {"ACRE_PRC117F", "ACRE_PRC152", "ACRE_PRC148", "ACRE_PRC77", "ACRE_SEM70"};
        };
    };

    TOWER(towerSmall1,Land_TTowerSmall_1_F,CSTRING(towerSmall1));
    TOWER(towerSmall2,Land_TTowerSmall_2_F,CSTRING(towerSmall2));
    TOWER(towerBig1,Land_TTowerBig_1_F,CSTRING(towerBig1));
    TOWER(towerBig2,Land_TTowerBig_2_F,CSTRING(towerBig2));
    TOWER(towerCommunication,Land_Communication_F,CSTRING(towerCommunication));

    class Logic;
    class Module_F: Logic {
        class ModuleDescription;
    };

    class GVAR(moduleTower): Module_F {
        scope = 2;
        scopeCurator = 2;
        author = ECSTRING(main,Author);
        displayName = CSTRING(moduleTower);
        category = QEGVAR(api,mission_setup);
        icon = "\a3\Modules_F_Curator\Data\iconRadio_ca.paa";
        function = QFUNC(moduleTower);
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 1;

        class Attributes {
            class GVAR(towerClass) {
                displayName = CSTRING(towerClass);
                tooltip = CSTRING(towerClass_tooltip);
                property = QGVAR(towerClass);
                control = "Combo";
                typeName = "STRING";
                defaultValue = QUOTE(QQGVAR(towerBig1));
                expression = QUOTE(_this setVariable [ARR_2(QQGVAR(towerClass),_value)]);
                class Values {
                    class big1 { name = CSTRING(towerBig1); value = QGVAR(towerBig1); };
                    class big2 { name = CSTRING(towerBig2); value = QGVAR(towerBig2); };
                    class small1 { name = CSTRING(towerSmall1); value = QGVAR(towerSmall1); };
                    class small2 { name = CSTRING(towerSmall2); value = QGVAR(towerSmall2); };
                    class communication { name = CSTRING(towerCommunication); value = QGVAR(towerCommunication); };
                };
            };
            STATION_ATTRIBUTES;
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(moduleTower_description);
            position = 1;
            direction = 1;
        };
    };

    class GVAR(moduleEdit): Module_F {
        scope = 1;
        scopeCurator = 2;
        author = ECSTRING(main,Author);
        displayName = CSTRING(moduleEdit);
        category = QEGVAR(api,mission_setup);
        icon = "\a3\Modules_F_Curator\Data\iconRadio_ca.paa";
        function = QFUNC(moduleEdit);
        functionPriority = 1;
        isGlobal = 1;
        isTriggerActivated = 0;
        curatorCanAttach = 1;

        class ModuleDescription: ModuleDescription {
            description = CSTRING(moduleEdit_description);
        };
    };
};

class CfgEditorCategories {
    class GVAR(category) {
        displayName = "ACRE2";
    };
};

class CfgEditorSubcategories {
    class GVAR(relays) {
        displayName = CSTRING(relays);
    };
};
