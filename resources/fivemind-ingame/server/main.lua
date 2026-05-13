-- Console buffer
local consoleBuffer = {}
local MAX_CONSOLE = 200

-- Capture prints
local _print = print
print = function(...)
    _print(...)
    local msg = table.concat({...}, "\t")
    consoleBuffer[#consoleBuffer + 1] = { text = msg, ts = os.time() }
    if #consoleBuffer > MAX_CONSOLE then table.remove(consoleBuffer, 1) end
end

-- Auth request from client
RegisterNetEvent('fivemind:requestAuth')
AddEventHandler('fivemind:requestAuth', function()
    local src = source
    local existing = GetSession(src)
    if existing then
        TriggerClientEvent('fivemind:authResult', src, true, {
            username = existing.username,
            avatar = existing.avatar,
            permissions = existing.permissions,
            is_owner = existing.isOwner
        })
        return
    end
    AuthenticatePlayer(src, function(ok, data)
        TriggerClientEvent('fivemind:authResult', src, ok, data)
    end)
end)

-- Dashboard
RegisterNetEvent('fivemind:getDashboard')
AddEventHandler('fivemind:getDashboard', function()
    local src = source
    if not IsAuthed(src) then return end
    local players = #GetPlayers()
    local resources = GetNumResources()
    local hostname = GetConvar("sv_hostname", "Unknown")
    local maxClients = GetConvarInt("sv_maxclients", 32)
    TriggerClientEvent('fivemind:dashboardData', src, {
        players = players,
        resources = resources,
        hostname = hostname,
        max_clients = maxClients
    })
end)

-- Players
RegisterNetEvent('fivemind:getPlayers')
AddEventHandler('fivemind:getPlayers', function()
    local src = source
    if not IsAuthed(src) then return end
    local result = {}
    for _, id in ipairs(GetPlayers()) do
        local pid = tonumber(id)
        result[#result + 1] = {
            id = pid,
            name = GetPlayerName(id) or "Unknown",
            ping = GetPlayerPing(id)
        }
    end
    TriggerClientEvent('fivemind:playersData', src, result)
end)

-- Kick player
RegisterNetEvent('fivemind:kickPlayer')
AddEventHandler('fivemind:kickPlayer', function(targetId, reason)
    local src = source
    if not IsAuthed(src) then return end
    local session = GetSession(src)
    if session.permissions and session.permissions.server_control == false then return end
    DropPlayer(targetId, reason or "Kicked by FiveMind")
    TriggerClientEvent('fivemind:actionResult', src, { ok = true, message = "Player kicked" })
end)

-- Resources
RegisterNetEvent('fivemind:getResources')
AddEventHandler('fivemind:getResources', function()
    local src = source
    if not IsAuthed(src) then return end
    local result = {}
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name then
            result[#result + 1] = {
                name = name,
                state = GetResourceState(name),
                author = GetResourceMetadata(name, "author", 0) or "",
                version = GetResourceMetadata(name, "version", 0) or ""
            }
        end
    end
    TriggerClientEvent('fivemind:resourcesData', src, result)
end)

-- Resource control
RegisterNetEvent('fivemind:resourceAction')
AddEventHandler('fivemind:resourceAction', function(action, resourceName)
    local src = source
    if not IsAuthed(src) then return end
    local session = GetSession(src)
    if session.permissions and session.permissions.server_control == false then return end
    if action == "ensure" then
        ExecuteCommand("ensure " .. resourceName)
    elseif action == "stop" then
        ExecuteCommand("stop " .. resourceName)
    elseif action == "restart" then
        ExecuteCommand("restart " .. resourceName)
    elseif action == "refresh" then
        ExecuteCommand("refresh")
    end
    TriggerClientEvent('fivemind:actionResult', src, { ok = true, message = action .. " " .. (resourceName or "") })
end)

-- Send command
RegisterNetEvent('fivemind:sendCommand')
AddEventHandler('fivemind:sendCommand', function(command)
    local src = source
    if not IsAuthed(src) then return end
    local session = GetSession(src)
    if session.permissions and session.permissions.console == false then return end
    if session.permissions and type(session.permissions.console) == "table" and session.permissions.console.send_commands == false then return end
    ExecuteCommand(command)
    TriggerClientEvent('fivemind:actionResult', src, { ok = true, message = "Executed: " .. command })
end)

-- Console history
RegisterNetEvent('fivemind:getConsole')
AddEventHandler('fivemind:getConsole', function()
    local src = source
    if not IsAuthed(src) then return end
    TriggerClientEvent('fivemind:consoleData', src, consoleBuffer)
end)

-- AI message
RegisterNetEvent('fivemind:aiMessage')
AddEventHandler('fivemind:aiMessage', function(message, gameContext)
    local src = source
    if not IsAuthed(src) then return end
    local session = GetSession(src)
    if not session then return end

    local url = Config.FiveMindUrl .. "/api/ingame/ai/message"
    local body = json.encode({
        message = message,
        game_context = gameContext
    })

    PerformHttpRequest(url, function(code, data)
        if code ~= 200 then
            TriggerClientEvent('fivemind:aiResponse', src, { ok = false, error = "AI request failed" })
            return
        end
        local result = json.decode(data)
        TriggerClientEvent('fivemind:aiResponse', src, result or { ok = false, error = "Invalid response" })
    end, "POST", body, {
        ["Content-Type"] = "application/json",
        ["Authorization"] = "Bearer " .. session.token
    })
end)

print("[FiveMind] In-game panel loaded. Players can open with F7.")
