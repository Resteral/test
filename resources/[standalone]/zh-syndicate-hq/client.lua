local briefingTable = `prop_table_03_sh`

exports.ox_target:addModel(briefingTable, {
    {
        label = "Access Strategic Hub",
        icon = "fas fa-map-location-dot",
        onSelect = function()
            OpenHQMenu()
        end
    }
})

function OpenHQMenu()
    lib.registerContext({
        id = 'hq_main',
        title = 'SYNDICATE_OPERATIONS',
        options = {
            {
                title = 'Global Operations Map',
                description = 'Track all active members and property status.',
                icon = 'fas fa-satellite',
                onSelect = function()
                    ToggleMemberBlips()
                end
            },
            {
                title = 'Armory Management',
                description = 'Access bulk armory and loadout kits.',
                icon = 'fas fa-gun',
                onSelect = function()
                    exports.ox_inventory:openInventory('stash', 'syndicate_armory')
                end
            },
            {
                title = 'Operation Briefings',
                description = 'View city-wide intelligence and quest data.',
                icon = 'fas fa-file-contract',
                onSelect = function()
                    ExecuteCommand('phone:quests') -- Open Questlog via phone
                end
            }
        }
    })
    lib.showContext('hq_main')
end

local blipsActive = false
function ToggleMemberBlips()
    blipsActive = not blipsActive
    TriggerServerEvent('zh-syndicate:server:syncBlips', blipsActive)
    lib.notify({title = 'Operations Sync', description = 'Member tracking ' .. (blipsActive and 'ENABLED' or 'DISABLED'), type = 'inform'})
end
