-- ============================================================================
-- ZH-DRUGLAB: Growing Minigame (Water Timing)
-- A bar bounces left to right — press SPACE when the marker is in the green zone
-- Simple, fast, satisfying
-- ============================================================================

local growGamePromise = nil
local growGameActive = false

---Start the growing minigame
---@param gameType string 'planting' | 'watering' | 'harvesting'
---@return boolean success
function StartGrowMinigame(gameType)
    if not Config.GrowMinigame or not Config.GrowMinigame.enabled then
        return true -- Skip if disabled
    end

    local settings = Config.GrowMinigame[gameType] or Config.GrowMinigame.planting

    growGamePromise = promise.new()
    growGameActive = true

    SendNUIMessage({
        action = 'startGrowGame',
        barSpeed = settings.barSpeed or 2.0,
        greenZoneSize = settings.greenZoneSize or 0.2,
        rounds = settings.rounds or 2,
    })
    SetNuiFocus(true, true)

    local result = Citizen.Await(growGamePromise)
    growGamePromise = nil
    growGameActive = false
    return result
end

RegisterNUICallback('growGameResult', function(data, cb)
    SetNuiFocus(false, false)
    if growGamePromise then
        growGamePromise:resolve(data.success)
    end
    cb('ok')
end)

exports('StartGrowMinigame', StartGrowMinigame)

-- ============================================================================
-- HARVEST MINIGAME: Pick the Buds
-- Glowing buds appear on a plant — click them to harvest before time runs out
-- ============================================================================

local harvestGamePromise = nil

---Start the harvest minigame
---@param budCount number How many buds to pick (default 5)
---@param timeLimit number Seconds to pick them all (default 12)
---@return boolean success
function StartHarvestMinigame(budCount, timeLimit)
    harvestGamePromise = promise.new()

    SendNUIMessage({
        action = 'startHarvestGame',
        budCount = budCount or 5,
        timeLimit = timeLimit or 12,
    })
    SetNuiFocus(true, true)

    local result = Citizen.Await(harvestGamePromise)
    harvestGamePromise = nil
    return result
end

RegisterNUICallback('harvestGameResult', function(data, cb)
    SetNuiFocus(false, false)
    if harvestGamePromise then
        harvestGamePromise:resolve(data.success)
    end
    cb('ok')
end)

exports('StartHarvestMinigame', StartHarvestMinigame)
