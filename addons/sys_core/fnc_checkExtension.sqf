#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Checks the signature of an ACRE2 extension before it is loaded and logs a warning if it is not valid.
 * Never blocks loading, as self-built extensions are not signed.
 * Called from CfgExtensions, other functions might not be compiled yet.
 *
 * Arguments:
 * Extension information <HASHMAP>
 *
 * Return Value:
 * Load extension <BOOL>
 *
 * Example:
 * Used by "onCheckLoad" in CfgExtensions
 *
 * Public: No
 */

// Signatures are not available on Linux
if !("signatures" in _this) exitWith {true};

private _publicKey = getText ((_this get "config") >> "publicKey");

private _index = (_this get "signatures") findIf {
    private _status = _x get "status";

    (_x get "publicKey") == _publicKey
    && {!("expired" in _status)}
    && {!("badDigest" in _status)} // Extension was changed after signing
};

if (_index == -1) then {
    WARNING_2("Extension '%1' does not have a valid ACRE2 signature (signatures: %2)",_this get "name",_this get "signatures");
};

true
