local activePet = nil
local activeShoulderPet = nil

local petConfig = {
    ['cat'] = { model = `a_c_cat_01`, type = 'follower' },
    ['dog'] = { model = `a_c_shepherd`, type = 'follower' },
    ['rabbit'] = { model = `a_c_rabbit_01`, type = 'follower' },
    ['parrot'] = { model = `prop_parrot_01`, type = 'shoulder', bone = 10706, offset = vec3(0.0, 0.0, 0.0), rot = vec3(0, 0, 0) },
    ['monkey'] = { model = `a_c_monkey_01`, type = 'shoulder', bone = 10706, offset = vec3(0.0, 0.0, 0.0), rot = vec3(0, 0, 0) }
}

RegisterNetEvent('zh-pets:client:spawnPet', function(petId)
    local cfg = petConfig[petId]
    if not cfg then return end

    if cfg.type == 'follower' then
        SpawnFollower(cfg.model)
    else
        SpawnShoulder(cfg.model, cfg.bone, cfg.offset, cfg.rot)
    end
end)

function SpawnFollower(model)
    if activePet then DeleteEntity(activePet) end
    
    lib.requestModel(model)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    
    activePet = CreatePed(28, model, coords.x + 1.0, coords.y, coords.z, 0.0, true, true)
    SetBlockingOfNonTemporaryEvents(activePet, true)
    SetPedRelationshipGroupHash(activePet, `PLAYER`)
    
    CreateThread(function()
        while DoesEntityExist(activePet) do
            local pCoords = GetEntityCoords(playerPed)
            local petCoords = GetEntityCoords(activePet)
            local dist = #(pCoords - petCoords)
            
            if dist > 10.0 then
                SetEntityCoords(activePet, pCoords.x + 1.0, pCoords.y, pCoords.z)
            elseif dist > 2.0 then
                TaskFollowToOffsetOfEntity(activePet, playerPed, 0.5, 0.0, 0.0, 1.0, -1, 1.0, true)
            end
            Wait(1000)
        end
    end)
    
    lib.notify({ title = 'Pet Spawned', description = 'Your companion is following you.', type = 'success' })
end

function SpawnShoulder(model, bone, offset, rot)
    if activeShoulderPet then DeleteEntity(activeShoulderPet) end

    local playerPed = PlayerPedId()
    
    if IsModelAPed(model) then
        lib.requestModel(model)
        activeShoulderPet = CreatePed(28, model, 0, 0, 0, 0, true, true)
        SetEntityInvincible(activeShoulderPet, true)
        SetBlockingOfNonTemporaryEvents(activeShoulderPet, true)
    else
        lib.requestModel(model)
        activeShoulderPet = CreateObject(model, 0, 0, 0, true, true, true)
    end

    AttachEntityToEntity(activeShoulderPet, playerPed, GetPedBoneIndex(playerPed, bone), offset.x, offset.y, offset.z, rot.x, rot.y, rot.z, true, true, false, true, 1, true)
    
    lib.notify({ title = 'Shoulder Pet', description = 'Your companion is perched on your shoulder.', type = 'success' })
end

RegisterCommand('removepet', function()
    if activePet then DeleteEntity(activePet) activePet = nil end
    if activeShoulderPet then DeleteEntity(activeShoulderPet) activeShoulderPet = nil end
    lib.notify({ description = 'Pets removed.', type = 'inform' })
end)
