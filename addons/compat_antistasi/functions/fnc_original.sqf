#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * One of JNA's own functions, compiled from Antistasi's file once and kept (the function's name now points at
 * this addon's wrapper, config.cpp).
 *
 * Arguments:
 * 0: Key <STRING>
 * 1: Antistasi's file <STRING>
 *
 * Return Value:
 * The code <CODE>
 *
 * Example:
 * ["addItem", "\x\A3A\addons\jeroen_arsenal\JNA\fn_arsenal_addItem.sqf"] call efak_compat_antistasi_fnc_original;
 *
 * Public: No
 */

params ["_key", "_file"];

if (isNil QGVAR(originals)) then {
    GVAR(originals) = createHashMap;
};

private _code = GVAR(originals) get _key;

if (isNil "_code") then {
    _code = compileFinal preprocessFileLineNumbers _file;
    GVAR(originals) set [_key, _code];
};

_code
