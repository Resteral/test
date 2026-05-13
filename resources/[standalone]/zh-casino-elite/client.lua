local casinoTables = {
    `vw_prop_casino_blckjack_01`, `vw_prop_casino_roulette_01`, `vw_prop_casino_3_deck_poker_01`
}

exports.ox_target:addModel(casinoTables, {
    {
        label = "Join High-Stakes Game",
        icon = "fas fa-coins",
        onSelect = function()
            OpenHighStakesMenu()
        end
    }
})

function OpenHighStakesMenu()
    lib.registerContext({
        id = 'casino_vip',
        title = 'RANSOM_HIGH_STAKES',
        options = {
            {
                title = 'VIP Blackjack',
                description = 'Min Bet: $50,000 | Max: $1,000,000',
                icon = 'fas fa-cards',
                onSelect = function()
                    JoinGame('blackjack', 50000)
                end
            },
            {
                title = 'Elite Poker',
                description = 'Min Buy-in: $100,000',
                icon = 'fas fa-spade',
                onSelect = function()
                    JoinGame('poker', 100000)
                end
            },
            {
                title = 'Ransom Roulette',
                description = 'High-Speed Stakes | Max Bet: $500,000',
                icon = 'fas fa-circle-notch',
                onSelect = function()
                    JoinGame('roulette', 10000)
                end
            }
        }
    })
    lib.showContext('casino_vip')
end

function JoinGame(type, minBet)
    -- In a full implementation, we would check chips and seat the player
    lib.notify({title = 'VIP Entrance', description = 'Welcome to the High Stakes. Minimum bet is $' .. minBet, type = 'inform'})
end
