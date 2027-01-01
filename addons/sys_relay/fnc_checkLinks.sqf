#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Keeps the links between the relays up to date, every second on every client. They are calculated ahead, as a way over several relays
 * would need too many of them at once. Only for the frequencies of the player's own radios and those that were needed lately.
 * A dedicated server can't do this for everyone: the extension has no terrain there.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call acre_sys_relay_fnc_checkLinks
 *
 * Public: No
 */

if (!GVAR(enabled) || {round GVAR(maxRelays) < 2} || {GVAR(relays) isEqualTo []} || {!ACRE_MAP_LOADED} || {!ACRE_DATA_SYNCED}) exitWith {};

private _time = diag_tickTime;

{
    private _channel = [_x, "getCurrentChannelData"] call EFUNC(sys_data,dataEvent);
    if (isNil "_channel") then {continue};

    private _frequency = _channel getVariable ["frequencyRX", 0];
    if (_frequency > 0 && {_frequency <= LINK_PREPARE_MAX}) then {
        GVAR(linkFrequencies) set [_frequency, _time];
    };
} forEach ([] call EFUNC(sys_data,getPlayerRadioList));

{
    GVAR(linkFrequencies) deleteAt _x;
} forEach (keys GVAR(linkFrequencies) select {_time - (GVAR(linkFrequencies) get _x) > LINK_KEEP});

private _frequencies = keys GVAR(linkFrequencies);
_frequencies sort true;
private _nodes = _frequencies apply {[_x] call FUNC(getNodes)};

// A place gets a new number when its relay has moved, so its links no longer match
private _checked = [];
{
    {
        _x params ["_id", "", "", "_antenna"];
        if (_id in _checked) then {continue};
        _checked pushBack _id;

        private _isNew = true;
        private _place = GVAR(linkPlaces) get _id;
        if (!isNil "_place") then {
            _place params ["_oldAntenna", "", "_placeTime"];
            _isNew = _time - _placeTime > LINK_MOVE_INTERVAL && {
                (_oldAntenna select 2) != (_antenna select 2)
                || {(_oldAntenna select 0) distance (_antenna select 0) > SECTION_MOVED}
                || {(_oldAntenna select 1) vectorCos (_antenna select 1) < SECTION_TURNED}
            };
        };
        if (_isNew) then {
            GVAR(linkPlaceCount) = GVAR(linkPlaceCount) + 1;
            GVAR(linkPlaces) set [_id, [_antenna, GVAR(linkPlaceCount), _time]];
        };
    } forEach _x;
} forEach _nodes;

// Answers that never came
private _lost = keys GVAR(linksOpen) select {_time - (GVAR(linksOpen) get _x select 1) > SECTION_TIMEOUT};
{
    GVAR(linksOpen) deleteAt _x;
} forEach _lost;

private _settings = SIGNAL_SETTINGS;
private _state = [_settings, _frequencies, _nodes apply {_x apply {[_x select 0, GVAR(linkPlaces) get (_x select 0) select 1, _x select 2]}}];
if (_lost isEqualTo [] && {_state isEqualTo GVAR(linkState)}) exitWith {};
GVAR(linkState) = _state;

// Every link without a value for this state. The frequency used last comes first, a transmission may be waiting for it
GVAR(linkQueue) = [];
private _order = [];
{
    _order pushBack [GVAR(linkFrequencies) get _x, _forEachIndex];
} forEach _frequencies;
_order sort false;

{
    private _index = _x select 1;
    private _frequency = _frequencies select _index;
    private _relays = _nodes select _index;
    {
        _x params ["_from", "", "_power"];
        (GVAR(linkPlaces) get _from) params ["_fromAntenna", "_fromNumber"];
        {
            private _to = _x select 0;
            if (_to == _from) then {continue};

            (GVAR(linkPlaces) get _to) params ["_toAntenna", "_toNumber"];
            private _key = [_from, _to, _frequency];
            private _signature = [_settings, _fromNumber, _toNumber, _power];
            if (
                (GVAR(links) getOrDefault [_key, []]) param [1, []] isEqualTo _signature
                || {(GVAR(linksOpen) getOrDefault [_key, []]) param [0, []] isEqualTo _signature}
            ) then {continue};

            if ((_fromAntenna select 0) distance (_toAntenna select 0) > SECTION_MAX_DISTANCE) then {
                GVAR(links) set [_key, [SIGNAL_NONE, _signature]];
                GVAR(linkRevision) = GVAR(linkRevision) + 1;
            } else {
                GVAR(linkQueue) pushBack [_key, _signature, _fromAntenna, _toAntenna];
            };
        } forEach _relays;
    } forEach _relays;
} forEach _order;

call FUNC(sendLinks);
