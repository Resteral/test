local raidZone = {
    coords = vector3(970.0, -2160.0, 29.5),
    radius = 50.0,
    active = false
}

local raidGuards = {}

RegisterCommand('startraid', function()
    -- This could be triggered by an item or a group leader
    StartRaid()
end)

function StartRaid()
    if raidZone.active then return end
    raidZone.active = true
    
    lib.notify({ title = 'Raid Started', description = 'Clear the warehouse of rival gang members!', type = 'warning' })
    
    -- Spawn Guards
    local guardCoords = {
        vector3(964.0, -2155.0, 29.5),
        vector3(975.0, -2165.0, 29.5),
        vector3(955.0, -2160.0, 29.5),
        vector3(980.0, -2150.0, 29.5),
        vector3(960.0, -2170.0, 29.5)
    }

    local model = `g_m_y_lost_01`
    lib.requestModel(model)
    
    for i, coords in ipairs(guardCoords) do
        local guard = CreatePed(4, model, coords.x, coords.y, coords.z, 0.0, true, false)
        GiveWeaponToPed(guard, `WEAPON_COMPACTRIFLE`, 255, false, true)
        SetPedAsEnemy(guard, true)
        SetPedCombatAttributes(guard, 46, true)
        SetPedRelationshipGroupHash(guard, `HATES_PLAYER`)
        TaskCombatPed(guard, PlayerPedId(), 0, 16)
        table.insert(raidGuards, guard)
    end

    -- Add Loot Crate at the end
    CreateRaidLoot()
end

function CreateRaidLoot()
    local model = `prop_box_tea01a`
    lib.requestModel(model)
    local loot = CreateObject(model, 970.0, -2160.0, 28.5, true, false, false)
    PlaceObjectOnGroundProperly(loot)
    
    exports.ox_target:addLocalEntity(loot, {
        {
            name = 'claim_raid_loot',
            icon = 'fas fa-sack-dollar',
            label = 'Raid the Stash',
            canInteract = function() return #GetAliveGuards() == 0 end,
            onSelect = function()
                ClaimRaidLoot(loot)
            end
        }
    })
end

function GetAliveGuards()
    local alive = {}
    for _, g in ipairs(raidGuards) do
        if DoesEntityExist(g) and not IsPedDeadOrDying(g) then
            table.insert(alive, g)
        end
    end
    return alive
end

function ClaimRaidLoot(obj)
    if lib.progressBar({
        duration = 10000,
        label = 'Looting Rival Stash...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true }
    }) then
        TriggerServerEvent('zh-turfs:server:completeRaid')
        DeleteEntity(obj)
        raidZone.active = false
        raidGuards = {}
    end
end
