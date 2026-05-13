-- ZH Weapon Caches: Supply Drop Locations
local cacheProps = { `prop_box_wood_05a`, `prop_mil_crate_01`, `prop_crashed_heli` }

local supplyDrops = {
    { coords = vec3(-1147.0, -2002.0, 13.0), label = "Crashed Supply Plane", icon = "plane-arrival" },
    { coords = vec3(2100.0, 4800.0, 41.0), label = "Desert Drop Site", icon = "parachute-box" },
    { coords = vec3(-2500.0, 2300.0, 3.0), label = "Coastal Wreckage", icon = "anchor" }
}

CreateThread(function()
    for _, drop in ipairs(supplyDrops) do
        exports.ox_target:addSphereZone({
            coords = drop.coords,
            radius = 3.0,
            options = {
                {
                    label = "Search Wreckage",
                    icon = "fas fa-magnifying-glass",
                    onSelect = function()
                        SearchCrate(drop)
                    end
                }
            }
        })
    end
end)

function SearchCrate(drop)
    if lib.progressBar({
        duration = 10000,
        label = "Searching through " .. drop.label .. "...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
    }) then
        TriggerServerEvent('zh-inventory:server:lootCache')
    end
end
