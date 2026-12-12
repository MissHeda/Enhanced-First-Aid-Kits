#include "script_component.hpp"

// Loads only with Antistasi Ultimate's arsenal (JNA, A3A_jeroen_arsenal): an addon whose required addons are
// missing is skipped, quietly.
//
// JNA keeps the rebels' stock as rows of class names. A carried kit is one of a kit's 500 instance classes
// (efak_IFAK_7), so its rows never met the kit's own class: a loadout saved with a kit asked for an instance the
// stock did not have, and loading it said "These items were not in the Arsenal" (ItsNotHardItsEZ, Discord
// 2026-12-12). Two of JNA's functions are wrapped so the stock only ever sees the kit's own class:
//   jn_fnc_arsenal_cargoToArray    what a soldier or a box holds, as JNA counts it for loading and storing
//   jn_fnc_arsenal_addItem         what goes into the stock
// A kit stored in the stock becomes a plain kit of its type; taken out again, it is filled like any new one. The
// loadouts saved in the vanilla arsenal are carried over by efak_arsenal_fnc_migrateVanillaLoadouts.
//
// A class of a function that only names its file merges with JNA's empty one, whichever addon loads first.

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "efak_core",
            "A3A_jeroen_arsenal"
        };
        skipWhenMissingDependencies = 1;
        author = "Miss Heda";
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"

class CfgFunctions {
    class JN {
        class JNA {
            class arsenal_cargoToArray {
                file = QPATHTOF(functions\fnc_cargoToArray.sqf);
            };
            class arsenal_addItem {
                file = QPATHTOF(functions\fnc_addItem.sqf);
            };
        };
    };
};
