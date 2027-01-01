#define COMPONENT sys_relay
#define COMPONENT_BEAUTIFIED Relay
#include "\idi\acre\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#ifdef DEBUG_ENABLED_SYS_RELAY
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_SYS_RELAY
    #define DEBUG_SETTINGS DEBUG_SETTINGS_SYS_RELAY
#endif

#include "\idi\acre\addons\main\script_macros.hpp"

// Signal values of sys_signal in dBm: still calculating (asked again right away), no signal, lowest value that counts as a signal
#define SIGNAL_PENDING -992
#define SIGNAL_NONE -999
#define SIGNAL_MIN_VALID -500

// What a signal depends on besides its two ends, frequency and power
#define SIGNAL_SETTINGS [EGVAR(sys_signal,signalModel), EGVAR(sys_signal,terrainScaling), EGVAR(sys_signal,omnidirectionalRadios)]

// What relays forward, the values of the setting: everything in the range of their radios, or only the frequency each radio is set to
#define BEHAVIOUR_ALL "all"
#define BEHAVIOUR_SELECTED "selected"
#define FREQUENCY_TOLERANCE 0.001 // MHz

// Radios whose presets a relay without radios can use, in this order, and radios without channels that can be chosen by number
#define PRESET_RADIOS ["ACRE_PRC117F", "ACRE_PRC152", "ACRE_PRC148"]
#define HAND_TUNED_RADIOS ["ACRE_PRC77", "ACRE_SEM70"]

// Defaults of a relay
#define DEFAULT_ANTENNA "ACRE_643CM_VHF_TNC"
#define DEFAULT_HEIGHT 6 // m
#define DEFAULT_POWER 5000 // mW
#define DEFAULT_SENSITIVITY [-118, -50] // dBm, for a relay without a radio

// Section: the path between a radio and a relay
#define SECTION_INTERVAL 0.2 // s, shortest time between two requests
#define SECTION_REFRESH 20 // s, calculated again when nothing has changed
#define SECTION_TIMEOUT 30 // s, for an answer that never comes
#define SECTION_MOVED 5 // m, calculated again when an end has moved this far
#define SECTION_MOVED_SEARCH 50 // m, the same for a section that isn't in use
#define SECTION_TURNED 0.9 // cosine of the angle
#define SECTION_MAX_AGE 180 // s, not used any more after that
#define SECTION_MAX_MOVE 500 // m, not used any more after that
#define SECTION_MAX_DISTANCE 30000 // m, never calculated

// Way: from the transmitter over one or more relays to the receiver
#define WAY_TIME 1 // s between two searches for a better one
#define WAY_HOLD_TIME 1 // s a transmission is held back at most while the first sections are calculated
#define ENDS_SHORTEST 3 // relays asked at each end: those with the shortest way over them
#define ENDS_NEAREST 2 // and those closest to that end

#define NODES_TIME 1 // s
#define ANTENNAS_TIME 0.2 // s

// Link: the path between two relays
#define LINK_CHECK_INTERVAL 1 // s
#define LINK_MOVE_INTERVAL 5 // s between two updates of a moving relay
#define LINK_MAX_OPEN 4 // requests at a time
#define LINK_KEEP 600 // s, after a frequency was last used
#define LINK_PREPARE_MAX 600 // MHz, the player's radios above that are not prepared (AN/PRC-343)

#define RELAY_CHECK_INTERVAL 1 // s
#define CACHE_CLEANUP_INTERVAL 10 // s
#define CACHE_MAX_AGE 200 // s
#define START_CHANNELS_TIMEOUT 30 // s
