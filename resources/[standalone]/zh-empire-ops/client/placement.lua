local placing = false
local currentProp = nil

local propModels = {
    ['washing_machine'] = `bkr_prop_pr_washing_mach_01a`,
    ['bitcoin_rack'] = `v_res_tre_serverrack`,
}

RegisterNetEvent('zh-empire:client:startPlacement', function(propType)
    if placing then return end
    placing = true
    
    local model = propModels[propType]
    lib.requestModel(model)
    
    currentProp = CreateObject(model, 0, 0, 0, false, false, false)
    SetEntityAlpha(currentProp, 150, false)
    SetEntityCollision(currentProp, false, false)
    
    CreateThread(function()
        while placing do
            local hit, entity, coords, normal = lib.raycast.cam(1, 4)
            if hit then
                SetEntityCoords(currentProp, coords.x, coords.y, coords.z)
                PlaceObjectOnGroundProperly(currentProp)
                
                lib.showTextUI('[E] - Confirm | [G] - Rotate | [ESC] - Cancel')
                
                if IsControlJustPressed(0, 38) then -- E
                    ConfirmPlacement(propType, GetEntityCoords(currentProp), GetEntityRotation(currentProp))
                    break
                end
                
                if IsControlPressed(0, 47) then -- G
                    local rot = GetEntityRotation(currentProp)
                    SetEntityRotation(currentProp, rot.x, rot.y, rot.z + 2.0)
                end
            end
            
            if IsControlJustPressed(0, 202) then -- ESC
                CancelPlacement()
                break
            end
            Wait(0)
        end
        lib.hideTextUI()
    end)
end)

function ConfirmPlacement(type, coords, rot)
    placing = false
    DeleteEntity(currentProp)
    TriggerServerEvent('zh-empire:server:saveOp', type, coords, rot)
end

function CancelPlacement()
    placing = false
    DeleteEntity(currentProp)
end
