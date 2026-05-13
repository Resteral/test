local isRobbing = false
local currentGuards = {}

-- NPC Guard Configurations
local guardModels = { 
    "s_m_m_security_01", "s_m_m_chemsec_01", 
    "s_f_y_cop_01", "s_f_y_scrubs_01" -- Added Female Tactical Operatives
}
local guardWeapons = { "WEAPON_CARBINERIFLE", "WEAPON_SMG", "WEAPON_PUMPSHOTGUN" }

-- Function to Spawn Tactical Guards
function SpawnHeistGuards(coords, count)
    local guardCount = count or 4
    for i = 1, guardCount do
        local model = GetHashKey(guardModels[math.random(#guardModels)])
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(1) end

        local spawnCoords = vec3(coords.x + math.random(-15, 15), coords.y + math.random(-15, 15), coords.z)
        local guard = CreatePed(4, model, spawnCoords.x, spawnCoords.y, spawnCoords.z, 0.0, true, true)
        
        GiveWeaponToPed(guard, GetHashKey(guardWeapons[math.random(#guardWeapons)]), 250, false, true)
        SetPedCombatAttributes(guard, 46, true)
        SetPedCombatAbility(guard, 2)
        SetPedRelationshipGroupHash(guard, GetHashKey("HATES_PLAYER"))
        
        TaskCombatPed(guard, PlayerPedId(), 0, 16)
        table.insert(currentGuards, guard)
    end
end

-- Bank Truck Robbery Logic
function StartBankTruckRobbery(vehicle)
    if isRobbing then return end
    
    local ped = PlayerPedId()
    local coords = GetEntityCoords(vehicle)
    
    local hasThermite = exports.ox_inventory:Search('count', 'thermite')
    if hasThermite < 1 then
        exports.qbx_core:Notify('You need Thermite to breach these armored doors!', 'error')
        return
    end

    isRobbing = true
    
    if lib.progressBar({ duration = 10000, label = 'Planting Thermite...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@thermal_charge', clip = 'thermal_charge' } }) then
        
        SpawnHeistGuards(coords, 3) -- Additional reinforcements on breach
        
        TriggerServerEvent('zh-heist:server:removeThermite')
        Wait(2000)
        AddExplosion(coords.x, coords.y, coords.z, 2, 1.0, true, false, 1.0)
        SetVehicleDoorBroken(vehicle, 2, false)
        SetVehicleDoorBroken(vehicle, 3, false)
        
        local success = lib.skillCheck({'hard', 'hard', 'hard'}, {'w', 'a', 's', 'd'})
        if success then
            exports.qbx_core:Notify('Vault breached! Loot the cargo!', 'success')
            TriggerServerEvent('zh-heist:server:lootBankTruck')
        else
            exports.qbx_core:Notify('The internal lock jammed! Get out of there!', 'error')
        end
    end
    
    isRobbing = false
end

-- Paleto Convoy Event
local paletoTrucks = {
    vec4(-174.5, 6265.1, 31.5, 45.0),
    vec4(-180.2, 6270.5, 31.5, 45.0),
    vec4(-185.8, 6275.8, 31.5, 45.0)
}

CreateThread(function()
    local truckModel = GetHashKey("stockade")
    RequestModel(truckModel)
    while not HasModelLoaded(truckModel) do Wait(1) end

    for _, spawn in ipairs(paletoTrucks) do
        local vehicle = CreateVehicle(truckModel, spawn.x, spawn.y, spawn.z, spawn.w, false, true)
        SetEntityAsMissionEntity(vehicle, true, true)
        SetVehicleOnGroundProperly(vehicle)
        SetVehicleDoorsLocked(vehicle, 2)
        
        -- Guard the truck immediately
        SpawnHeistGuards(vec3(spawn.x, spawn.y, spawn.z), 3)

        -- Add Target to the Back Doors
        exports.ox_target:addLocalEntity(vehicle, {
            {
                label = "Breach Bank Truck (Thermite)",
                icon = "fas fa-bomb",
                onSelect = function()
                    StartBankTruckRobbery(vehicle)
                end,
                distance = 2.0
            }
        })
    end
end)
