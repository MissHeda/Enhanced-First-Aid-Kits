#include "script_component.hpp"

// Loads only with Antistasi Ultimate's shop (A3A_hals, A3A_ultimate): an addon whose required addons are missing is
// skipped, quietly. Puts EFAK's kits on sale at the arms dealer (TheHatMan1965, Steam 2026-12-22), the way Antistasi
// Ultimate's extender template does it - config only. A bought kit is the kit's own class, so it is filled like any
// new one.
class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "efak_kits",
            "A3A_hals",
            "A3A_ultimate"
        };
        skipWhenMissingDependencies = 1;
        author = "Miss Heda";
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgHALsStore.hpp"
