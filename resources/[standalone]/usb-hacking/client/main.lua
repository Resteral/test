local isHacking = false
local hackCallback = null

-- Command for testing (remove or restrict in production)
RegisterCommand('testhack', function()
    StartHackMinigame('number_sequence', 3, function(success)
        if success then
            print("Hack Successful!")
        else
            print("Hack Failed!")
        end
    end)
end)

-- Start the hacking minigame
-- gameType: 'number_sequence', 'color_match', 'path_finder' (future)
-- difficulty: 1 (easy) to 5 (hard)
function StartHackMinigame(gameType, difficulty, cb)
    if isHacking then return end
    
    isHacking = true
    hackCallback = cb
    
    SetNuiFocus(true, true)
    
    SendNUIMessage({
        action = 'startHack',
        gameType = gameType or 'number_sequence',
        difficulty = difficulty or 3
    })
end

exports('StartHackMinigame', StartHackMinigame)

-- NUI Callbacks
RegisterNUICallback('hackResult', function(data, cb)
    isHacking = false
    SetNuiFocus(false, false)
    
    if hackCallback then
        hackCallback(data.success)
        hackCallback = nil
    end
    
    cb('ok')
end)

RegisterNUICallback('close', function(data, cb)
    isHacking = false
    SetNuiFocus(false, false)
    
    if hackCallback then
        hackCallback(false)
        hackCallback = nil
    end
    
    cb('ok')
end)
