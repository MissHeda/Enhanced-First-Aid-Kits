#include "script_component.hpp"
#include "defines.hpp"

if !(hasInterface) exitWith {};

// Loadouts saved before a mod renamed its classes (EFAK_Renamed), before anyone opens the arsenal.
call FUNC(migrateSavedLoadouts);

// Kits in loadouts saved in the vanilla arsenal (and Antistasi's, which is built on it) go by their type.
[missionNamespace, "arsenalOpened", {
    params [["_display", displayNull]];
    [_display] call FUNC(watchVanillaArsenal);
}] call BIS_fnc_addScriptedEventHandler;

// After ACE's own postInit, so the medical button the kits would otherwise sit in already exists.
[{
    call FUNC(applyCategorySetting);
}] call CBA_fnc_execNextFrame;

// The mission may say otherwise, and its settings arrive later.
["ace_settingsInitialized", {call FUNC(applyCategorySetting)}] call CBA_fnc_addEventHandler;

// ---------------------------------------------------------------------------
// Kits changing underneath the tab
// ---------------------------------------------------------------------------

// Prototypes turn into real kits a moment after they are added, and a loaded loadout swaps kits.
["loadout", {
    if (GVAR(active)) then {
        call FUNC(refreshKits);
    };
}] call CBA_fnc_addPlayerEventHandler;

[QEGVAR(core,contentsChanged), {call FUNC(onContentsChanged)}] call CBA_fnc_addEventHandler;
