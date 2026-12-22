// What Antistasi looks up, in this order: traderAddons (which addon must be loaded) -> traderWeapons (which store) ->
// stores (which categories) -> categories (the items, their price and how many the dealer has).
class A3U {
    class traderAddons {
        class addons_base;
        class ADDON: addons_base {
            addons[] = {"efak_kits"};
            weapons = QUOTE(DOUBLES(weapons,ADDON));
        };

        class traderWeapons {
            class weapons_base;
            class DOUBLES(weapons,ADDON): weapons_base {
                prefix = QUOTE(DOUBLES(ADDON,stock));
            };
        };
    };
};

class CfgHALsAddons {
    class CfgHALsStore {
        class categories {
            class DOUBLES(ADDON,kits) {
                displayName = CSTRING(Category);
                picture = QPATHTOEF(kits,ui\AFAK.paa);

                class efak_IFAK {
                    price = 200;
                    stock = 50;
                };
                class efak_AFAK {
                    price = 500;
                    stock = 25;
                };
                class efak_MFAK {
                    price = 1500;
                    stock = 10;
                };
                class efak_MFAKPlus {
                    price = 2500;
                    stock = 5;
                };
                class efak_NarcBox {
                    price = 500;
                    stock = 15;
                };
            };
        };

        class stores {
            class DOUBLES(ADDON,stock) {
                displayName = "$STR_ARMS_DEALER_STORE"; // Antistasi's own text
                categories[] = {QUOTE(DOUBLES(ADDON,kits))};
            };
        };
    };
};
