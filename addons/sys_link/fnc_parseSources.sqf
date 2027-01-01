#include "script_component.hpp"
/*
 * Author: OverlordZorn
 * Returns the usable sources of a loudspeaker.
 *
 * Arguments:
 * 0: Sources <OBJECT, ARRAY>
 *
 * Return Value:
 * Different, existing units <ARRAY>
 *
 * Example:
 * [[unit1, objNull]] call acre_sys_link_fnc_parseSources
 *
 * Public: No
 */

params ["_sources"];

if (_sources isEqualType objNull) then {
    _sources = [_sources];
};

_sources = _sources select {_x isEqualType objNull && {!isNull _x}};
_sources arrayIntersect _sources
