-- ZH Cooking Elite: Tactical Culinary System (Server)
local qbx = exports.qbx_core

qbx:CreateUseableItem('recipe_book_elite', function(source, item)
    TriggerClientEvent('zh-cooking:client:useRecipeBook', source)
end)

RegisterNetEvent('zh-cooking:server:rewardMeal', function(recipeId)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    
    local items = {
        ['bleeder'] = 'bleeder_burger',
        ['creamer'] = 'creamer_milkshake'
    }
    
    local itemToGive = items[recipeId] or 'bleeder_burger'
    
    if exports.ox_inventory:AddItem(src, itemToGive, 1) then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Cooking Complete', description = 'You processed a delicious tactical meal!', type = 'success' })
    end
end)
