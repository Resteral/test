RegisterNetEvent('zh-mining:server:mineOre', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local chance = math.random(1, 100)
    local item = 'stone'
    local amount = math.random(1, 3)

    if chance > 95 then
        item = 'diamond_ore'
        amount = 1
    elseif chance > 80 then
        item = 'gold_ore'
        amount = 1
    end

    exports.ox_inventory:AddItem(src, item, amount)
    exports.qbx_core:Notify(src, "Extracted " .. amount .. "x " .. item, "success")
    TriggerServerEvent('zh-oasis:server:addXP', 100, 'Resource Extraction')
end)
