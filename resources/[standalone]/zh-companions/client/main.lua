-- ZH Companions: Tactical Pets & Shoulder Allies
local activePet = nil
local attachedPet = nil

-- Pet Configurations
local petModels = {
    ["shepherd"] = { model = "a_c_shepherd", type = "follower", label = "Tactical Shepherd" },
    ["husky"] = { model = "a_c_husky", type = "follower", label = "Arctic Husky" },
    ["cat"] = { model = "a_c_cat_01", type = "follower", label = "Nexus Cat" },
    ["pug"] = { model = "a_c_pug", type = "follower", label = "Elite Pug" },
    ["parrot"] = { model = "a_c_crow", type = "shoulder", label = "Scout Crow", bone = 24818, pos = vec3(0.1, -0.2, 0.4), rot = vec3(0.0, 0.0, 90.0) },
}

-- Command to open Pet Menu
RegisterCommand('pet', function()
    local options = {}
    
    for id, data in pairs(petModels) do
        table.insert(options, {
            title = data.label,
            description = 'Summon your ' .. data.label,
            onSelect = function()
                SummonPet(id)
            end
        })
    end

    table.insert(options, {
        title = "Dismiss Companion",
        description = "Send your ally back to the base",
        onSelect = function()
            DismissPet()
        end
    })

    lib.registerContext({
        id = 'pet_menu',
        title = 'NEXUS // COMPANIONS',
        options = options
    })

    lib.showContext('pet_menu')
end)

function SummonPet(petId)
    local data = petModels[petId]
    if not data then return end
    
    DismissPet() -- Clear existing
    
    local modelHash = GetHashKey(data.model)
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Wait(1) end
    
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    
    if data.type == "follower" then
        activePet = CreatePed(28, modelHash, coords.x + 1.0, coords.y + 1.0, coords.z, 0.0, true, true)
        SetEntityAsMissionEntity(activePet, true, true)
        SetBlockingOfNonTemporaryEvents(activePet, true)
        SetPedRelationshipGroupHash(activePet, GetHashKey("PLAYER"))
        
        -- Follow Logic
        TaskFollowToOffsetOfEntity(activePet, playerPed, 0.5, 0.0, 0.0, 1.0, -1, 2.0, true)
        exports.qbx_core:Notify(data.label .. " is now following you.", "success")
        
    elseif data.type == "shoulder" then
        attachedPet = CreatePed(28, modelHash, coords.x, coords.y, coords.z, 0.0, true, true)
        SetEntityAsMissionEntity(attachedPet, true, true)
        
        -- Attach to shoulder bone
        AttachEntityToEntity(attachedPet, playerPed, GetPedBoneIndex(playerPed, data.bone), data.pos.x, data.pos.y, data.pos.z, data.rot.x, data.rot.y, data.rot.z, false, false, false, true, 2, true)
        
        -- Disable AI for shoulder pets
        SetBlockingOfNonTemporaryEvents(attachedPet, true)
        FreezeEntityPosition(attachedPet, true)
        
        exports.qbx_core:Notify(data.label .. " is now on your shoulder.", "success")
    end
end

function DismissPet()
    if activePet and DoesEntityExist(activePet) then
        DeleteEntity(activePet)
        activePet = nil
    end
    if attachedPet and DoesEntityExist(attachedPet) then
        DeleteEntity(attachedPet)
        attachedPet = nil
    end
end

-- Cleanup on Resource Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    DismissPet()
end)
