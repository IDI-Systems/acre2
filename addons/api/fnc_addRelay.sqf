#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Turns an object into a radio relay. Can be called again to change the settings of a relay. Runs on the server, called elsewhere it
 * is sent there.
 * Without a radio or a rack object, the relay forwards every frequency.
 *
 * Settings:
 * "active": On from the start, ignored for an object that already is a relay <BOOL> (default: true)
 * "mode": "simple" forwards everything in the range of its radios, "tuned" only what they are set to <STRING> (default: "simple")
 * "antenna": Class of the antenna in CfgAcreComponents <STRING> (default: "ACRE_643CM_VHF_TNC")
 * "height": Height of the antenna above the object's position in m <NUMBER> (default: 6)
 * "power": Transmit power in mW, only without radios <NUMBER> (default: 5000)
 * "powerFactor": Factor for the transmit power of its radios <NUMBER> (default: 1)
 * "radio": ID of the radio it uses <STRING> (default: "")
 * "rackObject": Object with racks, the relay uses the radios in them <OBJECT> (default: objNull)
 *
 * Arguments:
 * 0: Object <OBJECT>
 * 1: Settings <HASHMAP or ARRAY> (default: [])
 *
 * Return Value:
 * Accepted <BOOL>
 *
 * Example:
 * [tower1, [["height", 20], ["power", 20000]]] call acre_api_fnc_addRelay
 *
 * Public: Yes
 */

params [
    ["_object", objNull, [objNull]],
    ["_settings", [], [[], createHashMap]]
];

[_object, _settings] call EFUNC(sys_relay,addRelay)
