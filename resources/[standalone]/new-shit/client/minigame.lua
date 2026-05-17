-- ============================================
-- PICKING MINIGAME - Timing-based bud harvest
-- A bar moves back and forth, press E to stop it
-- Hit the sweet spot for better yield
-- ============================================
local minigameActive = false
local minigamePlantId = nil
local minigameResults = {}
local currentRound = 0

-- Trigger the minigame
function TriggerMinigame(plantId)
    if minigameActive then return end
    minigameActive = true
    minigamePlantId = plantId
    minigameResults = {}
    currentRound = 0

    -- Start NUI minigame
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'startMinigame',
        data = {
            rounds = Config.Minigame.Rounds,
            speed = Config.Minigame.BarSpeed,
        }
    })
end

-- NUI Callback: round result
RegisterNUICallback('minigameRound', function(data, cb)
    currentRound = currentRound + 1
    local result = data.result -- "perfect", "good", "ok", "miss"

    table.insert(minigameResults, result)

    if result == "perfect" then
        ShowNotification("~g~PERFECT! Clean cut!")
    elseif result == "good" then
        ShowNotification("~y~Good trim!")
    elseif result == "ok" then
        ShowNotification("~w~Decent cut")
    else
        ShowNotification("~r~Clumsy! You lost some buds")
    end

    cb('ok')
end)

-- NUI Callback: minigame complete
RegisterNUICallback('minigameComplete', function(data, cb)
    minigameActive = false
    SetNuiFocus(false, false)

    -- Calculate results
    local misses = 0
    local totalMultiplier = 0

    for _, result in ipairs(minigameResults) do
        if result == "perfect" then
            totalMultiplier = totalMultiplier + Config.Minigame.PerfectBonus
        elseif result == "good" then
            totalMultiplier = totalMultiplier + Config.Minigame.GoodBonus
        elseif result == "ok" then
            totalMultiplier = totalMultiplier + Config.Minigame.OKBonus
        else
            misses = misses + 1
            totalMultiplier = totalMultiplier + Config.Minigame.MissPenalty
        end
    end

    -- Average quality
    local avgQuality = totalMultiplier / #minigameResults

    if misses >= Config.Minigame.MaxMisses then
        -- Failed
        TriggerServerEvent('drugs:server:harvestFailed', minigamePlantId)
    else
        -- Success
        TriggerServerEvent('drugs:server:harvestPlant', minigamePlantId, avgQuality)
    end

    minigamePlantId = nil
    cb('ok')
end)

-- NUI Callback: close
RegisterNUICallback('closeMinigame', function(data, cb)
    minigameActive = false
    SetNuiFocus(false, false)
    minigamePlantId = nil
    cb('ok')
end)
