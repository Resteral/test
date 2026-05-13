-- ZH-Heists: Scavenging & Multi-Tier Cargo
local crateTiers = {
    [1] = { model = "prop_wooden_crate_01a", tool = "crowbar", label = "Wooden Supply Crate", loot = "Common Parts", anim = "prying" },
    [2] = { model = "prop_mil_crate_01", tool = "cutting_torch", label = "Military Hardware Crate", loot = "Rare Components", anim = "welding" },
    [3] = { model = "prop_ld_case_01", tool = "hacking_laptop", label = "Encrypted Tech Case", loot = "Crypto / High Tech", anim = "hacking" }
}

local crateLocations = {
    { coords = vec4(1210.5, -3120.2, 4.5, 90.0), tier = 1 },
    { coords = vec4(1208.2, -3115.5, 4.5, 45.0), tier = 2 },
    { coords = vec4(966.3, -1862.3, 30.2, 180.0), tier = 1 },
    { coords = vec4(1730.0, 3260.0, 40.5, 270.0), tier = 2 },
    { coords = vec4(255.0, 225.0, 101.0, 0.0), tier = 3 }, -- Pacific Bank Tech Case
}

CreateThread(function()
    for _, loc in ipairs(crateLocations) do
        local tierData = crateTiers[loc.tier]
        local modelHash = GetHashKey(tierData.model)
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do Wait(1) end

        local crate = CreateObject(modelHash, loc.coords.x, loc.coords.y, loc.coords.z, false, true, false)
        SetEntityHeading(crate, loc.coords.w)
        FreezeEntityPosition(crate, true)
        
        -- Interaction based on Tier
        exports.ox_target:addLocalEntity(crate, {
            {
                label = "Breach " .. tierData.label .. " (" .. tierData.tool .. ")",
                icon = "fas fa-box-open",
                items = tierData.tool,
                onSelect = function()
                    BreachCrate(crate, loc.tier)
                end,
                distance = 1.5
            }
        })
    end
end)

function BreachCrate(entity, tier)
    local tierData = crateTiers[tier]
    local config = {
        duration = tier * 5000, -- Tier 1 = 5s, Tier 2 = 10s, Tier 3 = 15s
        label = 'Breaching ' .. tierData.label .. '...',
        anim = {}
    }

    if tierData.anim == "prying" then
        config.anim = { dict = 'amb@world_human_hammering@male@base', clip = 'base' }
        config.prop = { model = `prop_tool_crowbar`, bone = 57005, pos = vec3(0.1, 0.0, 0.0), rot = vec3(0.0, 90.0, 0.0) }
    elseif tierData.anim == "welding" then
        config.anim = { dict = 'amb@world_human_welding@male@base', clip = 'base' }
        config.prop = { model = `prop_weld_torch`, bone = 57005, pos = vec3(0.1, 0.0, 0.0), rot = vec3(0.0, 90.0, 0.0) }
    elseif tierData.anim == "hacking" then
        config.anim = { dict = 'anim@heists@ornate_bank@hack', clip = 'hack_loop' }
    end

    if lib.progressBar(config) then
        TriggerServerEvent('zh-heist:server:lootCrateTier', tier)
        
        SetEntityAlpha(entity, 150, false)
        Wait(500)
        DeleteEntity(entity)
        exports.qbx_core:Notify(tierData.label .. ' breached. ' .. tierData.loot .. ' secured.', 'success')
    end
end
