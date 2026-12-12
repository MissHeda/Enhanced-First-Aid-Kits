#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * jn_fnc_arsenal_addItem (config.cpp): JNA's own, with the kits stored as their kit's class (fnc_toPrototypes),
 * whichever way it is called - [tab, class, amount] or lists by tab. A box unloaded into the arsenal, a body
 * looted into it: the stock gets one row per kit type, not one per kit.
 *
 * Arguments:
 * As jn_fnc_arsenal_addItem
 *
 * Return Value:
 * As jn_fnc_arsenal_addItem
 *
 * Public: No
 */

private _fnc_scriptName = "jn_fnc_arsenal_addItem";
private _args = _this;

if (_args isEqualType [] && {(_args param [0, []]) isEqualType 0}) then {
    _args params ["_tab", ["_class", ""], ["_amount", 1]];

    if (_class isEqualType "") then {
        private _lists = [];

        _lists resize 27;
        _lists = _lists apply {[]};
        _lists set [_tab max 0, [[_class, _amount]]];

        private _base = (([_lists] call FUNC(toPrototypes)) select (_tab max 0)) param [0, [_class]];

        _args = +_args;
        _args set [1, _base select 0];
    };
} else {
    if (_args isEqualType []) then {
        _args = [_args] call FUNC(toPrototypes);
    };
};

_args call (["addItem", JNA_FILE_ADDITEM] call FUNC(original))
