#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out the language tags of the Zeus view: one beside each given unit, with the abbreviation of the language
 * it currently speaks (published by every client with FUNC(publishLanguage)).
 * - A plate beside the head, without a tail - the speech bubble above the head means the unit is talking.
 * - Crew of one vehicle: one tag per language, stacked, as the seats are too close together for one each.
 * - Left out: units without a published language, dead or hidden ones, virtual ones (Zeus and headless client slots)
 *   and units off screen or beyond ZEUS_RANGE.
 *
 * Arguments:
 * 0: Units <ARRAY>
 *
 * Return Value:
 * Icons, far to near <ARRAY>
 * - 0: Distance to the camera <NUMBER>
 * - 1: Running number <NUMBER>
 * - 2: drawIcon3D arguments <ARRAY>
 *
 * Example:
 * private _icons = [allPlayers] call acre_sys_babel_fnc_getZeusIcons;
 *
 * Public: No
 */

params [["_units", [], [[]]]];

// babel not in use
if (EGVAR(sys_core,languages) isEqualTo []) exitWith {[]};

private _cameraPos = AGLToASL (positionCameraToWorld [0, 0, 0]);
([] call FUNC(getIconScale)) params ["_scaleW", "_scaleH", "_scaleOffset"];

// vehicle -> [position of the first tag, languages shown so far]
private _vehicles = createHashMap;
private _icons = [];

{
    private _unit = _x;
    if (!alive _unit || {isObjectHidden _unit} || {_unit isKindOf "VirtualMan_F"}) then {continue};
    private _languageId = _unit getVariable [QGVAR(languageId), LANGUAGE_NONE];
    if (_languageId == LANGUAGE_NONE) then {continue};

    private _pos = _unit modelToWorldVisualWorld (_unit selectionPosition ["pilot", "Memory"]);
    private _stack = 0;

    private _vehicle = objectParent _unit;
    if (!isNull _vehicle) then {
        (_vehicles getOrDefault [hashValue _vehicle, [_pos, []], true]) params ["_firstPos", "_shown"];
        _pos = _firstPos;
        _stack = [count _shown, -1] select (_languageId in _shown);
        _shown pushBackUnique _languageId;
    };
    if (_stack < 0) then {continue};

    private _distance = _pos vectorDistance _cameraPos;
    if (_distance > ZEUS_RANGE) then {continue};
    private _screenPos = worldToScreen ASLToAGL _pos;
    if (_screenPos isEqualTo []) then {continue};

    private _size = ZEUS_SIZE * (sqrt (ZEUS_SIZE_DISTANCE / (_distance max ZEUS_SIZE_DISTANCE)) max ZEUS_SIZE_MIN);
    private _alpha = ZEUS_OPACITY * linearConversion [ZEUS_RANGE / 2, ZEUS_RANGE, _distance, 1, 0, true];

    // beside the head: the position is shifted on the screen, so plate and text move together
    _screenPos params ["_screenX", "_screenY"];
    private _direction = screenToWorldDirection [_screenX + ZEUS_OFFSET_X * _size, _screenY + _stack * ZEUS_STACK_OFFSET * _size];
    _pos = ASLToAGL (_cameraPos vectorAdd (vectorNormalized _direction vectorMultiply _distance));

    private _color = +GVAR(colorContrast);
    _color set [3, (_color param [3, 1]) * _alpha];
    private _textColor = +GVAR(colorBase);
    _textColor set [3, (_textColor param [3, 1]) * _alpha];

    // the running number keeps sort from comparing the arguments
    _icons pushBack [_distance, count _icons, [
        ICON_ZEUS_TAG,
        [_color, _textColor],
        _pos,
        _size * _scaleW,
        _size * _scaleH,
        0,
        [_languageId] call FUNC(getAbbreviation),
        0,
        GVAR(textSize) * _size,
        ICON_TEXT_FONT,
        "center",
        false,
        0,
        GVAR(textOffsetY) * _size * _scaleOffset
    ]];
} forEach _units;

// far to near, so the nearest tag is drawn on top
_icons sort false;

_icons
