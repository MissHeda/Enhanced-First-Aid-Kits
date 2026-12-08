#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * What a sealed pack holds, when the class is one: a single item that another mod opens into several
 * (ACM Extended's IV start kits hold a catheter, alcohol pad, saline lock and so on). A compat addon
 * registers such packs in EFAK_Packs:
 *
 *     class EFAK_Packs {
 *         class ACME {
 *             prefixes[] = {"ACME_IVStartKit_"};      // classes starting like this are packs
 *             contents = "ACME_ivStartKitContents";   // their config array of item classes, one entry each
 *         };
 *     };
 *
 * A pack packed in a kit counts as what it holds (fnc_kitCounts), and taking one of those items opens
 * the pack inside the kit (fnc_takeFromKit): the rest of it stays in the kit.
 *
 * Arguments:
 * 0: Item class <STRING>
 *
 * Return Value:
 * Item classes the pack holds, one entry each; [] when it is no pack <ARRAY>
 *
 * Example:
 * ["ACME_IVStartKit_16g"] call efak_medical_fnc_packContents;
 *
 * Public: No
 */

params [["_class", "", [""]]];

private _key = toLowerANSI _class;

if (GVAR(packPrefixes) isEqualTo []) exitWith {[]};

GVAR(packCache) getOrDefaultCall [_key, {
    private _entry = "";

    {
        _x params ["_prefix", "_name"];

        if ((_key find _prefix) == 0) exitWith {_entry = _name};
    } forEach GVAR(packPrefixes);

    if (_entry isEqualTo "") then {
        []
    } else {
        private _config = configFile >> "CfgWeapons" >> _class;

        if (!isClass _config) then {_config = configFile >> "CfgMagazines" >> _class};

        (getArray (_config >> _entry)) select {_x isEqualType "" && {_x isNotEqualTo ""}}
    }
}, true]
