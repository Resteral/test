-- ZH-Tailor Elite: Server-Side Operations
local playerDesigns = {}

RegisterNetEvent('zh-tailor:server:craftDesign', function(designData)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Requirement Check: 5x Luxury Fabric
    local fabricCount = exports.ox_inventory:Search(src, 'count', 'luxury_fabric')
    if fabricCount < 5 then
        return TriggerClientEvent('qbx_core:client:Notify', src, "Insufficient materials. 5x Luxury Fabric required for custom tailoring.", "error")
    end

    if exports.ox_inventory:RemoveItem(src, 'luxury_fabric', 5) then
        local designId = 'design_' .. math.random(1000, 9999)
        local info = {
            id = designId,
            creator = player.PlayerData.charinfo.firstname .. " " .. player.PlayerData.charinfo.lastname,
            clothing = designData,
            label = "Custom Design: " .. (designData.label or "Elite Attire")
        }

        exports.ox_inventory:AddItem(src, 'custom_design', 1, info)
        TriggerClientEvent('qbx_core:client:Notify', src, "Design Architected. Your custom attire is ready for fitting.", "success")
    end
end)

-- Useable item logic
exports.qbx_core:CreateUseableItem('custom_design', function(source, item)
    local src = source
    if item.metadata and item.metadata.clothing then
        TriggerClientEvent('zh-tailor:client:applyDesign', src, item.metadata.clothing)
    end
end)

RegisterNetEvent('zh-tailor:server:sellItem', function(itemName, price)
    local src = source
    if exports.ox_inventory:RemoveItem(src, itemName, 1) then
        exports.ox_inventory:AddItem(src, 'cash', price)
        exports.qbx_core:Notify(src, "Luxury item liquidated for $" .. price, "success")
    end
end)
