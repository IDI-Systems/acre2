#define COMPONENT sys_station
#define COMPONENT_BEAUTIFIED Relay Station
#include "\idi\acre\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#ifdef DEBUG_ENABLED_SYS_STATION
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_SYS_STATION
    #define DEBUG_SETTINGS DEBUG_SETTINGS_SYS_STATION
#endif

#include "\idi\acre\addons\main\script_macros.hpp"

#define MAX_SLOTS 5 // Of the utility rack. A station has as many as its config says
#define SLOT_COUNT(station) getNumber (configOf station >> QGVAR(slots))
#define DEFAULT_RADIO(station) getText (configOf station >> QGVAR(defaultRadio))

// Slot of a station: [rack ID, radio class, radio ID, channel or frequency it starts with], "" for what it doesn't have
#define SLOT_RACK 0
#define SLOT_CLASS 1
#define SLOT_RADIO 2
#define SLOT_CHANNEL 3

// Antennas: the one a station has itself, and the ground spike on its mast
#define OWN_ANTENNA "ACRE_123CM_VHF_TNC"
#define OWN_ANTENNA_HEIGHT 2 // m
#define MAST_CLASS "vhf30108Item"
#define CABLE_REACH(station) getNumber (configOf station >> QGVAR(cableLength)) // m
#define CABLE_TOLERANCE 1 // m, for an object that settles after the start

// What a station does
#define MODE_RELAY "relay"
#define MODE_OPERATOR "operator" // Players use it like a shared radio

// Portable station
#define PORTABLE_ITEM ACRE_PortableStation
#define SETUP_DISTANCE 1.2 // m in front of the player

// Connector box
#define MIN_SOCKETS 2
#define MAX_SOCKETS 6
#define DEFAULT_SOCKETS 4
#define DEFAULT_BOX_ANTENNA "ACRE_123CM_VHF_TNC" // Stands in until there is a tower antenna with its own gain data
#define DEFAULT_BOX_HEIGHT 12 // m, without a tower
#define TOWER_DISTANCE 30 // m, a box without a tower looks for one this close
#define BOX_GAP 0.5 // m between a tower and its box
#define RACK_GAP 1.5 // m between a box and the utility rack next to it

// Cable
#define CABLE_HELPER QEGVAR(sys_core,connectorHelper)
#define CABLE_ROPE QEGVAR(sys_core,connectorWire)
#define CABLE_SLACK 0.5 // Share of the distance
#define CABLE_SLACK_MAX 2 // m
#define CABLE_SEGMENT 0.15 // m, length of its straight pieces
#define CABLE_SEGMENTS_MAX 50
#define CABLE_HELPER_HEIGHT 0.025 // m, its middle above the position it is given
#define CABLE_SETTLE_TIME 3 // s, until the cable has come to rest
#define CABLE_MOVED 0.3 // m, laid again when an end has moved this far

#define STATION_CHECK_INTERVAL 1 // s
#define CONNECT_TRIES 5 // Checks a new station looks for an antenna, one placed with it may take a moment

// Zeus dialog
#define EDIT_DISTANCE 5 // m
#define IDC_EDIT_TITLE 7311
#define IDC_EDIT_BACKGROUND 7312
#define EDIT_X 0.2
#define EDIT_W 0.6
#define EDIT_ROW 0.05
