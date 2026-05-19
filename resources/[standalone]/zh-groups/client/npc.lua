-- Spawn NPCs and setup ox_target
local spawnedNPCs = {}

Citizen.CreateThread(function()
    for id, data in pairs(Config.NPCs) do
        lib.requestModel(data.model)
        
        local ped = CreatePed(0, GetHashKey(data.model), data.coords.x, data.coords.y, data.coords.z - 1.0, data.coords.w, false, false)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        FreezeEntityPosition(ped, true)
        
        spawnedNPCs[id] = ped
        
        -- Add ox_target to interact with NPC
        exports.ox_target:addLocalEntity(ped, {
            {
                name = 'interact_npc_' .. id,
                icon = 'fas fa-handshake',
                label = 'Talk to ' .. data.name,
                onSelect = function()
                    OpenNPCMenu(id, data)
                end
            }
        })
    end
end)

function OpenNPCMenu(npcId, npcData)
    -- Ask server for player's current rep with this NPC/Faction
    lib.callback('zh-groups:server:getPlayerRep', false, function(repData)
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openGroupMenu',
            npcId = npcId,
            npcName = npcData.name,
            faction = npcData.faction,
            description = npcData.description,
            favoriteDrug = npcData.favoriteDrugLabel,
            greeting = npcData.dialogue.greeting,
            rep = repData.rep,
            points = repData.points,
            drugsSold = repData.drugsSold,
            tasks = Config.Tasks
        })
    end, npcData.faction)
end

-- ============================================================
-- FLOATING UI 3D TEXT FOR NPCS
-- ============================================================
local function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 150)
end

Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)

        for id, entity in pairs(spawnedNPCs) do
            if DoesEntityExist(entity) then
                local npcPos = GetEntityCoords(entity)
                local dist = #(pos - npcPos)

                -- Only draw if within 10 meters
                if dist < 10.0 then
                    wait = 0
                    local data = Config.NPCs[id]
                    if data then
                        -- Name in Green, Faction/Drug below
                        local text = "~g~" .. data.name .. "\\n~w~" .. data.faction .. " Contact\\n~p~Buys: " .. data.favoriteDrugLabel .. " (" .. data.favoriteDrug .. ")"
                        DrawText3D(npcPos.x, npcPos.y, npcPos.z + 1.0, text)
                    end
                end
            end
        end
        Wait(wait)
    end
end)

    -- Ask server for player's current rep with this NPC/Faction
    lib.callback('zh-groups:server:getPlayerRep', false, function(repData)
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openGroupMenu',
            npcId = npcId,
            npcName = npcData.name,
            faction = npcData.faction,
            description = npcData.description,
            favoriteDrug = npcData.favoriteDrugLabel,
            greeting = npcData.dialogue.greeting,
            rep = repData.rep,
            points = repData.points,
            tasks = Config.Tasks
        })
    end, npcData.faction)
end

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for _, ped in pairs(spawnedNPCs) do
            DeleteEntity(ped)
        end
    end
end)