-- ZH Tattoo Elite: Client Injection System
local duiObject = nil
local txdName = "tattoo_runtime"
local txnName = "custom_ink"

-- Command to open Tattoo App
RegisterCommand('tattoo', function()
    -- Check for Artist Job (Add check here)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open" })
end)

-- Handle Save Tattoo
RegisterNUICallback('saveTattoo', function(data, cb)
    local imgData = data.img
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    
    exports.qbx_core:Notify("Ink Injection Initiated. Calibrating...", "success")
    
    -- Create DUI and Inject
    if duiObject then DestroyDui(duiObject) end
    
    duiObject = CreateDui(imgData, 512, 512)
    local duiHandle = GetDuiHandle(duiObject)
    
    local txd = CreateRuntimeTxd(txdName)
    local txn = CreateRuntimeTextureFromDuiHandle(txd, txnName, duiHandle)
    
    -- Apply to Player Ped (This replaces the torso texture for demo purposes)
    -- WARNING: Replacing 'mp_m_freemode_01_p_v_torso_000' is a placeholder
    AddReplaceTexture('mp_m_freemode_01', 'mp_m_freemode_01_p_v_torso_000', txdName, txnName)
    
    exports.qbx_core:Notify("Custom Tattoo Applied Successfully.", "success")
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    cb('ok')
end)
