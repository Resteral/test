-- ZH Admin Nexus: Blood Money & Ransom Drug Laundering System

-- ============================================================================
-- ROBBERY: Mark seized cash as Blood Money
-- Triggered when player robs another player (use from your robbery script)
-- ============================================================================
RegisterNetEvent('zh-nexus:server:markBloodMoney', function(amount, victimName)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Remove clean cash, replace with blood_money items (1 item = $1)
    local hasCash = player.PlayerData.money['cash'] or 0
    local robAmount = math.min(amount, hasCash)

    if robAmount <= 0 then
        exports.qbx_core:Notify(src, "Nothing to seize.", "error")
        return
    end

    -- Remove their existing cash
    player.Functions.RemoveMoney('cash', robAmount, "Robbery proceeds seized")

    -- Give blood_money items (bundle into stacks of 1000 max)
    local fullStacks = math.floor(robAmount / 1000)
    local remainder = robAmount % 1000

    for i = 1, fullStacks do
        exports.ox_inventory:AddItem(src, 'blood_money', 1000, {
            amount = 1000,
            source = victimName or 'Unknown',
            timestamp = os.time()
        })
    end
    if remainder > 0 then
        exports.ox_inventory:AddItem(src, 'blood_money', remainder, {
            amount = remainder,
            source = victimName or 'Unknown',
            timestamp = os.time()
        })
    end

    exports.qbx_core:Notify(src, string.format("$%d marked as Blood Money. Laundering required.", robAmount), "error")
    exports['zh-oasis-hub']:AddXP(src, 200, 'Robbery Proceeds')
end)

-- ============================================================================
-- RANSOM DRUG SALE: Must be concealed inside blood money
-- ============================================================================

local RANSOM_PRICE_PER_UNIT = 5000    -- $5k per unit street value
local BLOOD_MONEY_RATIO = 3           -- Need $3 blood money per $1 of ransom drug value
-- This means selling 1 ransom ($5k) costs 15,000 blood money to conceal

RegisterNetEvent('zh-nexus:server:sellRansomDrug', function(quantity)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Validate ransom stock
    local ransomCount = exports.ox_inventory:GetItemCount(src, 'ransom_drug')
    if ransomCount < quantity then
        exports.qbx_core:Notify(src, string.format("Insufficient Ransom stock. Have: %d, Need: %d.", ransomCount, quantity), "error")
        return
    end

    -- Calculate blood money required to conceal the transaction
    local drugValue = quantity * RANSOM_PRICE_PER_UNIT
    local bloodRequired = drugValue * BLOOD_MONEY_RATIO
    local bloodCount = exports.ox_inventory:GetItemCount(src, 'blood_money')

    if bloodCount < bloodRequired then
        exports.qbx_core:Notify(src, string.format(
            "Insufficient Blood Money to conceal deal. Need $%d blood money to cover $%d drug value. You have $%d.",
            bloodRequired, drugValue, bloodCount
        ), "error")
        return
    end

    -- Consume both: ransom drugs + blood money
    exports.ox_inventory:RemoveItem(src, 'ransom_drug', quantity)
    exports.ox_inventory:RemoveItem(src, 'blood_money', bloodRequired)

    -- Pay out in black_money (not clean cash — still dirty, just no longer traceable)
    local payout = math.floor(drugValue * 0.7) -- 30% cut for the laundering risk
    player.Functions.AddMoney('black_money', payout, "Ransom Drug Sale (Concealed)")

    -- Bump blackmarket rep
    local currentRep = player.PlayerData.metadata['blackmarket_rep'] or 0
    player.Functions.SetMetaData('blackmarket_rep', currentRep + (quantity * 10))

    exports.qbx_core:Notify(src, string.format(
        "Deal concealed. $%d in black funds transferred. Rep +%d.",
        payout, quantity * 10
    ), "success")

    exports['zh-oasis-hub']:AddXP(src, quantity * 150, 'Ransom Drug Concealed Sale')
end)

-- ============================================================================
-- LAUNDER BLOOD MONEY (partial clean) via front businesses
-- Blood money → 50% clean cash (high risk, police alert chance)
-- ============================================================================

RegisterNetEvent('zh-nexus:server:launderBloodMoney', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local bloodCount = exports.ox_inventory:GetItemCount(src, 'blood_money')
    local tolaunder = math.min(amount, bloodCount)

    if tolaunder <= 0 then
        exports.qbx_core:Notify(src, "No blood money to launder.", "error")
        return
    end

    -- 15% chance of flagging a police alert
    if math.random(1, 100) <= 15 then
        exports.qbx_core:Notify(src, "Transaction flagged! FIB has been notified of suspicious activity.", "error")
        TriggerClientEvent('zh-nexus:client:policeAlert', src, 'money_laundering')
        return
    end

    exports.ox_inventory:RemoveItem(src, 'blood_money', tolaunder)
    local cleaned = math.floor(tolaunder * 0.50) -- 50 cents on the dollar
    player.Functions.AddMoney('bank', cleaned, "Money Laundering (Front Business)")

    exports.qbx_core:Notify(src, string.format("$%d laundered → $%d clean (50%% rate).", tolaunder, cleaned), "success")
    exports['zh-oasis-hub']:AddXP(src, math.floor(tolaunder / 100), 'Money Laundered')
end)
