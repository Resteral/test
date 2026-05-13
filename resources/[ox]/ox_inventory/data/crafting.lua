return {
	{
        name = 'debug_crafting',
		items = {
			{
				name = 'lockpick',
				ingredients = {
					scrapmetal = 5,
					WEAPON_HAMMER = 0.05
				},
				duration = 5000,
				count = 2,
			},
		},
		points = {
			vec3(-1147.083008, -2002.662109, 13.180260),
			vec3(-345.374969, -130.687088, 39.009613)
		},
		zones = {
			{
				coords = vec3(-1146.2, -2002.05, 13.2),
				size = vec3(3.8, 1.05, 0.15),
				distance = 1.5,
				rotation = 315.0,
			},
			{
				coords = vec3(-346.1, -130.45, 39.0),
				size = vec3(3.8, 1.05, 0.15),
				distance = 1.5,
				rotation = 70.0,
			},
		},
		blip = { id = 566, colour = 31, scale = 0.8 },
	},
    {
        name = 'HomeWorkbench',
        label = 'Home Workbench',
        items = {
            {
                name = 'lockpick',
                ingredients = {
                    metal_scrap = 10,
                },
                duration = 7000,
                count = 1,
            },
            {
                name = 'thermite',
                ingredients = {
                    metal_scrap = 20,
                    aluminum = 5,
                },
                duration = 15000,
                count = 1,
            },
            {
                name = 'hacking_laptop',
                ingredients = {
                    electronic_scrap = 50,
                    plastic_scrap = 10,
                },
                duration = 30000,
                count = 1,
            },
            {
                name = 'signal_jammer',
                ingredients = {
                    electronic_scrap = 25,
                    rubber = 5,
                },
                duration = 20000,
                count = 1,
            },
            {
                name = 'drill_standard',
                ingredients = {
                    steel = 10,
                    metal_scrap = 30,
                },
                duration = 25000,
                count = 1,
            },
            {
                name = 'laptop_fleeca',
                ingredients = {
                    hacking_laptop = 1,
                    usb_fleeca = 1,
                },
                duration = 10000,
                count = 1,
            },
            {
                name = 'laptop_pacific',
                ingredients = {
                    hacking_laptop = 1,
                    usb_pacific = 1,
                },
                duration = 15000,
                count = 1,
            },
            {
                name = 'laptop_vault',
                ingredients = {
                    hacking_laptop = 1,
                    usb_vault = 1,
                },
                duration = 20000,
                count = 1,
            },
            {
                name = 'steel_refined',
                ingredients = {
                    metal_scrap = 20,
                },
                duration = 5000,
                count = 1,
            },
            {
                name = 'weapon_pistol',
                ingredients = {
                    weapon_frame = 1,
                    weapon_barrel = 1,
                    weapon_trigger = 1,
                    steel_refined = 5,
                },
                duration = 30000,
                count = 1,
            },
            {
                name = 'weapon_smg',
                ingredients = {
                    weapon_frame = 1,
                    weapon_barrel = 2,
                    weapon_trigger = 1,
                    steel_refined = 15,
                },
                duration = 60000,
                count = 1,
            },
            {
                name = 'weapon_smg',
                ingredients = {
                    weapon_frame = 1,
                    weapon_barrel = 2,
                    weapon_trigger = 1,
                    steel_refined = 15,
                },
                duration = 60000,
                count = 1,
            },
        },
    },
}

-- Global Crafting Modifier Logic
AddEventHandler('ox_inventory:startCrafting', function(data)
    local src = data.source
    local multiplier = 1.0
    local speedBonus = 1.0

    if exports.ox_inventory:Search(src, 'count', 'crafting_gloves_t3') > 0 then
        multiplier = 1.3
        speedBonus = 0.7
    elseif exports.ox_inventory:Search(src, 'count', 'crafting_gloves_t2') > 0 then
        multiplier = 1.15
        speedBonus = 0.85
    elseif exports.ox_inventory:Search(src, 'count', 'crafting_gloves_t1') > 0 then
        multiplier = 1.05
    end

    data.duration = data.duration * speedBonus
    -- Quality/Metadata handling for guns
    if data.item:sub(1, 7) == 'weapon_' then
        data.metadata = data.metadata or {}
        data.metadata.quality = math.random(50, 100) * multiplier
        data.metadata.damage_bonus = math.floor((data.metadata.quality - 100) / 2)
        if data.metadata.damage_bonus < 0 then data.metadata.damage_bonus = 0 end
    end
end)
