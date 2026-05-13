-- ============================================================================
-- ZH-FISHING: Rod & Equipment System
-- Handles rod tiers, bait selection, and equipment checks
-- ============================================================================

-- Cache the player's current rod info
local currentRod = nil
local currentBait = nil

-- ============================================================================
-- GET PLAYER'S BEST ROD
-- ============================================================================

function GetPlayerRod()
    local rodItems = {}
    for _, rod in pairs(Config.Rods) do
        local count = exports.ox_inventory:Search('count', rod.item)
        if count and count > 0 then
            rodItems[#rodItems + 1] = rod
        end
    end

    -- Sort by tier descending, return best rod
    table.sort(rodItems, function(a, b) return a.tier > b.tier end)

    if #rodItems > 0 then
        return rodItems[1]
    end
    return nil
end

-- ============================================================================
-- GET PLAYER'S BEST BAIT
-- ============================================================================

function GetPlayerBait()
    local baitItems = {}
    for _, bait in pairs(Config.Bait) do
        local count = exports.ox_inventory:Search('count', bait.item)
        if count and count > 0 then
            baitItems[#baitItems + 1] = { config = bait, count = count }
        end
    end

    table.sort(baitItems, function(a, b) return a.config.tierBonus > b.config.tierBonus end)

    if #baitItems > 0 then
        return baitItems[1].config
    end
    return nil
end

-- ============================================================================
-- ROD SELECTION MENU
-- ============================================================================

function OpenRodMenu()
    local rodItems = {}
    for _, rod in pairs(Config.Rods) do
        local count = exports.ox_inventory:Search('count', rod.item)
        if count and count > 0 then
            rodItems[#rodItems + 1] = {
                title = rod.name .. (currentRod and currentRod.id == rod.id and ' ✓' or ''),
                description = rod.description .. '\nTier: ' .. rod.tier .. ' | Max Cast: ' .. rod.maxCastDistance .. 'm',
                onSelect = function()
                    currentRod = rod
                    lib.notify({ description = 'Equipped: ' .. rod.name, type = 'success' })
                    OpenFishingMenu()
                end,
            }
        end
    end

    if #rodItems == 0 then
        lib.notify({ description = 'You don\'t have a fishing rod! Buy one at the Bait & Tackle shop.', type = 'error' })
        return
    end

    lib.registerContext({
        id = 'zh_fishing_rods',
        title = 'Select Fishing Rod',
        menu = 'zh_fishing_main',
        options = rodItems,
    })
    lib.showContext('zh_fishing_rods')
end

-- ============================================================================
-- BAIT SELECTION MENU
-- ============================================================================

function OpenBaitMenu()
    local baitOptions = {}

    -- No bait option
    baitOptions[#baitOptions + 1] = {
        title = 'No Bait' .. (not currentBait and ' ✓' or ''),
        description = 'Fish with no bait. Lower catch rate.',
        onSelect = function()
            currentBait = nil
            lib.notify({ description = 'Fishing without bait', type = 'inform' })
            OpenFishingMenu()
        end,
    }

    for _, bait in pairs(Config.Bait) do
        local count = exports.ox_inventory:Search('count', bait.item)
        baitOptions[#baitOptions + 1] = {
            title = bait.name .. ' (' .. (count or 0) .. 'x)' .. (currentBait and currentBait.id == bait.id and ' ✓' or ''),
            description = 'Tier Bonus: +' .. bait.tierBonus .. ' | Attract: ' .. bait.attractRadius .. 'm',
            disabled = not count or count < 1,
            onSelect = function()
                currentBait = bait
                lib.notify({ description = 'Bait selected: ' .. bait.name, type = 'success' })
                OpenFishingMenu()
            end,
        }
    end

    lib.registerContext({
        id = 'zh_fishing_bait',
        title = 'Select Bait',
        menu = 'zh_fishing_main',
        options = baitOptions,
    })
    lib.showContext('zh_fishing_bait')
end

-- ============================================================================
-- ROD STATS DISPLAY
-- ============================================================================

function GetRodStats()
    local rod = currentRod or GetPlayerRod()
    local bait = currentBait

    return {
        rod = rod,
        bait = bait,
        maxCast = rod and rod.maxCastDistance or 0,
        maxTier = rod and rod.maxFishTier or 0,
        reelSpeed = rod and rod.reelSpeed or 0,
        lineStrength = rod and rod.lineStrength or 0,
        baitBonus = bait and bait.tierBonus or 0,
    }
end

-- Expose globals
_G.GetPlayerRod = GetPlayerRod
_G.GetPlayerBait = GetPlayerBait
_G.GetRodStats = GetRodStats
_G.currentRod = currentRod
_G.currentBait = currentBait
