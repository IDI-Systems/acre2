#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Returns what the local player or spectator hears of a speaking unit from loudspeakers, only the nearest ones.
 *
 * Arguments:
 * 0: Unit that is speaking <OBJECT>
 *
 * Return Value:
 * Sources, in the format of acre_sys_core_fnc_sendRadioSpeaker <ARRAY>
 *
 * Example:
 * [unit1] call acre_sys_link_fnc_getLoudspeakerSources
 *
 * Public: No
 */

params ["_unit"];

private _vehicle = vehicle ([acre_player, cameraOn] select ACRE_IS_SPECTATOR);

private _inRange = [];
{
    if (_unit in (_y get "sources")) then {
        private _loudspeaker = _y;
        private _range = _loudspeaker get "range";
        private _angle = _loudspeaker get "angle";
        {
            private _position = OUTPUT_POSITION(_x);
            private _distance = _position vectorDistance ACRE_LISTENER_POS;
            if (_distance < _range && {_x isEqualType [] || {!isNull _x}}) then {
                private _level = 1;
                if (_angle < 360 && {_x isNotEqualTo _vehicle}) then {
                    private _front = _loudspeaker get "direction";
                    if (_x isEqualType objNull) then {
                        _front = _x vectorModelToWorldVisual ([_front, [0, 1, 0]] select (_front isEqualTo []));
                    };
                    if (_front isNotEqualTo [] && {_distance > 0}) then {
                        private _offAxis = acos (-1 max (_front vectorCos (ACRE_LISTENER_POS vectorDiff _position)) min 1);
                        _level = linearConversion [_angle / 2, (_angle / 2 + FALLOFF_ANGLE) min 180, _offAxis, 1, REAR_VOLUME, true];
                    };
                };
                // One that points away counts as farther away. The index keeps sort from comparing the rest
                _inRange pushBack [_distance / (_range * _level), count _inRange, _distance, _x, _position, _loudspeaker, _level];
            };
        } forEach (_loudspeaker get "outputs");
    };
} forEach GVAR(loudspeakers);

if (count _inRange > MAX_LOUDSPEAKERS) then {
    _inRange sort true;
    _inRange resize MAX_LOUDSPEAKERS;
};

_inRange apply {
    _x params ["", "", "_distance", "_output", "_position", "_loudspeaker", "_level"];

    private _direction = _position vectorDiff ACRE_LISTENER_POS;
    private _audible = 1;
    if (_output isNotEqualTo _vehicle) then {
        private _start = _position;
        if (_distance > MAX_OCCLUSION_DISTANCE) then {
            _start = ACRE_LISTENER_POS vectorAdd (_direction vectorMultiply (MAX_OCCLUSION_DISTANCE / _distance));
        };

        private _object = objNull;
        private _occlusion = 1;
        if (_output isEqualType objNull) then {
            _object = _output;
            _occlusion = [_start, ACRE_LISTENER_POS, _object] call EFUNC(sys_core,findOcclusion);
        } else {
            // findOcclusion keeps its result on the object, positions need their own cache
            (GVAR(occlusions) getOrDefault [_output, [1, -1]]) params ["_cached", "_expires"];
            if (diag_tickTime > _expires) then {
                _cached = [_start, ACRE_LISTENER_POS, _object] call EFUNC(sys_core,findOcclusion);
                GVAR(occlusions) set [_output, [_cached, diag_tickTime + 0.2 + random 0.1]];
            };
            _occlusion = _cached;
        };

        _audible = ((1 - ([_object] call EFUNC(sys_attenuate,getUnitAttenuate))) * _occlusion)^3;
    };

    [
        ((_loudspeaker get "volume") * _level)^3 * EGVAR(sys_core,globalVolume) * _audible,
        _loudspeaker get "quality",
        0,
        true,
        // The plugin has a fixed curve for the volume over the distance, so bring louder loudspeakers closer
        ACRE_LISTENER_POS vectorAdd (_direction vectorMultiply (DEFAULT_RANGE / (_loudspeaker get "range")))
    ]
}
