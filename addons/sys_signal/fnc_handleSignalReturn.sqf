#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Return function for signal calculation. Will be called after signal has been calculated in the extension.
 *
 * Arguments:
 * 0: Receiving radio ID and signal cache entry <ARRAY>
 * 1: Antenna and Signal Strength <ARRAY>
 *
 * Return Value:
 * None
 *
 *
 * Public: No
 */

params ["_args", "_result"];
_args params ["_receiverClass", "_cacheEntry"];

// The entry is changed in place. If the transmission ended in the meantime, it's no longer in the cache and the result is dropped with it.
_cacheEntry params ["_count", "_maxSignal", "_currentAntenna"];

if (_result isNotEqualTo []) then {
    _result params ["_id", "_signal"];
    TRACE_4("",_id,_signal,_maxSignal,_currentAntenna);

    if (_id == _currentAntenna || {_signal > _maxSignal}) then {
        private _Px = 0;
        if (_maxSignal >= -500) then {
            private _realRadioRx = [_receiverClass] call EFUNC(sys_radio,getRadioBaseClassname);
            private _min = getNumber (configFile >> "CfgAcreComponents" >> _realRadioRx >> "sensitivityMin");
            private _max = getNumber (configFile >> "CfgAcreComponents" >> _realRadioRx >> "sensitivityMax");

            _Px = (((_maxSignal - _min) / (_max - _min)) max 0.0) min 1.0;
        };

        _cacheEntry set [1, _signal];
        _cacheEntry set [2, _id];
        _cacheEntry set [3, _Px];

        if (count _result > 3) then {
            ACRE_DEBUG_SIGNAL_FILE = _result select 3;
        };
    };
};

_cacheEntry set [0, _count - 1];
