-- ============================================
-- HOTBAR - Bottom of screen, slots 1-5
-- ============================================
local hotbarVisible = true
local activeSlot = nil

-- Draw the hotbar
CreateThread(function()
    while true do
        if hotbarVisible and cachedInventory and cachedInventory.slots then
            local baseX = 0.5 - (INV.Config.HotbarSlots * 0.04) / 2
            local baseY = 0.94

            for i = 1, INV.Config.HotbarSlots do
                local slotX = baseX + (i - 1) * 0.042
                local isActive = (activeSlot == i)

                -- Slot background
                if isActive then
                    DrawRect(slotX, baseY, 0.038, 0.055, 50, 200, 50, 150)
                else
                    DrawRect(slotX, baseY, 0.038, 0.055, 0, 0, 0, 120)
                end

                -- Border
                DrawRect(slotX, baseY - 0.028, 0.038, 0.002, 255, 255, 255, isActive and 200 or 80)
                DrawRect(slotX, baseY + 0.028, 0.038, 0.002, 255, 255, 255, isActive and 200 or 80)
                DrawRect(slotX - 0.019, baseY, 0.002, 0.055, 255, 255, 255, isActive and 200 or 80)
                DrawRect(slotX + 0.019, baseY, 0.002, 0.055, 255, 255, 255, isActive and 200 or 80)

                -- Slot number
                SetTextScale(0.25, 0.25)
                SetTextFont(4)
                SetTextColour(200, 200, 200, 150)
                SetTextCentre(true)
                BeginTextCommandDisplayText("STRING")
                AddTextComponentSubstringPlayerName(tostring(i))
                EndTextCommandDisplayText(slotX, baseY - 0.023)

                -- Item in slot
                local slot = cachedInventory.slots[i]
                if slot then
                    -- Item name
                    SetTextScale(0.25, 0.25)
                    SetTextFont(4)
                    SetTextColour(255, 255, 255, 255)
                    SetTextCentre(true)
                    BeginTextCommandDisplayText("STRING")
                    local displayName = #slot.label > 8 and slot.label:sub(1, 7) .. "." or slot.label
                    AddTextComponentSubstringPlayerName(displayName)
                    EndTextCommandDisplayText(slotX, baseY - 0.005)

                    -- Count
                    if slot.count > 1 then
                        SetTextScale(0.22, 0.22)
                        SetTextFont(4)
                        SetTextColour(200, 200, 100, 255)
                        SetTextCentre(true)
                        BeginTextCommandDisplayText("STRING")
                        AddTextComponentSubstringPlayerName("x" .. slot.count)
                        EndTextCommandDisplayText(slotX, baseY + 0.012)
                    end
                end
            end
        end
        Wait(0)
    end
end)

-- Hotbar key binds (1-5)
CreateThread(function()
    local keys = { 157, 158, 160, 164, 165 } -- 1,2,3,4,5

    while true do
        Wait(0)

        for i, key in ipairs(keys) do
            if IsControlJustPressed(0, key) and not isOpen then
                if activeSlot == i then
                    activeSlot = nil
                else
                    activeSlot = i

                    -- Use the item in this slot
                    if cachedInventory and cachedInventory.slots and cachedInventory.slots[i] then
                        local slot = cachedInventory.slots[i]
                        if slot.usable then
                            TriggerServerEvent('inventory:server:useItem', i)
                        end
                    end
                end
            end
        end
    end
end)

-- Toggle hotbar visibility
RegisterCommand('togglehotbar', function()
    hotbarVisible = not hotbarVisible
end, false)
