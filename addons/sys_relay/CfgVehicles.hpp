class CBA_Extended_EventHandlers;

// Radio in a rack at the foot of a tower
#define TERMINAL_RACK(num) \
    class Rack_##num { \
        displayName = CSTRING(rack##num); \
        shortName = CSTRING(rack##num##Short); \
        componentName = "ACRE_VRC103"; \
        allowedPositions[] = {"external"}; \
        disabledPositions[] = {}; \
        defaultComponents[] = {}; \
        mountedRadio = "ACRE_PRC117F"; \
        isRadioRemovable = 0; \
        intercom[] = {}; \
    }

// Start values, only read once by fnc_initTower
#define TOWER_CHANNEL(num) \
    class GVAR(channel##num) { \
        displayName = CSTRING(channel##num); \
        tooltip = CSTRING(channel_tooltip); \
        property = QGVAR(channel##num); \
        control = "EditShort"; \
        typeName = "NUMBER"; \
        validate = "number"; \
        defaultValue = QUOTE(num); \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(channel##num),_value)]); \
    }

#define TOWER_ATTRIBUTES \
    class GVAR(active) { \
        displayName = CSTRING(active); \
        tooltip = CSTRING(active_tooltip); \
        property = QGVAR(active); \
        control = "Checkbox"; \
        typeName = "BOOL"; \
        defaultValue = "true"; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(active),_value)]); \
    }; \
    class GVAR(mode) { \
        displayName = CSTRING(mode); \
        tooltip = CSTRING(mode_tooltip); \
        property = QGVAR(mode); \
        control = "Combo"; \
        typeName = "STRING"; \
        defaultValue = "'simple'"; \
        class Values { \
            class simple { \
                name = CSTRING(mode_simple); \
                value = MODE_SIMPLE; \
            }; \
            class tuned { \
                name = CSTRING(mode_tuned); \
                value = MODE_TUNED; \
            }; \
        }; \
        expression = QUOTE(_this setVariable [ARR_2(QQGVAR(mode),_value)]); \
    }

class CfgVehicles {
    // The radios of a tower are in a terminal at its foot. The center of a tower is too high up for ACRE2's racks, which can only be
    // used within 10 m
    class Land_DataTerminal_01_F;
    class GVAR(terminalMedium): Land_DataTerminal_01_F {
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(terminal);

        class AcreRacks {
            TERMINAL_RACK(1);
        };

        class ACE_Actions {
            class ACE_MainActions {
                displayName = CSTRING(terminal);
                selection = "";
                distance = 4;
                condition = "true";
                position = "[0, 0, 0.5]";
            };
        };
    };
    class GVAR(terminalLarge): GVAR(terminalMedium) {
        class AcreRacks {
            TERMINAL_RACK(1);
            TERMINAL_RACK(2);
            TERMINAL_RACK(3);
        };
    };

    class Land_TTowerSmall_1_F;
    class GVAR(towerMedium): Land_TTowerSmall_1_F {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(towerMedium);
        editorCategory = QGVAR(category);
        editorSubcategory = QGVAR(towers);

        GVAR(antenna) = "ACRE_643CM_VHF_TNC";
        GVAR(height) = 12;
        GVAR(power) = 5000;
        GVAR(powerFactor) = 1;
        GVAR(terminal) = QGVAR(terminalMedium);
        GVAR(terminalOffset)[] = {3, -3};

        SLX_XEH_DISABLED = 0; // CBA disables it for static objects
        class EventHandlers {
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers {};
        };

        class Attributes {
            TOWER_ATTRIBUTES;
            TOWER_CHANNEL(1);
        };
    };

    class Land_TTowerBig_1_F;
    class GVAR(towerLarge): Land_TTowerBig_1_F {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(towerLarge);
        editorCategory = QGVAR(category);
        editorSubcategory = QGVAR(towers);

        GVAR(antenna) = "ACRE_643CM_VHF_TNC";
        GVAR(height) = 40;
        GVAR(power) = 20000;
        GVAR(powerFactor) = 2;
        GVAR(terminal) = QGVAR(terminalLarge);
        GVAR(terminalOffset)[] = {4, -6}; // Between two legs

        SLX_XEH_DISABLED = 0;
        class EventHandlers {
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers {};
        };

        class Attributes {
            TOWER_ATTRIBUTES;
            TOWER_CHANNEL(1);
            TOWER_CHANNEL(2);
            TOWER_CHANNEL(3);
        };
    };
};

class CfgEditorCategories {
    class GVAR(category) {
        displayName = "ACRE2";
    };
};

class CfgEditorSubcategories {
    class GVAR(towers) {
        displayName = CSTRING(relays);
    };
};
