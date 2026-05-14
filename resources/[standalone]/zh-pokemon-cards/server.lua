-- ZH Pokemon TCG: Server Logic
local cardPool = {
    { name = 'Charizard', rarity = 'Ultra Rare', image = 'charizard.png', chance = 1 },
    { name = 'Blastoise', rarity = 'Rare', image = 'blastoise.png', chance = 5 },
    { name = 'Venusaur', rarity = 'Rare', image = 'venusaur.png', chance = 5 },
    { name = 'Pikachu', rarity = 'Common', image = 'pikachu.png', chance = 40 },
    { name = 'Mewtwo', rarity = 'Ultra Rare', image = 'mewtwo.png', chance = 2 },
    { name = 'Gengar', rarity = 'Rare', image = 'gengar.png', chance = 10 },
    { name = 'Eevee', rarity = 'Common', image = 'eevee.png', chance = 37 }
}

local function getRandomCard()
    local roll = math.random(100)
    local cumulative = 0
    for _, card in ipairs(cardPool) do
        cumulative = cumulative + card.chance
        if roll <= cumulative then
            return card
        end
    end
    return cardPool[#cardPool]
end

exports.ox_inventory:registerHook('createItem', function(payload)
    if payload.item.name == 'pokemon_pack' then
        -- This hook could be used to initialize pack metadata if needed
    end
end)

-- Using a booster pack
exports.ox_inventory:displayMetadata({
    pokemon_card = {
        name = "Pokemon",
        rarity = "Rarity"
    }
})

RegisterNetEvent('zh-pokemon-cards:server:openPack', function(slot)
    local src = source
    if exports.ox_inventory:RemoveItem(src, 'pokemon_pack', 1, nil, slot) then
        local cardsWon = {}
        for i = 1, 5 do
            local card = getRandomCard()
            local info = {
                name = card.name,
                rarity = card.rarity,
                image = card.image,
                description = "A " .. card.rarity .. " card of " .. card.name
            }
            exports.ox_inventory:AddItem(src, 'pokemon_card', 1, info)
            table.insert(cardsWon, card.name)
        end
        exports.qbx_core:Notify(src, "Booster Pack opened! You found: " .. table.concat(cardsWon, ", "), "success")
    end
end)
