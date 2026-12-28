#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

// CBA Settings
#include "initSettings.inc.sqf"

// All relays, kept by the server and sent to every client. May already be there for a player who joins later
if (isNil QGVAR(relays)) then {
    GVAR(relays) = [];
};

// Radio base class -> frequency range, sensitivity
DGVAR(radioRanges) = createHashMap;
DGVAR(sensitivities) = createHashMap;

DGVAR(missingChannels) = createHashMap; // [preset, channel] a warning was already given for

if (isServer) then {
    GVAR(nextRelayId) = 0;

    [QGVAR(addRelay), LINKFUNC(addRelay)] call CBA_fnc_addEventHandler;
    [QGVAR(removeRelay), LINKFUNC(removeRelay)] call CBA_fnc_addEventHandler;
    [QGVAR(setRelayActive), LINKFUNC(setRelayActive)] call CBA_fnc_addEventHandler;
};

if (hasInterface) then {
    DGVAR(antennas) = createHashMap; // Radio ID -> [time, antennas]
    DGVAR(nodes) = createHashMap; // Frequency -> [time, list of relays it belongs to, relays that forward it, behaviour]
    DGVAR(ways) = createHashMap; // Radio pair -> last search, see fnc_getWay

    DGVAR(sections) = createHashMap; // Section ID -> last value, see fnc_calcSection
    DGVAR(sectionRevision) = 0; // Goes up with every answer

    DGVAR(links) = createHashMap; // [from, to, frequency] -> [dBm, what it was calculated for]
    DGVAR(linkRevision) = 0; // Goes up with every new value
    DGVAR(linkQualities) = createHashMap; // Frequency -> [revision, relays, links as qualities]
    DGVAR(linkFrequencies) = createHashMap; // Frequency -> time of the last use
    DGVAR(linkPlaces) = createHashMap; // Relay ID -> [antenna, number of the place, time]
    DGVAR(linkPlaceCount) = 0;
    DGVAR(linkState) = []; // What the queue was made for
    DGVAR(linkQueue) = []; // Requests to send
    DGVAR(linksOpen) = createHashMap; // [from, to, frequency] -> [what it is calculated for, time sent]
};

ADDON = true;
