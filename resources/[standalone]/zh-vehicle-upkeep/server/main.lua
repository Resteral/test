-- ZH Vehicle Upkeep: Server-Side Logic
local items = {
    ['engine_oil'] = 'RefillOil',
    ['coolant_can'] = 'RefillCoolant',
    ['brake_fluid'] = 'RefillBrakes'
}

for item, exportName in pairs(items) do
    exports.qbx_core:CreateUseableItem(item, function(source)
        TriggerClientEvent('zh-vehicle-upkeep:client:useItem', source, exportName)
    end)
end
