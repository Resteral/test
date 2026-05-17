-- ============================================
-- CRAFTING SYSTEM - Server
-- Validates recipes, consumes items, gives output
-- ============================================
local inv = 'custom-inventory'

RegisterNetEvent('cc:server:craft', function(recipeId)
    local source = source
    local recipe = CC.RecipeMap[recipeId]
    if not recipe then return end

    -- Check crafting level
    local playerLevel = GetSkillLevel(source, 'crafting')
    if playerLevel < recipe.requiredLevel then
        TriggerClientEvent('cc:client:craftResult', source, false, 'Your crafting level is too low (need level ' .. recipe.requiredLevel .. ')')
        return
    end

    -- Check all inputs
    for _, input in ipairs(recipe.inputs) do
        if not exports[inv]:HasItem(source, input.item, input.amount) then
            TriggerClientEvent('cc:client:craftResult', source, false, 'Missing materials')
            return
        end
    end

    -- Remove inputs
    for _, input in ipairs(recipe.inputs) do
        exports[inv]:RemoveItem(source, input.item, input.amount)
    end

    -- Start crafting
    TriggerClientEvent('cc:client:craftStarted', source, recipeId, recipe.time)
end)

RegisterNetEvent('cc:server:craftComplete', function(recipeId)
    local source = source
    local recipe = CC.RecipeMap[recipeId]
    if not recipe then return end

    -- Calculate yield bonus from crafting level
    local level = GetSkillLevel(source, 'crafting')
    local yieldBonus = 1.0 + (level * (CC.Config.Progression.BonusPerLevel.crafting.yieldBonus or 0))

    local amount = math.floor(recipe.output.amount * yieldBonus)
    amount = math.max(recipe.output.amount, amount) -- at least base amount

    -- Give output
    local ok = exports[inv]:AddItem(source, recipe.output.item, amount)
    if ok then
        -- Give XP
        AddSkillXP(source, 'crafting', recipe.xp or CC.Config.Crafting.BaseXP)

        TriggerClientEvent('cc:client:craftResult', source, true, amount, recipe.output.item)
    else
        TriggerClientEvent('cc:client:craftResult', source, false, 'Inventory full')
    end
end)

-- Send recipe list with player's craftable status
RegisterNetEvent('cc:server:requestRecipes', function()
    local source = source
    local playerLevel = GetSkillLevel(source, 'crafting')

    local recipes = {}
    for _, recipe in ipairs(CC.Recipes) do
        local canCraft = true
        local missingItems = {}

        -- Check level
        if playerLevel < recipe.requiredLevel then
            canCraft = false
        end

        -- Check items
        for _, input in ipairs(recipe.inputs) do
            local has = exports[inv]:GetItemCount(source, input.item) or 0
            if has < input.amount then
                canCraft = false
                table.insert(missingItems, input.item)
            end
        end

        table.insert(recipes, {
            id = recipe.id,
            category = recipe.category,
            label = recipe.label,
            output = recipe.output,
            inputs = recipe.inputs,
            time = recipe.time,
            requiredLevel = recipe.requiredLevel,
            xp = recipe.xp,
            canCraft = canCraft,
            locked = playerLevel < recipe.requiredLevel,
        })
    end

    TriggerClientEvent('cc:client:receiveRecipes', source, recipes, playerLevel)
end)

print("[^2Crew-Craft^0] Crafting loaded")
