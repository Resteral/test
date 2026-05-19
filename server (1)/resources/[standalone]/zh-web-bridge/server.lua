local supabaseUrl = "https://gtzvwtjiazqphlhdiuz.supabase.co"
local supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd0enZ3dGppYXp6cXBobGhkaXV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg4ODg4NjksImV4cCI6MjA5NDQ2NDg2OX0.1Zo-j8ZNHze63AdvF3M5q6s78aziQi5r2u2tYC-P4tY" -- Use service role for server-side if possible

local function SupabaseRequest(method, endpoint, data, callback)
    PerformHttpRequest(supabaseUrl .. "/rest/v1/" .. endpoint, function(errorCode, resultData, headers)
        if callback then
            callback(errorCode, resultData, headers)
        end
    end, method, json.encode(data), {
        ["Content-Type"] = "application/json",
        ["apikey"] = supabaseKey,
        ["Authorization"] = "Bearer " .. supabaseKey,
        ["Prefer"] = "return=representation"
    })
end

-- Sync Heist Status
RegisterNetEvent('zh-web-bridge:syncHeist', function(heistType, leader, status)
    local payload = {
        heist_type = heistType,
        leader = leader,
        status = status,
        planned_at = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }
    
    SupabaseRequest("POST", "heists", payload, function(code, res)
        if code == 201 or code == 200 then
            print("[zh-web-bridge] Heist synced to web dashboard: " .. heistType)
        else
            print("[zh-web-bridge] Failed to sync heist: " .. tostring(code))
        end
    end)
end)

-- Sync Puzzle Progress
RegisterNetEvent('zh-web-bridge:updatePuzzle', function(puzzleName, stage, stability)
    local payload = {
        puzzle_name = puzzleName,
        current_stage = stage,
        stability = stability,
        last_update = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }
    
    -- Using PATCH to update based on puzzle_name
    SupabaseRequest("PATCH", "puzzles?puzzle_name=eq." .. puzzleName, payload, function(code, res)
        if code == 204 or code == 200 then
            print("[zh-web-bridge] Puzzle progress updated: " .. puzzleName)
        else
            print("[zh-web-bridge] Failed to update puzzle: " .. tostring(code))
        end
    end)
end)

-- Heartbeat for Server Status
Citizen.CreateThread(function()
    while true do
        local playerCount = #GetPlayers()
        local payload = {
            players_online = playerCount,
            last_heartbeat = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
        
        SupabaseRequest("PATCH", "server_status?id=eq.1", payload)
        Citizen.Wait(60000) -- Update every minute
    end
end)

-- Disable CCTV Feed
RegisterNetEvent('zh-web-bridge:disableCCTV', function(propertyId)
    local payload = {
        status = "disabled",
        telemetry = { ["SYSTEM"] = "OFFLINE", ["ERROR"] = "CONNECTION LOST" }
    }
    
    -- In production, propertyId would match the cctv_feeds id or property_name
    SupabaseRequest("PATCH", "cctv_feeds?id=eq." .. propertyId, payload, function(code, res)
        if code == 204 or code == 200 then
            print("[zh-web-bridge] CCTV Signal Lost: " .. propertyId)
        end
    end)
end)

-- Issue Gang Warrant & Bounty
RegisterNetEvent('zh-web-bridge:issueWarrant', function(gangName, reason, location, bountyAmount)
    -- This assumes an 'underground_warrants' table or similar exists
    local payload = {
        target = gangName,
        reason = reason,
        location = location,
        bounty = bountyAmount or 0,
        status = "active"
    }
    -- SupabaseRequest("POST", "underground_warrants", payload)
    print("[zh-web-bridge] GLOBAL WARRANT ISSUED: " .. gangName .. " for " .. reason .. " | BOUNTY: $" .. (bountyAmount or 0))
end)

-- Test Command
RegisterCommand("testbridge", function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "command") then
        local testType = args[1] or "Vangelico"
        TriggerEvent('zh-web-bridge:syncHeist', testType, "Admin_Test", "active")
        print("[zh-web-bridge] Test heist sync sent!")
    end
end, true)

-- Sync server status on player connection/disconnection
local function SyncServerStatusOnEvent(playerName, eventType)
    local players = GetPlayers()
    local playerCount = #players
    
    -- If joining, account for the incoming player
    if eventType == "connecting" then
        playerCount = playerCount + 1
    end

    local maxClients = GetConvar("sv_maxclients", "48")
    local gameBuild = GetConvar("sv_enforceGameBuild", "Unknown")
    local projectName = GetConvar("sv_projectName", GetConvar("sv_hostname", "Unknown"))

    print(string.format("[zh-web-bridge] Player '%s' is %s. Current players: %d/%s | Build: %s | Project: %s", 
        playerName, eventType, playerCount, maxClients, gameBuild, projectName))

    local payload = {
        players_online = playerCount,
        uptime = string.format("Active (Build %s)", gameBuild),
        last_heartbeat = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }

    SupabaseRequest("PATCH", "server_status?id=eq.1", payload, function(code, res)
        if code == 200 or code == 204 then
            print("[zh-web-bridge] Real-time server variables successfully updated on player join/leave.")
        else
            print("[zh-web-bridge] Failed to update server variables: " .. tostring(code))
        end
    end)
end

AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    SyncServerStatusOnEvent(name, "connecting")
end)

AddEventHandler('playerDropped', function(reason)
    local name = GetPlayerName(source) or "Unknown Player"
    SyncServerStatusOnEvent(name, "dropped")
end)

