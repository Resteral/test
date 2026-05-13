-- ZH-Heists: Tactical Guard Engine
local activeGuards = {}

function SpawnTacticalGuards(coords, model, weapon, count, group)
    local modelHash = GetHashKey(model)
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Wait(1) end

    for i = 1, count do
        local offset = vec3(math.random(-5, 5), math.random(-5, 5), 0)
        local ped = CreatePed(4, modelHash, coords.x + offset.x, coords.y + offset.y, coords.z, 0.0, true, true)
        
        SetPedRelationshipGroupHash(ped, GetHashKey(group or "HATES_PLAYER"))
        GiveWeaponToPed(ped, GetHashKey(weapon or "WEAPON_CARBINERIFLE"), 250, false, true)
        SetPedCombatAttributes(ped, 46, true)
        SetPedCombatAbility(ped, 2)
        SetEntityInvincible(ped, false)
        SetPedArmour(ped, 100)
        
        table.insert(activeGuards, ped)
    end
end

-- Clear Guards
function ClearHeistGuards()
    for _, ped in ipairs(activeGuards) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    activeGuards = {}
end
