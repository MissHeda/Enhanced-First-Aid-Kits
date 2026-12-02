#include "..\script_component.hpp"
/*
 * Author: Miss Heda
 * The class an item has today, when the mod it comes from renamed it: a kit or a loadout saved
 * before the rename still names the old class. A compat addon lists the renames in EFAK_Renamed,
 * e.g. ACM Extended 1.3, which renamed every ACM_ class to ACME_ and a few to another name:
 *
 *     class EFAK_Renamed {
 *         class ACME {
 *             classes[] = {{"ACM_Mannitol_100", "ACME_MannitolVial"}};   // first, one class each
 *             prefixes[] = {{"ACM_", "ACME_"}};                          // then by the start of the name
 *         };
 *     };
 *
 * A class is only renamed when it no longer exists and the new one does, so a class the old name
 * still stands for (plain ACM, or ACM's own ACM_ classes ACM Extended kept) stays as it is.
 *
 * Arguments:
 * 0: Class <STRING>
 *
 * Return Value:
 * The class it is now, or the class as given <STRING>
 *
 * Example:
 * ["ACM_PressureBandage"] call efak_core_fnc_migrateClass; // "ACME_PressureBandage" with ACM Extended 1.3
 *
 * Public: Yes
 */

params [["_class", "", [""]]];

if (isNil QGVAR(renamedPrefixes)) then {
    GVAR(renamedPrefixes) = [];
    GVAR(renamedClasses) = createHashMap;
    {
        private _entry = _x;
        {
            if (_x isEqualTypeArray ["", ""] && {(_x select 0) isNotEqualTo ""}) then {
                GVAR(renamedClasses) set [toLowerANSI (_x select 0), _x select 1];
            };
        } forEach (getArray (_entry >> "classes"));
        {
            if (_x isEqualTypeArray ["", ""] && {(_x select 0) isNotEqualTo ""}) then {
                GVAR(renamedPrefixes) pushBack [toLowerANSI (_x select 0), _x select 1];
            };
        } forEach (getArray (_entry >> "prefixes"));
    } forEach ("true" configClasses (configFile >> "EFAK_Renamed"));
    GVAR(renamedCache) = createHashMap;
};

if ((GVAR(renamedPrefixes) isEqualTo [] && {count GVAR(renamedClasses) == 0}) || {_class isEqualTo ""}) exitWith {_class};

private _key = toLowerANSI _class;
private _cached = GVAR(renamedCache) get _key;
if (!isNil "_cached") exitWith {[_class, _cached] select (_cached isNotEqualTo "")};

// The class's config, configNull when there is none: its name is the class in config spelling.
private _config = {
    params ["_name"];
    private _found = configNull;
    {
        private _cfg = configFile >> _x >> _name;
        if (isClass _cfg) exitWith {_found = _cfg};
    } forEach ["CfgWeapons", "CfgMagazines", "CfgGlasses", "CfgVehicles"];
    _found
};

// "" in the cache: nothing to rename.
private _result = "";

if (isNull ([_class] call _config)) then {
    private _renamed = GVAR(renamedClasses) getOrDefault [_key, ""];

    if (_renamed isEqualTo "") then {
        {
            _x params ["_from", "_to"];
            if (_key find _from == 0) exitWith {
                _renamed = _to + (_class select [count _from]);
            };
        } forEach GVAR(renamedPrefixes);
    };

    if (_renamed isNotEqualTo "") then {
        private _cfg = [_renamed] call _config;
        if (!isNull _cfg) then {_result = configName _cfg};
    };
};

GVAR(renamedCache) set [_key, _result];

[_class, _result] select (_result isNotEqualTo "")
