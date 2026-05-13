-- ZH EMS Elite: Server-Side Management
local medicalItems = {
    ['bandage'] = 'UseBandage',
    ['medkit'] = 'UseMedkit',
    ['splint'] = 'UseSplint'
}

for item, action in pairs(medicalItems) do
    exports.qbx_core:CreateUseableItem(item, function(source)
        TriggerClientEvent('zh-ems-elite:client:useItem', source, action)
    end)
end

print("^4[ZH EMS Elite]^7 Advanced Medical Infrastructure initialized.")
