-- ============================================
-- FLOATING 3D UI - Shows above weed plants
-- Displays: growth stage, water level, temperature, health
-- ============================================
local plantUIActive = false
local nearbyPlant = nil

-- Convert world coords to screen coords
local function WorldToScreen(coords)
    local onScreen, sx, sy = GetScreenCoordFromWorldPosition(coords.x, coords.y, coords.z)
    return onScreen, sx, sy
end

-- Draw a status bar (x, y, width, height, value 0-100, color)
local function DrawBar(x, y, w, h, value, r, g, b)
    -- Background
    DrawRect(x, y, w, h, 0, 0, 0, 150)
    -- Fill
    local fillW = (w - 0.004) * (value / 100)
    local fillX = x - (w - 0.004) / 2 + fillW / 2
    DrawRect(fillX, y, fillW, h - 0.004, r, g, b, 220)
end

-- Main draw loop
CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)
        local closestPlant = nil
        local closestDist = 999.0

        -- Find closest plant
        for plantId, plant in pairs(ActivePlants) do
            if plant and plant.entity and DoesEntityExist(plant.entity) then
                local dist = #(pCoords - plant.coords)
                if dist < 8.0 and dist < closestDist then
                    closestDist = dist
                    closestPlant = plantId
                end
            end
        end

        if closestPlant then
            sleep = 0
            local plant = ActivePlants[closestPlant]
            local plantCoords = plant.coords

            -- Position UI above plant
            local uiCoords = vector3(plantCoords.x, plantCoords.y, plantCoords.z + 1.2)
            local onScreen, sx, sy = WorldToScreen(uiCoords)

            if onScreen and closestDist < 5.0 then
                -- Scale based on distance
                local scale = 1.0 - (closestDist / 5.0) * 0.5

                -- Plant name / stage
                local stageNames = { [1] = "Seedling", [2] = "Vegetative", [3] = "Flowering" }
                local stageName = stageNames[plant.stage] or "Growing"
                SetTextScale(0.35 * scale, 0.35 * scale)
                SetTextFont(4)
                SetTextColour(255, 255, 255, 255)
                SetTextOutline()
                SetTextCentre(true)
                BeginTextCommandDisplayText("STRING")
                AddTextComponentSubstringPlayerName("~g~" .. stageName .. "~w~ Plant")
                EndTextCommandDisplayText(sx, sy - 0.06)

                -- Growth bar
                local growthPercent = plant.growthProgress or 0
                if plant.stage < 3 then
                    SetTextScale(0.3 * scale, 0.3 * scale)
                    SetTextFont(4)
                    SetTextColour(200, 200, 200, 255)
                    SetTextOutline()
                    SetTextCentre(true)
                    BeginTextCommandDisplayText("STRING")
                    AddTextComponentSubstringPlayerName("Growth: " .. math.floor(growthPercent) .. "%")
                    EndTextCommandDisplayText(sx, sy - 0.03)
                    DrawBar(sx, sy - 0.01, 0.12 * scale, 0.012, growthPercent, 50, 200, 50)
                else
                    -- Ready to harvest
                    SetTextScale(0.35 * scale, 0.35 * scale)
                    SetTextFont(4)
                    SetTextColour(0, 255, 100, 255)
                    SetTextOutline()
                    SetTextCentre(true)
                    BeginTextCommandDisplayText("STRING")
                    AddTextComponentSubstringPlayerName("~g~Ready to Harvest! ~INPUT_CONTEXT~")
                    EndTextCommandDisplayText(sx, sy - 0.03)
                end

                -- Water bar
                local waterColor = { r = 50, g = 150, b = 255 }
                if plant.water < 20 then
                    waterColor = { r = 255, g = 50, b = 50 }
                end
                SetTextScale(0.28 * scale, 0.28 * scale)
                SetTextFont(4)
                SetTextColour(200, 200, 200, 255)
                SetTextOutline()
                SetTextCentre(true)
                BeginTextCommandDisplayText("STRING")
                AddTextComponentSubstringPlayerName("Water: " .. math.floor(plant.water) .. "%")
                EndTextCommandDisplayText(sx, sy + 0.015)
                DrawBar(sx, sy + 0.035, 0.12 * scale, 0.01, plant.water, waterColor.r, waterColor.g, waterColor.b)

                -- Temperature
                local temp = plant.temperature or 72
                local tempColor = { r = 200, g = 200, b = 200 }
                if temp < Config.Weed.Temperature.idealMin then
                    tempColor = { r = 100, g = 150, b = 255 } -- blue = cold
                elseif temp > Config.Weed.Temperature.idealMax then
                    tempColor = { r = 255, g = 100, b = 50 }   -- red = hot
                end
                SetTextScale(0.28 * scale, 0.28 * scale)
                SetTextFont(4)
                SetTextColour(tempColor.r, tempColor.g, tempColor.b, 255)
                SetTextOutline()
                SetTextCentre(true)
                BeginTextCommandDisplayText("STRING")
                AddTextComponentSubstringPlayerName("Temp: " .. math.floor(temp) .. "F")
                EndTextCommandDisplayText(sx, sy + 0.06)

                -- Health bar
                local healthColor = { r = 50, g = 255, b = 50 }
                if plant.health < 40 then
                    healthColor = { r = 255, g = 50, b = 50 }
                elseif plant.health < 70 then
                    healthColor = { r = 255, g = 200, b = 50 }
                end
                SetTextScale(0.28 * scale, 0.28 * scale)
                SetTextFont(4)
                SetTextColour(200, 200, 200, 255)
                SetTextOutline()
                SetTextCentre(true)
                BeginTextCommandDisplayText("STRING")
                AddTextComponentSubstringPlayerName("Health: " .. math.floor(plant.health) .. "%")
                EndTextCommandDisplayText(sx, sy + 0.085)
                DrawBar(sx, sy + 0.105, 0.12 * scale, 0.01, plant.health, healthColor.r, healthColor.g, healthColor.b)

                -- Interaction prompts
                if closestDist < 2.5 then
                    if plant.stage < 3 then
                        SetTextScale(0.28 * scale, 0.28 * scale)
                        SetTextFont(4)
                        SetTextColour(255, 255, 255, 200)
                        SetTextOutline()
                        SetTextCentre(true)
                        BeginTextCommandDisplayText("STRING")
                        AddTextComponentSubstringPlayerName(
                            "~INPUT_CONTEXT~ Water  ~INPUT_FRONTEND_RRIGHT~ Temp Control"
                        )
                        EndTextCommandDisplayText(sx, sy + 0.14)
                    end
                end
            end
        end

        Wait(sleep)
    end
end)
