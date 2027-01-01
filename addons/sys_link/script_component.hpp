#define COMPONENT sys_link
#define COMPONENT_BEAUTIFIED Voice Links
#include "\idi\acre\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#ifdef DEBUG_ENABLED_SYS_LINK
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_SYS_LINK
    #define DEBUG_SETTINGS DEBUG_SETTINGS_SYS_LINK
#endif

#include "\idi\acre\addons\main\script_macros.hpp"

// Smaller changes of the quality are not worth the network traffic
#define MIN_QUALITY_CHANGE 0.01

#define EARS ["left", "center", "right"]
