#define COMPONENT sys_scr300
#define COMPONENT_BEAUTIFIED SCR-300
#include "\idi\acre\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#ifdef DEBUG_ENABLED_SYS_SCR300
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_ENABLED_SYS_SCR399
    #define DEBUG_SETTINGS DEBUG_SETTINGS_SYS_SCR300
#endif

#include "\idi\acre\addons\main\script_macros.hpp"

#define NAME_SCR300 SCR-300

#define MAIN_DISPLAY (findDisplay 31337)

#include "\idi\acre\addons\sys_components\script_acre_component_defines.hpp"
