-- OASIS_UNIFIED_CORE // PROCEDURAL_ANIM_PLAYER
-- This logic bridges the Blender 5.1 JSON manifest to the FiveM Ped Bone Grid.

RegisterNetEvent('zh-oasis:client:playProcedural', function()
    local ped = PlayerPedId()
    local raw = LoadResourceFile(GetCurrentResourceName(), "nui/assets/anim_data.json")
    
    if not raw then 
        return exports.qbx_core:Notify("ERROR: Animation manifest (anim_data.json) not found.", "error") 
    end
    
    local animData = json.decode(raw)
    exports.qbx_core:Notify("Neural link established. Playing Blender manifest...", "success")

    Citizen.CreateThread(function()
        -- Loop through the frames exfiltrated from Blender
        for _, frame in ipairs(animData.frames) do
            for boneName, rot in pairs(frame) do
                local boneIdx = GetEntityBoneIndexByName(ped, boneName)
                if boneIdx ~= -1 then
                    -- Apply the raw Euler rotations from the 5.1 manifest
                    SetEntityBoneRotation(ped, boneIdx, rot[1], rot[2], rot[3], 0, true)
                end
            end
            Wait(33) -- Matches the 30FPS Blender Manifest
        end
        exports.qbx_core:Notify("Animation sequence complete.", "inform")
    end)
end)

RegisterCommand('test_anim', function()
    TriggerEvent('zh-oasis:client:playProcedural')
end)
