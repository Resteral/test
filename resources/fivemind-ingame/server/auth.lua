local Sessions = {} -- source -> { token, username, permissions, isOwner, expiresAt }

function AuthenticatePlayer(source, cb)
    if Config.AgentToken == "" then
        print("[FiveMind] ERROR: fivemind_agent_token convar not set in server.cfg")
        cb(false, "Agent token not configured. Add 'set fivemind_agent_token' to server.cfg")
        return
    end

    local identifiers = {}
    for i = 0, GetNumPlayerIdentifiers(source) - 1 do
        identifiers[#identifiers + 1] = GetPlayerIdentifier(source, i)
    end

    local playerName = GetPlayerName(source) or "Unknown"
    local url = Config.FiveMindUrl .. "/api/ingame/auth"
    local body = json.encode({
        agent_token = Config.AgentToken,
        identifiers = identifiers,
        player_name = playerName
    })

    print("[FiveMind] Authenticating " .. playerName .. " via " .. url)

    PerformHttpRequest(url, function(code, data, headers)
        if code ~= 200 then
            print("[FiveMind] Auth failed: HTTP " .. tostring(code) .. " - " .. tostring(data))
            cb(false, "Auth request failed (HTTP " .. tostring(code) .. ")")
            return
        end
        local result = json.decode(data)
        if not result or not result.ok then
            print("[FiveMind] Auth denied: " .. tostring(result and result.error or "unknown"))
            cb(false, result and result.error or "Auth failed")
            return
        end
        print("[FiveMind] Auth OK: " .. tostring(result.username))
        Sessions[source] = {
            token = result.session_token,
            username = result.username,
            avatar = result.avatar,
            permissions = result.permissions,
            isOwner = result.is_owner,
            expiresAt = os.time() + 14400 -- 4 hours
        }
        cb(true, result)
    end, "POST", body, { ["Content-Type"] = "application/json" })
end

function GetSession(source)
    local s = Sessions[source]
    if s and s.expiresAt > os.time() then return s end
    Sessions[source] = nil
    return nil
end

function IsAuthed(source)
    return GetSession(source) ~= nil
end

-- Clean up on player drop
AddEventHandler('playerDropped', function()
    Sessions[source] = nil
end)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        Sessions = {}
    end
end)
