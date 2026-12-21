#include "script_component.hpp"
/*
 * Author: Zorn
 * Works out the language tags of the Zeus view, beside each given unit (published by every client with
 * FUNC(publishLanguage)), by the Zeus tags setting:
 * - all languages: a row of tags, the current language first and highlighted, then the others the unit knows;
 *   beyond ZEUS_ALL_RANGE from the camera only the current language,
 * - current language: only the highlighted tag of the current language.
 * - A plate beside the head, without a tail - the speech bubble above the head means the unit is talking.
 * - Crew of one vehicle: one row per set of languages, stacked, as the seats are too close together for one each.
 * - Left out: units without a published language, dead or hidden ones, virtual ones (Zeus and headless client slots)
 *   and units off screen or beyond ZEUS_RANGE.
 *
 * Arguments:
 * 0: Units <ARRAY>
 * 1: Mode, ZEUS_TAGS_* <NUMBER> (default: Zeus tags setting)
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

params [["_units", [], [[]]], ["_mode", GVAR(zeusTags), [0]]];

// babel not in use, or tags off
if (EGVAR(sys_core,languages) isEqualTo [] || {_mode == ZEUS_TAGS_OFF}) exitWith {[]};

private _cameraPos = AGLToASL (positionCameraToWorld [0, 0, 0]);
([] call FUNC(getIconScale)) params ["_scaleW", "_scaleH", "_scaleOffset"];

// vehicle -> [position of the first row, rows shown so far]
private _vehicles = createHashMap;
private _icons = [];

{
    private _unit = _x;
    if (!alive _unit || {isObjectHidden _unit} || {_unit isKindOf "VirtualMan_F"}) then {continue};
    private _languageId = _unit getVariable [QGVAR(languageId), LANGUAGE_NONE];
    if (_languageId == LANGUAGE_NONE) then {continue};

    private _pos = _unit modelToWorldVisualWorld (_unit selectionPosition ["pilot", "Memory"]);

    // current language first; zoomed out only that one, the rows of players close together would run into each other
    private _row = [_languageId];
    if (_mode == ZEUS_TAGS_ALL && {_pos vectorDistance _cameraPos <= ZEUS_ALL_RANGE}) then {
        _row append ((_unit getVariable [QGVAR(knownLanguages), []]) - [_languageId]);
    };
    private _stack = 0;

    private _vehicle = objectParent _unit;
    if (!isNull _vehicle) then {
        (_vehicles getOrDefault [hashValue _vehicle, [_pos, []], true]) params ["_firstPos", "_shown"];
        _pos = _firstPos;
        _stack = [count _shown, -1] select (_row in _shown);
        _shown pushBackUnique _row;
    };
    if (_stack < 0) then {continue};

    private _distance = _pos vectorDistance _cameraPos;
    if (_distance > ZEUS_RANGE) then {continue};
    private _screenPos = worldToScreen ASLToAGL _pos;
    if (_screenPos isEqualTo []) then {continue};

    private _size = ZEUS_SIZE * (sqrt (ZEUS_SIZE_DISTANCE / (_distance max ZEUS_SIZE_DISTANCE)) max ZEUS_SIZE_MIN);
    private _alpha = ZEUS_OPACITY * linearConversion [ZEUS_RANGE / 2, ZEUS_RANGE, _distance, 1, 0, true];
    _screenPos params ["_screenX", "_screenY"];

    {
        // current language highlighted: light plate, dark text - the others the other way round
        private _isCurrent = _forEachIndex == 0;
        private _color = +([GVAR(colorContrast), GVAR(colorBase)] select _isCurrent);
        _color set [3, (_color param [3, 1]) * _alpha];
        private _textColor = +([GVAR(colorBase), GVAR(colorContrast)] select _isCurrent);
        _textColor set [3, (_textColor param [3, 1]) * _alpha];

        // beside the head: the position is shifted on the screen, so plate and text move together
        private _direction = screenToWorldDirection [
            _screenX + (ZEUS_OFFSET_X + _forEachIndex * ZEUS_ROW_OFFSET) * _size,
            _screenY + _stack * ZEUS_STACK_OFFSET * _size
        ];
        private _tagPos = ASLToAGL (_cameraPos vectorAdd (vectorNormalized _direction vectorMultiply _distance));

        // the running number keeps sort from comparing the arguments
        _icons pushBack [_distance, count _icons, [
            ICON_ZEUS_TAG,
            [_color, _textColor],
            _tagPos,
            _size * _scaleW,
            _size * _scaleH,
            0,
            [_x] call FUNC(getAbbreviation),
            0,
            GVAR(textSize) * _size,
            ICON_TEXT_FONT,
            "center",
            false,
            0,
            GVAR(textOffsetY) * _size * _scaleOffset
        ]];
    } forEach _row;
} forEach _units;

// far to near, so the nearest tag is drawn on top
_icons sort false;

_icons
