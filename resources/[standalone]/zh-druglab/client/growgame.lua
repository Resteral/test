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
