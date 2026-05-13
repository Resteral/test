RegisterNetEvent('zh-clothing:client:openShop', function()
    local shopMenu = {
        id = 'clothing_shop',
        title = 'Oasis Stylist Consultation',
        options = {
            {
                title = 'Standard Streetwear',
                description = 'Price: $500 per session.',
                icon = 'fas fa-shirt',
                onSelect = function()
                    OpenStylist(500)
                end
            },
            {
                title = 'Syndicate Designer',
                description = 'Price: $5,000 per session.',
                icon = 'fas fa-user-tie',
                onSelect = function()
                    OpenStylist(5000)
                end
            },
            {
                title = 'Oasis Luxury Couture',
                description = 'Price: $25,000 per session.',
                icon = 'fas fa-crown',
                onSelect = function()
                    OpenStylist(25000)
                end
            }
        }
    }

    lib.registerContext(shopMenu)
    lib.showContext('clothing_shop')
end)

function OpenStylist(price)
    -- In a real system, we'd check money first
    TriggerEvent('illenium-appearance:client:openAppearanceMenu')
    lib.notify({title = 'Stylist Session', description = 'You will be charged $' .. price .. ' upon completion.', type = 'inform'})
end
