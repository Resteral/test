local currentSettings = {
    mode = 'linear',
    position = 'bottom-left',
    opacity = 1.0
}

-- Load settings from KVP
CreateThread(function()
    local saved = GetResourceKvpString('zh_hud_settings')
    if saved then
        currentSettings = json.decode(saved)
        SendNUIMessage({ action = 'customize', settings = currentSettings })
    end
end)

-- Stats Loop
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local health = GetEntityHealth(ped) - 100
        local armor = GetPedArmour(ped)
        local stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId())
        
        local weapon = GetSelectedPedWeapon(ped)
        local _, ammo = GetAmmoInClip(ped, weapon)
        local maxAmmo = GetMaxAmmoInClip(ped, weapon, true)
        local ammoPercent = (maxAmmo > 0) and (ammo / maxAmmo * 100) or 0

        SendNUIMessage({
            action = 'update',
            stats = {
                health = math.max(0, health),
                armor = armor,
                stamina = stamina,
                ammo = ammo,
                maxAmmo = maxAmmo,
                ammoPercent = ammoPercent
            }
        })
        Wait(250)
    end
end)

-- Buff Monitoring Loop
CreateThread(function()
    while true do
        local buffs = {}
        local playerData = exports.qbx_core:GetPlayerData()
        
        if playerData and playerData.metadata then
            -- Adrenaline / Speed Buff
            if playerData.metadata['is_adrenaline_active'] then
                table.insert(buffs, { type = 'speed', icon = 'bolt' })
            end
            
            -- Regeneration Buff
            if playerData.metadata['health_regen'] and playerData.metadata['health_regen'] > 0 then
                table.insert(buffs, { type = 'strength', icon = 'dna' })
            end

            -- Armor Hardening
            if playerData.metadata['armor_buff'] then
                table.insert(buffs, { type = 'armor-buff', icon = 'shield-virus' })
            end
        end

        SendNUIMessage({
            action = 'updateBuffs',
            buffs = buffs
        })
        Wait(2000)
    end
end)

-- Customization Menu
RegisterCommand('hud_settings', function()
    local menu = {
        id = 'hud_customize',
        title = 'ELITE_HUD // CALIBRATION',
        options = {
            {
                title = 'HUD Mode',
                description = 'Toggle between Tactical Circular and Industrial Linear.',
                metadata = { mode = currentSettings.mode },
                onSelect = function()
                    currentSettings.mode = (currentSettings.mode == 'linear') and 'circular' or 'linear'
                    ApplyAndSave()
                end
            },
            {
                title = 'Position',
                description = 'Relocate the linear interface grid.',
                metadata = { pos = currentSettings.position },
                onSelect = function()
                    local positions = {'bottom-left', 'bottom-right', 'top-left', 'top-right'}
                    for i, p in ipairs(positions) do
                        if p == currentSettings.position then
                            currentSettings.position = positions[(i % #positions) + 1]
                            break
                        end
                    end
                    ApplyAndSave()
                end
            },
            {
                title = 'Opacity',
                description = 'Adjust the transparency of the tactical overlay.',
                onSelect = function()
                    currentSettings.opacity = currentSettings.opacity - 0.2
                    if currentSettings.opacity < 0.2 then currentSettings.opacity = 1.0 end
                    ApplyAndSave()
                end
            }
        }
    }
    lib.registerContext(menu)
    lib.showContext('hud_customize')
end)

function ApplyAndSave()
    SendNUIMessage({ action = 'customize', settings = currentSettings })
    SetResourceKvp('zh_hud_settings', json.encode(currentSettings))
end
