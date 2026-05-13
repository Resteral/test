Config = {}

Config.Quests = {
    ['scavenger_debt'] = {
        title = "The Scavenger's Debt",
        description = "Collect 20 Metal Scrap from city bins and return them to Pete.",
        stages = 1,
        requirements = {
            { type = 'item', name = 'metal_scrap', amount = 20 }
        },
        rewards = {
            { type = 'money', amount = 1000 },
            { type = 'xp', amount = 500 }
        }
    },
    ['network_breach'] = {
        title = "Network Breach",
        description = "Deliver a Hacking Laptop to the contact at the airport.",
        stages = 1,
        requirements = {
            { type = 'item', name = 'hacking_laptop', amount = 1 }
        },
        rewards = {
            { type = 'item', name = 'encrypted_usb', amount = 1 },
            { type = 'xp', amount = 1000 }
        }
    }
}
