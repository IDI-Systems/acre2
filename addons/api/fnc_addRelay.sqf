#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Turns an object into a radio relay. Can be called again to change the settings of a relay. Runs on the server, called elsewhere it
 * is sent there.
 * What relays forward is a CBA setting. Without a radio or a rack object, the relay forwards every frequency with "all" and those of
 * its channels with "selected".
 *
 * Settings:
 * "active": On from the start, ignored for an object that already is a relay <BOOL> (default: true)
 * "antenna": Class of the antenna in CfgAcreComponents <STRING> (default: "ACRE_643CM_VHF_TNC")
 * "antennaObject": Object the height is measured from, if the antenna isn't on the relay itself <OBJECT> (default: objNull)
 * "channels": Channel of each radio in the racks, the frequency in MHz for an AN/PRC-77 or SEM 70. Without radios, the preset channels it forwards <ARRAY> (default: [])
 * "height": Height of the antenna above the object's position in m <NUMBER> (default: 6)
 * "power": Transmit power in mW, only without radios <NUMBER> (default: 5000)
 * "powerFactor": Factor for the transmit power of its radios <NUMBER> (default: 1)
 * "preset": Preset of the radios that are created in the racks from now on. Without radios, the preset of its channels <STRING> (default: "")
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
 * [tower1, [["preset", "default3"], ["channels", [1, 5]]]] call acre_api_fnc_addRelay
 *
 * Public: Yes
 */

if (canSuspend) exitWith {[FUNC(addRelay), _this] call CBA_fnc_directCall};

params [
    ["_object", objNull, [objNull]],
    ["_settings", [], [[], createHashMap]]
];

[_object, _settings] call EFUNC(sys_relay,addRelay)
