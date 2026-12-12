#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * A list as JNA keeps its stock - one list of [class, amount] per arsenal tab - with every kit instance class
 * (efak_IFAK_7) counted as its kit's own class (efak_IFAK). Rows of the same class are added together, an
 * unlimited row (-1) stays unlimited. Anything else is passed on as it is.
 *
 * Arguments:
 * 0: Lists by tab <ARRAY>
 *
 * Return Value:
 * Lists by tab <ARRAY>
 *
 * Example:
 * [_lists] call efak_compat_antistasi_fnc_toPrototypes;
 *
 * Public: No
 */

params [["_lists", [], [[]]]];

if (isNil QGVAR(prototypes)) then {
    GVAR(prototypes) = createHashMap;
};

private _fnc_prototype = {
    private _key = toLowerANSI _this;
    private _base = GVAR(prototypes) get _key;

    if (isNil "_base") then {
        private _config = configFile >> "CfgWeapons" >> _this;

        _base = "";

        if (isClass _config && {getNumber (_config >> "EFAK_prototype") == 0} && {isNumber (_config >> "EFAK_instanceId")}) then {
            _base = getText (_config >> "ace_arsenal_uniqueBase");
        };

        GVAR(prototypes) set [_key, _base];
    };

    _base
};

_lists apply {
    private _list = _x;

    if !(_list isEqualType [] && {_list findIf {_x isEqualType [] && {(_x param [0, 0]) isEqualType ""} && {((_x select 0) call _fnc_prototype) isNotEqualTo ""}} >= 0}) then {
        _list
    } else {
        private _merged = [];

        {
            if (_x isEqualType [] && {(_x param [0, 0]) isEqualType ""}) then {
                _x params ["_class", ["_amount", 1]];

                private _base = _class call _fnc_prototype;

                if (_base isNotEqualTo "") then {
                    _class = _base;
                };

                private _at = _merged findIf {(_x select 0) isEqualTo _class};

                if (_at < 0) then {
                    _merged pushBack [_class, _amount];
                } else {
                    private _had = (_merged select _at) select 1;

                    (_merged select _at) set [1, [_had + _amount, -1] select (_had == -1 || {_amount == -1})];
                };
            } else {
                _merged pushBack _x;
            };
        } forEach _list;

        _merged
    };
}
