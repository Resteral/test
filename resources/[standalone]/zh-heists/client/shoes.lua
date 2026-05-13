-- ZH-Heists: Tactical Sneaker System
local currentSpeedBuff = 1.0

-- Shoe Buff Mapping
local shoeBuffs = {
    ['common_kicks'] = 1.0,
    ['nexus_runners'] = 1.15,
    ['cyber_v3_sneakers'] = 1.30
}

-- Application Loop
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if currentSpeedBuff > 1.0 then
            SetRunSprintMultiplierForPlayer(PlayerId(), currentSpeedBuff)
            if currentSpeedBuff >= 1.30 then
                RestorePlayerStamina(PlayerId(), 1.0) -- Infinite stamina for Elite Tier
            end
        else
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
        end
        Wait(1000)
    end
end)

-- Use Event (Triggered by Inventory)
RegisterNetEvent('zh-heists:client:equipShoes', function(itemName)
    local buff = shoeBuffs[itemName]
    if buff then
        currentSpeedBuff = buff
        exports.qbx_core:Notify("Equipped: " .. itemName .. ". Speed Multiplier: " .. buff, "success")
    end
end)
