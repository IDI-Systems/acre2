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

// Distance at which a loudspeaker is barely audible, as loud as an external radio speaker
#define DEFAULT_RANGE 50
// Every loudspeaker needs its own sound channel for every speaker
#define MAX_LOUDSPEAKERS 3
// Unmute speakers before their loudspeakers are in range
#define UNMUTE_MARGIN 50
// Longest distance of acre_sys_core_fnc_findOcclusion
#define MAX_OCCLUSION_DISTANCE 149

// Beside its angle a loudspeaker gets quieter over this many degrees, down to the volume behind it
#define FALLOFF_ANGLE 90
#define REAR_VOLUME 0.45

// Output of a loudspeaker, object or position ASL
#define OUTPUT_POSITION(output) (if (output isEqualType []) then {output} else {output modelToWorldVisualWorld [0, 0, 0]})

#define EARS ["left", "center", "right"]
