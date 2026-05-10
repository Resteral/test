-- ============================================================================
-- ZH-DRUGLAB: Client Minigames
-- Custom NUI minigames for the drug system
-- ============================================================================

-- This file provides additional minigame wrappers and the NUI-based
-- safecracker game used during robberies.

-- ============================================================================
-- CHEMICAL MIXING MINIGAME (for meth cooking)
-- A color-matching game where you mix the right chemical ratios
-- ============================================================================

local chemicalMixPromise = nil

---Start the chemical mixing NUI minigame
---@param difficulty string 'easy' | 'medium' | 'hard'
---@return boolean success
function StartChemicalMixGame(difficulty)
    chemicalMixPromise = promise.new()

    SendNUIMessage({
        action = 'startChemicalMix',
        difficulty = difficulty,
    })
    SetNuiFocus(true, true)

    local result = Citizen.Await(chemicalMixPromise)
    chemicalMixPromise = nil
    return result
end

RegisterNUICallback('chemicalMixResult', function(data, cb)
    SetNuiFocus(false, false)
    if chemicalMixPromise then
        chemicalMixPromise:resolve(data.success)
    end
    cb('ok')
end)

-- ============================================================================
-- WIRE CUTTING MINIGAME (for advanced robberies)
-- Cut wires in the correct sequence to disable alarms
-- ============================================================================

local wireCutPromise = nil

---Start the wire cutting NUI minigame
---@param wireCount number Number of wires (3-6)
---@param timeLimit number Time in seconds
---@return boolean success
function StartWireCutGame(wireCount, timeLimit)
    wireCutPromise = promise.new()

    SendNUIMessage({
        action = 'startWireCut',
        wireCount = wireCount or 4,
        timeLimit = timeLimit or 15,
    })
    SetNuiFocus(true, true)

    local result = Citizen.Await(wireCutPromise)
    wireCutPromise = nil
    return result
end

RegisterNUICallback('wireCutResult', function(data, cb)
    SetNuiFocus(false, false)
    if wireCutPromise then
        wireCutPromise:resolve(data.success)
    end
    cb('ok')
end)

-- ============================================================================
-- TEMPERATURE CONTROL MINIGAME (for meth/coke processing)
-- Keep a temperature gauge in the green zone
-- ============================================================================

local tempControlPromise = nil

---Start the temperature control NUI minigame
---@param duration number Duration in seconds
---@param targetTemp number Target temperature (100-300)
---@param tolerance number Tolerance range (+/-)
---@return boolean success
function StartTempControlGame(duration, targetTemp, tolerance)
    tempControlPromise = promise.new()

    SendNUIMessage({
        action = 'startTempControl',
        duration = duration or 10,
        targetTemp = targetTemp or 185,
        tolerance = tolerance or 15,
    })
    SetNuiFocus(true, true)

    local result = Citizen.Await(tempControlPromise)
    tempControlPromise = nil
    return result
end

RegisterNUICallback('tempControlResult', function(data, cb)
    SetNuiFocus(false, false)
    if tempControlPromise then
        tempControlPromise:resolve(data.success)
    end
    cb('ok')
end)

-- ============================================================================
-- EXPORT MINIGAME FUNCTIONS
-- ============================================================================

exports('StartChemicalMixGame', StartChemicalMixGame)
exports('StartWireCutGame', StartWireCutGame)
exports('StartTempControlGame', StartTempControlGame)
