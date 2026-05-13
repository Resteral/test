-- ZH Cooking Elite: Tactical Culinary System
local isNuiOpen = false

-- Interaction: Cutting Board and Stove
exports.ox_target:addModel({ `prop_cooker_03`, `prop_cutting_board_01` }, {
    {
        label = "Start Tactical Preparation",
        icon = "fas fa-utensils",
        onSelect = function()
            OpenCookingUI()
        end
    }
})

function OpenCookingUI()
    isNuiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openCooking" })
end

-- NUI Callbacks
RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    isNuiOpen = false
    cb('ok')
end)

RegisterNUICallback('finishCooking', function(data, cb)
    local recipeId = data.recipeId
    
    -- Play cooking animation before reward
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "PROP_HUMAN_BBQ", 0, true)
    
    SetTimeout(5000, function()
        ClearPedTasks(ped)
        TriggerServerEvent('zh-cooking:server:rewardMeal', recipeId)
    end)
    
    cb('ok')
end)

-- Recipe Book Logic
exports.qbx_core:CreateUseableItem('recipe_book_elite', function()
    local ped = PlayerPedId()
    if lib.progressBar({
        duration = 5000,
        label = 'Reading Ancient Syndicate Techniques...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@code_human_in_car_mp_actions@v_sign@bodhi@rps@base', clip = 'idle_a' }
    }) then
        exports.qbx_core:Notify("You have unlocked high-tier tactical recipes.", "success")
        -- In a full system, this would unlock flags in metadata
    end
end)
