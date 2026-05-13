-- ZH Beauty Elite: Nail Customization & Animation
local duiObject = nil
local txdName = "nails_runtime"
local txnName = "custom_polish"

-- Command to open Nail Studio
RegisterCommand('nails', function()
    local ped = PlayerPedId()
    
    -- STEP 1: SITTING & RINSING
    if lib.progressBar({
        duration = 5000,
        label = 'Rinsing and Preparing Surface...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' }
    }) then
        -- Particle Effect: Water Rinse
        UseParticleFxAssetNextCall("core")
        StartParticleFxLoopedAtCoord("ent_dst_water_fire_h", GetEntityCoords(ped), 0.0, 0.0, 0.0, 1.0, false, false, false, false)
        
        exports.qbx_core:Notify("Surface Rinsed. Beginning Professional Application.", "success")
        
        -- STEP 2: APPLICATION (UI)
        SetTimeout(1000, function()
            SetNuiFocus(true, true)
            SendNUIMessage({ action = "open" })
        end)
    end
end)

-- Handle Save Beauty
RegisterNUICallback('saveBeauty', function(data, cb)
    local imgData = data.img
    local mode = data.mode
    local ped = PlayerPedId()
    
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    ClearPedTasks(ped)
    
    local targetTexture = 'mp_f_freemode_01_p_v_hands_000'
    if mode == 'makeup' then targetTexture = 'mp_f_freemode_01_p_v_head_000'
    elseif mode == 'hair' then targetTexture = 'mp_f_freemode_01_p_v_hair_000' end
    
    exports.qbx_core:Notify("Injecting Custom " .. mode:upper() .. "...", "success")
    
    -- DUI Injection
    if duiObject then DestroyDui(duiObject) end
    duiObject = CreateDui(imgData, 600, 400)
    local duiHandle = GetDuiHandle(duiObject)
    
    local txd = CreateRuntimeTxd(txdName)
    local txn = CreateRuntimeTextureFromDuiHandle(txd, txnName, duiHandle)
    
    -- Apply to Player Ped
    AddReplaceTexture('mp_f_freemode_01', targetTexture, txdName, txnName)
    AddReplaceTexture('mp_m_freemode_01', targetTexture, txdName, txnName)
    
    exports.qbx_core:Notify("Beauty Application Complete.", "success")
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    local ped = PlayerPedId()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    ClearPedTasks(ped)
    cb('ok')
end)
