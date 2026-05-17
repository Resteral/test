local componentMap = {
    ['clothing_mask'] = 1,
    ['clothing_top'] = 11,
    ['clothing_pants'] = 4,
    ['clothing_shoes'] = 6,
    ['clothing_hat'] = 'prop_0', -- Props are handled differently
    ['clothing_glasses'] = 'prop_1'
}

RegisterNetEvent('zh-clothing:client:useBackpack', function(isEquipped)
    if isEquipped then
        -- Expand to Backpack capacity
        lib.notify({ title = 'Backpack Equipped', description = 'Capacity expanded: 40 Slots | 30kg', type = 'success' })
    else
        -- Shrink to Pocket capacity
        lib.notify({ title = 'Backpack Removed', description = 'Capacity reset: 15 Slots | 10kg', type = 'inform' })
    end
end)

RegisterNetEvent('zh-clothing:client:useClothing', function(metadata, itemName)
    local playerPed = PlayerPedId()
    local componentId = componentMap[itemName]
    
    if not componentId then return end

    if type(componentId) == 'number' then
        -- Handle Components
        SetPedComponentVariation(playerPed, componentId, metadata.drawable, metadata.texture, 0)
        lib.notify({ title = 'Clothing Applied', description = 'You put on the ' .. metadata.label, type = 'success' })
    else
        -- Handle Props
        local propId = tonumber(componentId:gsub('prop_', ''))
        SetPedPropIndex(playerPed, propId, metadata.drawable, metadata.texture, true)
        lib.notify({ title = 'Accessory Applied', description = 'You put on the ' .. metadata.label, type = 'success' })
    end
end)

-- Command to turn current clothes into items (Admin/Testing)
RegisterCommand('packageclothes', function()
    local playerPed = PlayerPedId()
    local clothes = {
        { item = 'clothing_top', id = 11, label = 'Designer Jacket' },
        { item = 'clothing_pants', id = 4, label = 'Slim Fit Jeans' },
        { item = 'clothing_shoes', id = 6, label = 'Luxury Sneakers' }
    }

    for _, c in ipairs(clothes) do
        local drawable = GetPedDrawableVariation(playerPed, c.id)
        local texture = GetPedTextureVariation(playerPed, c.id)
        
        TriggerServerEvent('zh-clothing:server:createItem', c.item, drawable, texture, c.label)
    end
    
    lib.notify({ title = 'Clothes Packaged', description = 'Your outfit has been converted to items.', type = 'inform' })
end)

-- ── Survival Naked Mechanic (Requires physical items to stay dressed) ──
CreateThread(function()
    while true do
        Wait(2500)
        local ped = PlayerPedId()
        if DoesEntityExist(ped) and not IsEntityDead(ped) then
            local model = GetEntityModel(ped)
            if model == `mp_m_freemode_01` or model == `mp_f_freemode_01` then
                -- Check if player possesses clothing items in inventory
                local hasTop = exports.ox_inventory:GetItemCount('clothing_top') > 0
                if not hasTop then
                    SetPedComponentVariation(ped, 11, 15, 0, 0) -- Bare torso jacket
                    SetPedComponentVariation(ped, 3, 15, 0, 0)  -- Bare arms skin
                    SetPedComponentVariation(ped, 8, 15, 0, 0)  -- Bare undershirt
                end
                
                local hasPants = exports.ox_inventory:GetItemCount('clothing_pants') > 0
                if not hasPants then
                    local pantId = model == `mp_m_freemode_01` and 21 or 15
                    SetPedComponentVariation(ped, 4, pantId, 0, 0) -- Underwear bottoms
                end
                
                local hasShoes = exports.ox_inventory:GetItemCount('clothing_shoes') > 0
                if not hasShoes then
                    local shoeId = model == `mp_m_freemode_01` and 34 or 35
                    SetPedComponentVariation(ped, 6, shoeId, 0, 0) -- Bare feet
                end
                
                local hasMask = exports.ox_inventory:GetItemCount('clothing_mask') > 0
                if not hasMask then
                    SetPedComponentVariation(ped, 1, 0, 0, 0) -- Clear mask
                end
                
                local hasHat = exports.ox_inventory:GetItemCount('clothing_hat') > 0
                if not hasHat then
                    ClearPedProp(ped, 0) -- Clear hat prop
                end
                
                local hasGlasses = exports.ox_inventory:GetItemCount('clothing_glasses') > 0
                if not hasGlasses then
                    ClearPedProp(ped, 1) -- Clear glasses prop
                end
            end
        end
    end
end)

-- ── Dumpster / Trash Barrel Clothes Sifting System ──────────────────
local searchedProps = {}

local trashModels = {
    `prop_dumpster_01a`, `prop_dumpster_02a`, `prop_dumpster_02b`, `prop_dumpster_30a`, `prop_dumpster_4b`,
    `prop_bin_01a`, `prop_bin_02a`, `prop_bin_03a`, `prop_bin_04a`, `prop_bin_05a`, `prop_bin_06a`, `prop_bin_07a`, `prop_bin_07b`, `prop_bin_08a`, `prop_bin_08open`, `prop_bin_09a`, `prop_bin_10a`, `prop_bin_10b`, `prop_bin_11a`, `prop_bin_12a`, `prop_bin_13a`, `prop_bin_14a`, `prop_bin_14b`, `prop_bin_beach_01d`, `prop_bin_deluxe`, `prop_bin_deluxe_open`,
    `prop_barrel_01a`, `prop_barrel_02a`, `prop_barrel_03a`
}

CreateThread(function()
    exports.ox_target:addModel(trashModels, {
        {
            name = 'search_trash_clothes',
            icon = 'fas fa-shirt',
            label = 'Search Discarded Clothes',
            distance = 1.8,
            onSelect = function(data)
                local entity = data.entity
                if not entity or searchedProps[entity] then
                    lib.notify({ title = 'TRASH EMPTY', description = 'This barrel has already been thoroughly picked clean.', type = 'error' })
                    return
                end
                
                -- Bended search animation
                local searchSuccess = lib.progressBar({
                    duration = 6000,
                    label = 'Sifting Through Discarded Garbage...',
                    useWhileDead = false,
                    canCancel = true,
                    disable = {
                        carMovement = true,
                        movement = true,
                        combat = true
                    },
                    anim = {
                        dict = 'amb@prop_human_bum_shopping_cart@male@base',
                        clip = 'base'
                    }
                })
                
                if searchSuccess then
                    searchedProps[entity] = true
                    TriggerServerEvent('zh-clothing:server:searchTrashClothes')
                end
            end
        }
    })
end)
