Config = {}

-- Define the NPC contacts players can interact with
Config.NPCs = {
    ['marcus'] = {
        name = "Marcus 'The Plug' Reed",
        model = "ig_ballasog",
        coords = vector4(112.5, -1970.8, 20.9, 310.5), -- Example coords (Grove St area)
        favoriteDrug = "weed_bag", -- Item name
        favoriteDrugLabel = "Purple Haze",
        faction = "Families",
        description = "Runs the lower southside. Likes loud weed and quiet jobs.",
        dialogue = {
            greeting = "What's good? You holdin' what I like?",
            no_rep = "I don't know you like that yet. Go do some work first.",
            give_task = "Alright, handle this for me. Don't mess it up."
        }
    },
    ['vladimir'] = {
        name = "Vladimir Koslov",
        model = "ig_vlad",
        coords = vector4(894.5, -3205.5, 5.9, 180.0), -- Example coords (Docks)
        favoriteDrug = "cocaine", -- Item name
        favoriteDrugLabel = "Snow",
        faction = "Bratva",
        description = "Controls the shipping routes. Only deals in premium product.",
        dialogue = {
            greeting = "You have business here, or are you just lost?",
            no_rep = "Trust is earned, little friend. You have none.",
            give_task = "Take care of this problem for me. Swiftly."
        }
    }
}

-- Define the tasks players can do to earn Rep & Group Points
Config.Tasks = {
    ['deliver_package'] = {
        label = "Deliver Contraband",
        description = "Drop off a package to a local buyer without attracting police attention.",
        requiredRep = 0, -- Rep needed to start this task
        rewardRep = 10,
        rewardPoints = 5,
        cooldown = 30 -- minutes
    },
    ['intimidate'] = {
        label = "Collect Debt",
        description = "Rough up a local shop owner who owes the faction money.",
        requiredRep = 50,
        rewardRep = 25,
        rewardPoints = 15,
        cooldown = 60
    }
}
