#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"acre_sys_radio", "acre_sys_zeus"};
        author = ECSTRING(main,Author);
        authors[] = {"Jaynus", "Nou", "3Mydlo3"}; // 3Mydlo3 - Initial volume level settings (ArmaForces/Mods#160)
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"

class RscText;
class RscProgress;
class RscStructuredText;
class RscPictureKeepAspect;
class RscControlsGroupNoScrollbars;

#include "RscTitles.hpp"
#include "RscInGameUI.hpp"
#include "CfgUIGrids.hpp"
