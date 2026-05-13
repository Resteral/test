local dealerCoords = vector4(897.6, -2385.4, 30.0, 350.0)
local dealerPed = nil
local questStep = 0

CreateThread(function()
    -- Spawn Black Market Dealer
    local model = `g_m_m_chigoon_01`
    lib.requestModel(model)
    dealerPed = CreatePed(0, model, dealerCoords.x, dealerCoords.y, dealerCoords.z, dealerCoords.w, false, false)
    SetEntityInvincible(dealerPed, true)
    FreezeEntityPosition(dealerPed, true)
    SetBlockingOfNonTemporaryEvents(dealerPed, true)

    exports.ox_target:addLocalEntity(dealerPed, {
        {
            name = 'blackmarket_shop',
            icon = 'fas fa-flask',
            label = 'Buy Chemicals',
            onSelect = function()
                OpenDealerShop()
            end
        },
        {
            name = 'alchemist_quest',
            icon = 'fas fa-scroll',
            label = 'Talk About Work',
            onSelect = function()
                TalkQuest()
            end
        },
        {
            name = 'mix_chemicals',
            icon = 'fas fa-vial',
            label = 'Mix Chemicals',
            onSelect = function()
                StartMixing()
            end
        }
    })
end)

function OpenDealerShop()
    local shop = {
        id = 'blackmarket_dealer',
        name = 'The Alchemist',
        inventory = {
            { name = 'precursor_a', price = 2000 },
            { name = 'precursor_b', price = 1500 },
            { name = 'empty_baggy', price = 100 }
        }
    }
    TriggerServerEvent('zh-turfs:server:openDealerShop')
end

function TalkQuest()
    if questStep == 0 then
        local alert = lib.alertDialog({
            header = 'The Alchemist',
            content = 'My concoctions are missing... stability. I hear you have hands that don\'t shake. Bring me 5 batches of Pure Meth to prove your worth, and I will share my trade secrets.',
            centered = true,
            cancel = true
        })
        if alert == 'confirm' then
            questStep = 1
            lib.notify({ title = 'Quest Started', description = 'Deliver 5 Pure Meth to the Alchemist.', type = 'inform' })
        end
    elseif questStep == 1 then
        local count = exports.ox_inventory:Search('count', 'pure_meth')
        if count >= 5 then
            TriggerServerEvent('zh-turfs:server:completeAlchemistQuest')
            questStep = 2
            lib.notify({ title = 'Quest Complete', description = 'You have unlocked the Premium Chemical Store.', type = 'success' })
        else
            lib.notify({ title = 'The Alchemist', description = 'You only have '..count..'/5 batches. Come back when you have them all.', type = 'warning' })
        end
    end
end

function StartMixing()
    -- Check items via export
    local countA = exports.ox_inventory:Search('count', 'precursor_a')
    local countB = exports.ox_inventory:Search('count', 'precursor_b')

    if countA > 0 and countB > 0 then
        if lib.progressBar({
            duration = 10000,
            label = 'Mixing Chemicals...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true },
            anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@cooking@', clip = 'look_around_v1_cooker' }
        }) then
            local success = lib.skillCheck({'medium', 'hard'}, {'1', '2', '3', '4'})
            if success then
                TriggerServerEvent('zh-turfs:server:mixSuccess')
            else
                lib.notify({ title = 'Explosion!', description = 'The mixture was unstable. You lost the materials.', type = 'error' })
                TriggerServerEvent('zh-turfs:server:mixFail')
            end
        end
    else
        lib.notify({ title = 'Missing Items', description = 'You need Precursor A and Solvent B to mix.', type = 'error' })
    end
end
