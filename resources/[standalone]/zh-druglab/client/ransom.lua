-- ZH-Druglab: Ransom Production (3-Step Cycle)

-- STEP 1: Chemical Extraction (Creating Base)
exports.ox_target:addBoxZone({
    coords = vec3(1005.5, -2520.0, 21.0), -- Inside Industrial Lab
    size = vec3(2, 2, 2),
    rotation = 0,
    options = {
        {
            label = "Step 1: Extract Ransom Base (Acetone + Pseudo)",
            icon = "fas fa-flask",
            onSelect = function()
                ProcessRansom("extract")
            end
        }
    }
})

-- STEP 2: Refinement (Creating Pure Ransom)
exports.ox_target:addBoxZone({
    coords = vec3(1007.2, -2518.5, 21.0),
    size = vec3(2, 2, 2),
    rotation = 0,
    options = {
        {
            label = "Step 2: Refine Ransom Base (Heat)",
            icon = "fas fa-fire",
            onSelect = function()
                ProcessRansom("refine")
            end
        }
    }
})

-- STEP 3: Final Packaging
exports.ox_target:addBoxZone({
    coords = vec3(1009.0, -2517.0, 21.0),
    size = vec3(2, 2, 2),
    rotation = 0,
    options = {
        {
            label = "Step 3: Package Ransom Doses",
            icon = "fas fa-box",
            onSelect = function()
                ProcessRansom("package")
            end
        }
    }
})

function ProcessRansom(stage)
    local config = {
        ["extract"] = { label = "Extracting Ransom Base...", time = 10000, skills = {'easy', 'medium'}, item = "ransom_base" },
        ["refine"] = { label = "Refining Ransom Compound...", time = 15000, skills = {'medium', 'medium', 'hard'}, item = "pure_ransom" },
        ["package"] = { label = "Packaging Ransom Doses...", time = 8000, skills = {'easy', 'easy', 'easy'}, item = "ransom_baggy" }
    }
    
    local data = config[stage]
    
    -- Start Progress Bar
    if lib.progressBar({ 
        duration = data.time, 
        label = data.label, 
        useWhileDead = false, 
        canCancel = true, 
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' } 
    }) then
        -- Step 2: Skill Check (Minigame)
        local success = lib.skillCheck(data.skills, {'w', 'a', 's', 'd'})
        
        if success then
            TriggerServerEvent('zh-druglab:server:completeRansomStep', stage)
            
            -- Trigger Quest Updates
            if stage == "extract" then
                TriggerEvent('zh-nexus:client:updateQuest', "Step 3: Base extraction successful. Move to the Thermal Station. Refine the compound into Pure Ransom. Watch the heat.")
            elseif stage == "refine" then
                TriggerEvent('zh-nexus:client:updateQuest', "Step 4: Refinement complete. Pure compound secured. Final Stage: Pack the liquid into baggies at the distribution table.")
            end
        else
            exports.qbx_core:Notify("Batch Ruined: Synthesis failure. Materials lost.", "error")
        end
    end
end
