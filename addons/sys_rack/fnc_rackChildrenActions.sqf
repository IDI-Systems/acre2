#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Generates a list of actions for using a vehicle rack radio
 *
 * Arguments:
 * 0: Vehicle with racks <OBJECT>
 * 1: None <TYPE>
 * 2: Array with additional parameters: unique rack ID <ARRAY>
 *
 * Return Value:
 * Array of actions <ARRAY>
 *
 * Example:
 * [vehicle acre_player, "", ["acre_vrc103_id_1"]] call acre_sys_rack_fnc_rackChildrenActions
 *
 * Public: No
 */

params ["_target", "_unit", "_params"];
_params params ["_rackClassName"];

private _actions = [];

/* Stashed Radio */
private _mountedRadio = [_rackClassName] call FUNC(getMountedRadio);

if (_mountedRadio == "") then { // Empty
    if ([_rackClassName] call FUNC(isRadioRemovable)) then {
        private _action = [
            QGVAR(mountRadio),
            LLSTRING(mountRadio),
            QPATHTOEF(ace_interact,data\icons\connector4.paa),
            {true},
            {true},
            {_this call FUNC(generateMountableRadioActions)},
            _params
        ] call ace_interact_menu_fnc_createAction;
        _actions pushBack [_action, [], _target];
    };
} else {
    private _class = configFile >> "CfgWeapons" >> _mountedRadio;
    private _currentChannel = [_mountedRadio] call EFUNC(api,getRadioChannel);
    private _displayName = [_mountedRadio] call EFUNC(sys_core,getDescriptiveName);
    private _icon = getText (_class >> "picture");

    // General radio
    private _action = [
        QGVAR(mountedRadio),
        _displayName,
        _icon,
        {[(_this select 2) select 1] call EFUNC(sys_radio,openRadio)},
        {true},
        {
            (_this select 2) params ["_rackClassName", "_mountedRadio"];

            // Mounting options
            if ([_rackClassName] call FUNC(isRadioRemovable)) then {
                // Unmount
                private _action = [
                    QGVAR(unmount),
                    LLSTRING(unmountRadio),
                    QPATHTOEF(ace_interact,data\icons\connector4_slash.paa),
                    {[_this select 2, _this select 1] call FUNC(unmountRadio)},
                    {true},
                    {},
                    _rackClassName
                ] call ace_interact_menu_fnc_createAction;
                [[_action, [], _target]]
            } else {
                // Unmountable
                private _action = [
                    QGVAR(unmountable),
                    LLSTRING(unmountable),
                    QPATHTOEF(ace_interact,data\icons\connector4_slash.paa),
                    {true},
                    {true}
                ] call ace_interact_menu_fnc_createAction;
                [[_action, [], _target]]
            };
        },
        [_rackClassName, _mountedRadio]
    ] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], _target];

    // The radios of a relay station can be set, but nobody talks over them
    if (getNumber (configOf _target >> QGVAR(relayOnly)) == 1) exitWith {};

    if (_mountedRadio in ACRE_ACCESSIBLE_RACK_RADIOS) then {
        // User radio configuration (only if currently accessible)
        private _pttAssign = [] call EFUNC(api,getMultiPushToTalkAssignment);
        private _radioActions = [
            _target,
            _unit,
            [_mountedRadio, _mountedRadio isEqualTo ACRE_ACTIVE_RADIO, _pttAssign]
        ] call EFUNC(ace_interact,radioChildrenActions);
        _actions append _radioActions;

        // Stop using (only if not connected to intercom)
        if !([_mountedRadio, acre_player] call FUNC(isRadioHearable)) then {
            private _action = [
                QGVAR(stopUsingMountedRadio),
                LLSTRING(stopUsingRadio),
                "",
                {_this call FUNC(stopUsingMountedRadio)},
                {true},
                {},
                _mountedRadio
            ] call ace_interact_menu_fnc_createAction;
            _actions pushBack [_action, [], _target];
        };
    } else {
        // Start using (only if not yet accessible and not connected to intercom)
        if (!([_mountedRadio, acre_player] call FUNC(isRadioHearable))) then {
            private _action = [
                QGVAR(useMountedRadio),
                LLSTRING(useRadio),
                "",
                {_this call FUNC(startUsingMountedRadio)},
                {true},
                {},
                _mountedRadio
            ] call ace_interact_menu_fnc_createAction;
            _actions pushBack [_action, [], _target];
        } else {
            // Open FFCS (only if not accessible but wired to intercom)
            // mimics standalone radio interaction to radios wired to intercom for easier UX
            private _action = [
                QGVAR(useMountedRadio),
                format [LLSTRING(useIntercomRadio), ([_mountedRadio] call FUNC(getRackLetterFromRadio))],
                "",
                {[] call EFUNC(sys_intercom,openGui)},
                {true}
            ] call ace_interact_menu_fnc_createAction;
            _actions pushBack [_action, [], _target];
        };
    };
};

/* Connectors */
if (EGVAR(ace_interact,connectorsEnabled)) then {
    private _action = [
        "acre_connectors",
        "Connectors",
        QPATHTOEF(ace_interact,data\icons\connector4.paa),
        {true},
        {true},
        {_this call EFUNC(ace_interact,generateConnectors)}
    ] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], _target];
};

_actions
