-- ============================================
-- CREW / GANG SYSTEM - Server
-- Create, manage, rank, stash
-- ============================================
local inv = 'custom-inventory'
local Crews = {}
local PlayerCrews = {} -- [source] = crewId
local CrewIdCounter = 0

local savePath = GetResourcePath(GetCurrentResourceName()) .. '/saves/'

-- ============================================
-- HELPERS
-- ============================================
local function GetIdentifier(source)
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if string.find(id, "license:") then return id end
    end
    return "unknown_" .. tostring(source)
end

local function GetRankDef(rankId)
    for _, r in ipairs(CC.Config.Crew.Ranks) do
        if r.id == rankId then return r end
    end
    return CC.Config.Crew.Ranks[#CC.Config.Crew.Ranks] -- default to lowest
end

local function GetMemberRank(crew, identifier)
    for _, m in ipairs(crew.members) do
        if m.identifier == identifier then return m.rank end
    end
    return nil
end

local function CalcCrewLevel(crew)
    local totalXP = 0
    for _, m in ipairs(crew.members) do
        totalXP = totalXP + (m.xpContributed or 0)
    end
    crew.totalXP = totalXP
    crew.level = math.min(math.floor(totalXP / CC.Config.Crew.XPPerLevel) + 1, CC.Config.Crew.MaxCrewLevel)
end

-- ============================================
-- SAVE / LOAD CREWS
-- ============================================
local function SaveAllCrews()
    os.execute('mkdir "' .. savePath .. '" 2>nul')
    local file = io.open(savePath .. 'crews.json', 'w')
    if file then
        file:write(json.encode(Crews))
        file:close()
    end
end

local function LoadCrews()
    local file = io.open(savePath .. 'crews.json', 'r')
    if not file then return end
    local content = file:read('*a')
    file:close()
    local ok, data = pcall(json.decode, content)
    if ok and data then
        Crews = data
        -- Find max ID
        for id, _ in pairs(Crews) do
            local num = tonumber(id:match('%d+'))
            if num and num > CrewIdCounter then
                CrewIdCounter = num
            end
        end
    end
end

LoadCrews()

-- ============================================
-- CREATE CREW
-- ============================================
RegisterNetEvent('cc:server:createCrew', function(name, tag)
    local source = source
    local identifier = GetIdentifier(source)

    -- Validate
    if not name or #name < 3 or #name > CC.Config.Crew.MaxNameLength then
        TriggerClientEvent('cc:client:crewResult', source, false, 'Name must be 3-' .. CC.Config.Crew.MaxNameLength .. ' characters')
        return
    end

    if not tag or #tag < 2 or #tag > CC.Config.Crew.MaxTagLength then
        TriggerClientEvent('cc:client:crewResult', source, false, 'Tag must be 2-' .. CC.Config.Crew.MaxTagLength .. ' characters')
        return
    end

    -- Check if already in a crew
    if PlayerCrews[source] then
        TriggerClientEvent('cc:client:crewResult', source, false, 'You are already in a crew')
        return
    end

    -- Check cost
    if not exports[inv]:HasItem(source, 'cash', CC.Config.Crew.CreateCost) then
        TriggerClientEvent('cc:client:crewResult', source, false, 'You need $' .. CC.Config.Crew.CreateCost)
        return
    end

    -- Check name not taken
    for _, crew in pairs(Crews) do
        if crew.name:lower() == name:lower() or crew.tag:lower() == tag:lower() then
            TriggerClientEvent('cc:client:crewResult', source, false, 'Name or tag already taken')
            return
        end
    end

    exports[inv]:RemoveItem(source, 'cash', CC.Config.Crew.CreateCost)

    CrewIdCounter = CrewIdCounter + 1
    local crewId = 'crew_' .. CrewIdCounter

    Crews[crewId] = {
        id = crewId,
        name = name,
        tag = tag:upper(),
        leader = identifier,
        members = {
            {
                identifier = identifier,
                name = GetPlayerName(source),
                rank = 'boss',
                joinedAt = os.time(),
                xpContributed = 0,
            }
        },
        level = 1,
        totalXP = 0,
        createdAt = os.time(),
        stash = {},
    }

    PlayerCrews[source] = crewId
    SaveAllCrews()

    TriggerClientEvent('cc:client:crewResult', source, true, 'Crew "' .. name .. '" created!')
    TriggerClientEvent('cc:client:syncCrew', source, Crews[crewId])
end)

-- ============================================
-- INVITE PLAYER
-- ============================================
RegisterNetEvent('cc:server:invitePlayer', function(targetId)
    local source = source
    local crewId = PlayerCrews[source]
    if not crewId or not Crews[crewId] then return end

    local crew = Crews[crewId]
    local identifier = GetIdentifier(source)
    local rank = GetMemberRank(crew, identifier)
    local rankDef = GetRankDef(rank)

    if not rankDef.canInvite then
        TriggerClientEvent('cc:client:crewResult', source, false, 'You cannot invite members')
        return
    end

    if #crew.members >= CC.Config.Crew.MaxMembers then
        TriggerClientEvent('cc:client:crewResult', source, false, 'Crew is full')
        return
    end

    targetId = tonumber(targetId)
    if not targetId or GetPlayerPing(targetId) <= 0 then return end

    TriggerClientEvent('cc:client:crewInvite', targetId, crewId, crew.name, GetPlayerName(source))
end)

-- ============================================
-- ACCEPT INVITE
-- ============================================
RegisterNetEvent('cc:server:acceptInvite', function(crewId)
    local source = source
    local crew = Crews[crewId]
    if not crew then return end

    if PlayerCrews[source] then
        TriggerClientEvent('cc:client:crewResult', source, false, 'Leave your current crew first')
        return
    end

    local identifier = GetIdentifier(source)
    table.insert(crew.members, {
        identifier = identifier,
        name = GetPlayerName(source),
        rank = 'soldier',
        joinedAt = os.time(),
        xpContributed = 0,
    })

    PlayerCrews[source] = crewId
    SaveAllCrews()

    TriggerClientEvent('cc:client:crewResult', source, true, 'Joined "' .. crew.name .. '"!')
    TriggerClientEvent('cc:client:syncCrew', source, crew)
end)

-- ============================================
-- LEAVE CREW
-- ============================================
RegisterNetEvent('cc:server:leaveCrew', function()
    local source = source
    local crewId = PlayerCrews[source]
    if not crewId or not Crews[crewId] then return end

    local crew = Crews[crewId]
    local identifier = GetIdentifier(source)

    -- Remove member
    for i, m in ipairs(crew.members) do
        if m.identifier == identifier then
            table.remove(crew.members, i)
            break
        end
    end

    PlayerCrews[source] = nil

    -- If no members left, delete crew
    if #crew.members == 0 then
        Crews[crewId] = nil
    else
        -- If leader left, promote next highest
        if crew.leader == identifier then
            crew.leader = crew.members[1].identifier
            crew.members[1].rank = 'boss'
        end
    end

    SaveAllCrews()
    TriggerClientEvent('cc:client:crewResult', source, true, 'Left the crew')
    TriggerClientEvent('cc:client:syncCrew', source, nil)
end)

-- ============================================
-- PROMOTE / DEMOTE
-- ============================================
RegisterNetEvent('cc:server:setRank', function(targetIdentifier, newRank)
    local source = source
    local crewId = PlayerCrews[source]
    if not crewId or not Crews[crewId] then return end

    local crew = Crews[crewId]
    local myId = GetIdentifier(source)
    local myRank = GetRankDef(GetMemberRank(crew, myId))

    if not myRank.canPromote then
        TriggerClientEvent('cc:client:crewResult', source, false, 'No permission')
        return
    end

    for _, m in ipairs(crew.members) do
        if m.identifier == targetIdentifier then
            m.rank = newRank
            break
        end
    end

    SaveAllCrews()
    TriggerClientEvent('cc:client:syncCrew', source, crew)
end)

-- ============================================
-- REQUEST CREW DATA
-- ============================================
RegisterNetEvent('cc:server:requestCrew', function()
    local source = source
    local identifier = GetIdentifier(source)

    -- Find player's crew
    for crewId, crew in pairs(Crews) do
        for _, m in ipairs(crew.members) do
            if m.identifier == identifier then
                PlayerCrews[source] = crewId
                TriggerClientEvent('cc:client:syncCrew', source, crew)
                return
            end
        end
    end

    TriggerClientEvent('cc:client:syncCrew', source, nil)
end)

-- Auto-save
CreateThread(function()
    while true do
        Wait(120000)
        SaveAllCrews()
    end
end)

print("[^2Crew-Craft^0] Crew system loaded")
