-- ZH Weapon Dealers: Server Logic
local ox_inventory = exports.ox_inventory

local Dealers = {
    {
        id = 'pro_dealer',
        name = 'The Professional',
        items = {
            { name = 'weapon_pistol', price = 2500 },
            { name = 'weapon_appistol', price = 5000 },
            { name = 'weapon_smg', price = 12000 },
            { name = 'ammo-9', price = 50 },
        }
    },
    {
        id = 'street_dealer',
        name = 'Street Dealer',
        items = {
            { name = 'weapon_snspistol', price = 1500 },
            { name = 'weapon_microsmg', price = 8000 },
            { name = 'weapon_switchblade', price = 500 },
            { name = 'ammo-9', price = 60 },
        }
    },
    {
        id = 'heavy_dealer',
        name = 'The Heavy',
        items = {
            { name = 'weapon_assaultrifle', price = 25000 },
            { name = 'weapon_compactrifle', price = 20000 },
            { name = 'weapon_pumpshotgun', price = 15000 },
            { name = 'ammo-rifle', price = 150 },
            { name = 'ammo-shotgun', price = 100 },
        }
    }
}

for _, dealer in ipairs(Dealers) do
    ox_inventory:RegisterShop(dealer.id, {
        name = dealer.name,
        inventory = dealer.items
    })
end
