return {
    ['testburger'] = {
        label = 'Test Burger',
        weight = 220,
        degrade = 60,
        client = {
            image = 'burger_chicken.png',
            status = { hunger = 200000 },
            anim = 'eating',
            prop = 'burger',
            usetime = 2500,
            export = 'ox_inventory_examples.testburger'
        },
        server = {
            export = 'ox_inventory_examples.testburger',
            test = 'what an amazingly delicious burger, amirite?'
        },
        buttons = {
            {
                label = 'Lick it',
                action = function(slot)
                    print('You licked the burger')
                end
            },
            {
                label = 'Squeeze it',
                action = function(slot)
                    print('You squeezed the burger :(')
                end
            },
            {
                label = 'What do you call a vegan burger?',
                group = 'Hamburger Puns',
                action = function(slot)
                    print('A misteak.')
                end
            },
            {
                label = 'What do frogs like to eat with their hamburgers?',
                group = 'Hamburger Puns',
                action = function(slot)
                    print('French flies.')
                end
            },
            {
                label = 'Why were the burger and fries running?',
                group = 'Hamburger Puns',
                action = function(slot)
                    print('Because they\'re fast food.')
                end
            }
        },
        consume = 0.3
    },

    ['bandage'] = {
        label = 'Bandage',
        weight = 115,
    },

    ['burger'] = {
        label = 'Burger',
        weight = 220,
        client = {
            status = { hunger = 200000 },
            anim = 'eating',
            prop = 'burger',
            usetime = 2500,
            notification = 'You ate a delicious burger'
        },
    },

    ['sprunk'] = {
        label = 'Sprunk',
        weight = 350,
        client = {
            status = { thirst = 200000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
            usetime = 2500,
            notification = 'You quenched your thirst with a sprunk'
        }
    },

    ['parachute'] = {
        label = 'Parachute',
        weight = 8000,
        stack = false,
        client = {
            anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
            usetime = 1500
        }
    },

    ['garbage'] = {
        label = 'Garbage',
    },

    ['paperbag'] = {
        label = 'Paper Bag',
        weight = 1,
        stack = false,
        close = false,
        consume = 0
    },

    ['panties'] = {
        label = 'Knickers',
        weight = 10,
        consume = 0,
        client = {
            status = { thirst = -100000, stress = -25000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_cs_panties_02`, pos = vec3(0.03, 0.0, 0.02), rot = vec3(0.0, -13.5, -1.5) },
            usetime = 2500,
        }
    },

    ['lockpick'] = {
        label = 'Lockpick',
        weight = 160,
    },

    ['phone'] = {
        label = 'Phone',
        weight = 190,
        stack = false,
        consume = 0,
        client = {
            add = function(total)
                if total > 0 then
                    pcall(function() return exports.npwd:setPhoneDisabled(false) end)
                end
            end,

            remove = function(total)
                if total < 1 then
                    pcall(function() return exports.npwd:setPhoneDisabled(true) end)
                end
            end
        }
    },

    ['mustard'] = {
        label = 'Mustard',
        weight = 500,
        client = {
            status = { hunger = 25000, thirst = 25000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_food_mustard`, pos = vec3(0.01, 0.0, -0.07), rot = vec3(1.0, 1.0, -1.5) },
            usetime = 2500,
            notification = 'You... drank mustard'
        }
    },

    ['water'] = {
        label = 'Water',
        weight = 500,
        client = {
            status = { thirst = 200000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_ld_flow_bottle`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
            usetime = 2500,
            cancel = true,
            notification = 'You drank some refreshing water'
        }
    },

    ['armour'] = {
        label = 'Bulletproof Vest',
        weight = 3000,
        stack = false,
        client = {
            anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
            usetime = 3500
        }
    },

    ['clothing'] = {
        label = 'Clothing',
        consume = 0,
    },

    ['money'] = {
        label = 'Money',
        client = { 
            undroppable = true,
            prop = 'prop_cash_pile_01',
            image = 'cash.png'
        }
    },

    ['black_money'] = {
        label = 'Blood Money',
        client = { 
            undroppable = true,
            prop = 'prop_anim_cash_pile_01',
            image = 'black_money.png'
        },
        description = 'Currency harvested from dead players. Usable in select stores. Requires 15m Wash for full clean.'
    },

    ['dirty_money'] = {
        label = 'Dirty Money',
        client = { 
            undroppable = true,
            prop = 'prop_cash_pile_01',
            image = 'cash.png'
        },
        description = 'Robbed business proceeds. Unusable in stores. Requires 2m Street Wash.'
    },

    ['id_card'] = {
        label = 'Identification Card',
        client = { prop = 'p_ld_id_card_01' }
    },

    ['business_card'] = {
        label = 'Business Card',
        stack = true,
        client = { prop = 'p_ld_id_card_01' }
    },

    ['driver_license'] = {
        label = 'Drivers License',
    },

    ['weaponlicense'] = {
        label = 'Weapon License',
    },

    ['lawyerpass'] = {
        label = 'Lawyer Pass',
    },

    ['radio'] = {
        label = 'Radio',
        weight = 1000,
        allowArmed = true,
        consume = 0,
        client = {
            event = 'mm_radio:client:use'
        }
    },

    ['jammer'] = {
        label = 'Radio Jammer',
        weight = 10000,
        allowArmed = true,
        client = {
            event = 'mm_radio:client:usejammer'
        }
    },

    ['radiocell'] = {
        label = 'AAA Cells',
        weight = 1000,
        stack = true,
        allowArmed = true,
        client = {
            event = 'mm_radio:client:recharge'
        }
    },

    ['advancedlockpick'] = {
        label = 'Advanced Lockpick',
        weight = 500,
    },

    ['screwdriverset'] = {
        label = 'Screwdriver Set',
        weight = 500,
    },

    ['electronickit'] = {
        label = 'Electronic Kit',
        weight = 500,
    },

    ['cleaningkit'] = {
        label = 'Cleaning Kit',
        weight = 500,
    },

    ['repairkit'] = {
        label = 'Repair Kit',
        weight = 2500,
    },

    ['advancedrepairkit'] = {
        label = 'Advanced Repair Kit',
        weight = 4000,
    },

    ['diamond_ring'] = {
        label = 'Diamond',
        weight = 1500,
    },

    ['rolex'] = {
        label = 'Golden Watch',
        weight = 1500,
    },

    ['goldbar'] = {
        label = 'Gold Bar',
        weight = 1500,
    },

    ['goldchain'] = {
        label = 'Golden Chain',
        weight = 1500,
    },

    ['crack_baggy'] = {
        label = 'Crack Baggy',
        weight = 100,
    },

    ['cokebaggy'] = {
        label = 'Bag of Coke',
        weight = 100,
    },

    ['coke_brick'] = {
        label = 'Coke Brick',
        weight = 2000,
    },

    ['coke_small_brick'] = {
        label = 'Coke Package',
        weight = 1000,
    },

    ['xtcbaggy'] = {
        label = 'Bag of Ecstasy',
        weight = 100,
    },

    ['meth'] = {
        label = 'Methamphetamine',
        weight = 100,
    },

    ['oxy'] = {
        label = 'Oxycodone',
        weight = 100,
    },

    ['weed_ak47'] = {
        label = 'AK47 2g',
        weight = 200,
    },

    ['weed_ak47_seed'] = {
        label = 'AK47 Seed',
        weight = 1,
    },

    ['weed_skunk'] = {
        label = 'Skunk 2g',
        weight = 200,
    },

    ['weed_skunk_seed'] = {
        label = 'Skunk Seed',
        weight = 1,
    },

    ['weed_amnesia'] = {
        label = 'Amnesia 2g',
        weight = 200,
    },

    ['weed_amnesia_seed'] = {
        label = 'Amnesia Seed',
        weight = 1,
    },

    ['weed_og-kush'] = {
        label = 'OGKush 2g',
        weight = 200,
    },

    ['weed_og-kush_seed'] = {
        label = 'OGKush Seed',
        weight = 1,
    },

    ['weed_white-widow'] = {
        label = 'OGKush 2g',
        weight = 200,
    },

    ['weed_white-widow_seed'] = {
        label = 'White Widow Seed',
        weight = 1,
    },

    ['weed_purple-haze'] = {
        label = 'Purple Haze 2g',
        weight = 200,
    },

    ['weed_purple-haze_seed'] = {
        label = 'Purple Haze Seed',
        weight = 1,
    },

    ['weed_brick'] = {
        label = 'Weed Brick',
        weight = 2000,
    },

    ['weed_nutrition'] = {
        label = 'Plant Fertilizer',
        weight = 2000,
    },

    ['joint'] = {
        label = 'Joint',
        weight = 200,
    },

    ['rolling_paper'] = {
        label = 'Rolling Paper',
        weight = 0,
    },

    ['empty_weed_bag'] = {
        label = 'Empty Weed Bag',
        weight = 0,
    },

    ['firstaid'] = {
        label = 'First Aid',
        weight = 2500,
    },

    ['ifaks'] = {
        label = 'Individual First Aid Kit',
        weight = 2500,
    },

    ['painkillers'] = {
        label = 'Painkillers',
        weight = 400,
    },

    ['firework1'] = {
        label = '2Brothers',
        weight = 1000,
    },

    ['firework2'] = {
        label = 'Poppelers',
        weight = 1000,
    },

    ['firework3'] = {
        label = 'WipeOut',
        weight = 1000,
    },

    ['firework4'] = {
        label = 'Weeping Willow',
        weight = 1000,
    },

    ['steel'] = {
        label = 'Steel',
        weight = 100,
    },

    ['rubber'] = {
        label = 'Rubber',
        weight = 100,
    },

    ['metal_scrap'] = {
        label = 'Metal Scrap',
        weight = 100,
    },

    ['electronic_scrap'] = {
        label = 'Electronic Scrap',
        weight = 100,
    },

    ['plastic_scrap'] = {
        label = 'Plastic Scrap',
        weight = 100,
    },

    ['iron'] = {
        label = 'Iron',
        weight = 100,
    },

    ['copper'] = {
        label = 'Copper',
        weight = 100,
    },

    ['aluminum'] = {
        label = 'Aluminium',
        weight = 100,
    },

    ['plastic'] = {
        label = 'Plastic',
        weight = 100,
    },

    ['glass'] = {
        label = 'Glass',
        weight = 100,
    },

    ['gatecrack'] = {
        label = 'Gatecrack',
        weight = 1000,
    },

    ['cryptostick'] = {
        label = 'Crypto Stick',
        weight = 100,
    },

    ['trojan_usb'] = {
        label = 'Trojan USB',
        weight = 100,
    },

    ['toaster'] = {
        label = 'Toaster',
        weight = 5000,
    },

    ['small_tv'] = {
        label = 'Small TV',
        weight = 100,
    },

    ['security_card_01'] = {
        label = 'Security Card A',
        weight = 100,
    },

    ['security_card_02'] = {
        label = 'Security Card B',
        weight = 100,
    },

    ['drill'] = {
        label = 'Drill',
        weight = 5000,
    },

    ['thermite'] = {
        label = 'Thermite',
        weight = 1000,
    },

    ['diving_gear'] = {
        label = 'Diving Gear',
        weight = 30000,
    },

    ['diving_fill'] = {
        label = 'Diving Tube',
        weight = 3000,
    },

    ['antipatharia_coral'] = {
        label = 'Antipatharia',
        weight = 1000,
    },

    ['dendrogyra_coral'] = {
        label = 'Dendrogyra',
        weight = 1000,
    },

    ['jerry_can'] = {
        label = 'Jerrycan',
        weight = 3000,
    },

    ['nitrous'] = {
        label = 'Nitrous',
        weight = 1000,
    },

    ['wine'] = {
        label = 'Wine',
        weight = 500,
    },

    ['grape'] = {
        label = 'Grape',
        weight = 10,
    },

    ['grapejuice'] = {
        label = 'Grape Juice',
        weight = 200,
    },

    ['coffee'] = {
        label = 'Coffee',
        weight = 200,
    },

    ['vodka'] = {
        label = 'Vodka',
        weight = 500,
    },

    ['whiskey'] = {
        label = 'Whiskey',
        weight = 200,
    },

    ['beer'] = {
        label = 'Beer',
        weight = 200,
    },

    ['sandwich'] = {
        label = 'Sandwich',
        weight = 200,
    },

    ['walking_stick'] = {
        label = 'Walking Stick',
        weight = 1000,
    },

    ['lighter'] = {
        label = 'Lighter',
        weight = 200,
    },

    ['binoculars'] = {
        label = 'Binoculars',
        weight = 800,
    },

    ['stickynote'] = {
        label = 'Sticky Note',
        weight = 0,
    },

    ['empty_evidence_bag'] = {
        label = 'Empty Evidence Bag',
        weight = 200,
    },

    ['filled_evidence_bag'] = {
        label = 'Filled Evidence Bag',
        weight = 200,
    },

    ['harness'] = {
        label = 'Harness',
        weight = 200,
    },

    ['handcuffs'] = {
        label = 'Handcuffs',
        weight = 200,
    },

    -- ============================================================================
    -- ZH-DRUGLAB ITEMS
    -- ============================================================================

    ['weed_seed'] = {
        label = 'Marijuana Seed',
        weight = 10,
        client = {
            export = 'zh-druglab.useWeedSeed'
        }
    },

    ['weed_raw'] = {
        label = 'Raw Marijuana',
        weight = 50,
    },

    ['weed_baggy'] = {
        label = 'Marijuana Baggy',
        weight = 30,
    },

    ['coca_seed'] = {
        label = 'Coca Seed',
        weight = 10,
        client = {
            export = 'zh-druglab.useCocaSeed'
        }
    },

    ['coca_leaf'] = {
        label = 'Coca Leaf',
        weight = 40,
    },

    ['coke_baggy'] = {
        label = 'Cocaine Baggy',
        weight = 20,
    },

    ['meth_baggy'] = {
        label = 'Crystal Meth Baggy',
        weight = 20,
    },

    ['pseudoephedrine'] = {
        label = 'Pseudoephedrine',
        weight = 30,
    },

    ['acetone'] = {
        label = 'Acetone',
        weight = 100,
    },

    ['lithium'] = {
        label = 'Lithium Strip',
        weight = 20,
    },

    ['empty_baggy'] = {
        label = 'Empty Baggy',
        weight = 5,
    },

    ['lab_equipment'] = {
        label = 'Lab Equipment',
        weight = 200,
        client = {
            export = 'zh-druglab.useLabEquipment'
        }
    },

    ['fertilizer'] = {
        label = 'Plant Fertilizer',
        weight = 80,
    },

    ['water_bottle'] = {
        label = 'Water Bottle',
        weight = 500,
    },

    ['plant_box'] = {
        label = 'Planter Box',
        weight = 3000,
        stack = true,
        consume = 1,
        client = {
            export = 'zh-druglab.usePlantBox'
        }
    },

    ['hacking_laptop'] = {
        label = 'Hacking Laptop (Base)',
        weight = 3000,
        stack = false,
        client = { 
            prop = 'prop_laptop_01',
            image = 'hacking_laptop.png'
        },
        description = 'Raw hardware ready for exploit flashing.'
    },

    ['laptop_fleeca'] = {
        label = 'Laptop: Fleeca Logic',
        weight = 3000,
        stack = false,
        client = { 
            prop = 'prop_laptop_01',
            image = 'hacking_laptop.png'
        },
        description = 'Flashed with Fleeca Bank branch exploits.'
    },

    ['laptop_pacific'] = {
        label = 'Laptop: Pacific Core',
        weight = 3000,
        stack = false,
        client = { 
            prop = 'prop_laptop_01',
            image = 'hacking_laptop.png'
        },
        description = 'Flashed with high-level Pacific Standard protocols.'
    },

    ['laptop_vault'] = {
        label = 'Laptop: Vault Master',
        weight = 3000,
        stack = false,
        client = { 
            prop = 'prop_laptop_01',
            image = 'hacking_laptop.png'
        },
        description = 'Loaded with military-grade vault encryption bypasses.'
    },

    ['weapon_frame'] = {
        label = 'Steel Weapon Frame',
        weight = 1000,
        stack = true,
        client = { image = 'weapon_frame.png' },
        description = 'The chassis of a modern firearm.'
    },

    ['weapon_barrel'] = {
        label = 'Rifled Barrel',
        weight = 500,
        stack = true,
        client = { image = 'weapon_barrel.png' },
        description = 'High-precision steel barrel.'
    },

    ['weapon_trigger'] = {
        label = 'Trigger Mechanism',
        weight = 100,
        stack = true,
        client = { image = 'weapon_trigger.png' },
        description = 'Essential components for firing mechanism.'
    },

    ['thermite'] = {
        label = 'Industrial Thermite',
        weight = 500,
        stack = true,
        description = 'A highly reactive chemical mixture for melting through locks and hinges.'
    },

    ['drill_standard'] = {
        label = 'Standard Steel Drill',
        weight = 4000,
        stack = false,
        description = 'A reliable industrial drill for basic safe and vault doors.'
    },

    ['drill_diamond'] = {
        label = 'Diamond-Tipped Drill',
        weight = 5000,
        stack = false,
        description = 'An elite drill capable of penetrating reinforced titanium plating.'
    },

    ['laser_cutter'] = {
        label = 'Plasma Laser Cutter',
        weight = 3000,
        stack = false,
        description = 'State-of-the-art silent entry tool for high-security glass and electronics.'
    },

    ['signal_jammer'] = {
        label = 'Signal Jammer',
        weight = 800,
        stack = true,
        description = 'An electronic device that disrupts radio and alarm frequencies.'
    },

    ['luxury_wig'] = {
        label = 'Premium Lace-Front Wig',
        weight = 500,
        description = 'A high-end, human-hair wig for elite identity changes.',
        client = { image = 'wig.png' }
    },

    ['acrylic_nails'] = {
        label = 'Elite Acrylic Nails',
        weight = 100,
        description = 'Professional grade acrylic nails for a flawless finish.',
        client = { image = 'nails.png' }
    },

    ['makeup_kit'] = {
        label = 'Pro Contour Palette',
        weight = 300,
        description = 'A high-fidelity makeup kit for tactical facial adjustment.',
        client = { image = 'makeup.png' }
    },

    ['designer_perfume'] = {
        label = 'Oasis Signature Scent',
        weight = 200,
        description = 'A luxurious fragrance that lingers in the air.',
        client = { image = 'perfume.png' }
    },

    ['checkbook'] = {
        label = 'Premium Leather Checkbook',
        weight = 500,
        description = 'A high-status financial tool for elite wire transfers and business deals.',
        client = { image = 'checkbook.png' }
    },

    ['restaurant_license'] = {
        label = 'Commercial Food License',
        weight = 100,
        description = 'A legal permit required to operate a commercial restaurant or bar.',
        client = { image = 'license.png' }
    },

    ['food_crate_bulk'] = {
        label = 'Bulk Ingredient Crate',
        weight = 15000,
        description = 'A heavy industrial crate filled with high-grade restaurant ingredients.',
        client = { image = 'crate_food.png' }
    },

    ['kitchen_hardware'] = {
        label = 'Industrial Kitchen Kit',
        weight = 10000,
        description = 'Professional-grade ovens, mixers, and prep stations for industrial kitchens.',
        client = { image = 'kitchen.png' }
    },

    ['engine_oil'] = {
        label = 'Synthetic Engine Oil',
        weight = 500,
        description = 'High-performance oil for maintaining engine health and longevity.',
        client = { image = 'oil.png' }
    },

    ['brake_fluid'] = {
        label = 'Dot-4 Brake Fluid',
        weight = 300,
        description = 'Essential fluid for maintaining braking response and safety.',
        client = { image = 'brake_fluid.png' }
    },

    ['coolant_can'] = {
        label = 'Engine Coolant',
        weight = 1000,
        description = 'Prevents engine overheating during high-performance driving.',
        client = { image = 'coolant.png' }
    },

    ['common_kicks'] = {
        label = 'Standard Street Kicks',
        weight = 500,
        description = 'Basic street shoes. No tactical advantage.',
        client = { image = 'shoes_common.png' }
    },

    ['nexus_runners'] = {
        label = 'Nexus Velocity Runners',
        weight = 400,
        description = 'High-performance running shoes. Boosts movement speed by 15%.',
        client = { image = 'shoes_rare.png' }
    },

    ['cyber_v3_sneakers'] = {
        label = 'Cyber V3 Hyper-Kicks',
        weight = 300,
        description = 'Experimental hyper-sneakers. Boosts movement speed by 30% and reduces stamina drain.',
        client = { image = 'shoes_elite.png' }
    },

    ['cash_briefcase'] = {
        label = 'Secure Money Briefcase',
        weight = 5000,
        stack = false,
        close = true,
        description = 'A heavy, locked briefcase filled with high-denomination bills.',
        client = { 
            prop = 'prop_security_case_01',
            image = 'briefcase.png'
        }
    },

    ['tactical_earpiece'] = {
        label = 'Elite Tactical Earpiece',
        weight = 50,
        stack = false,
        consume = 0,
        description = 'A low-profile, encrypted communication earpiece for covert operations.',
        client = {
            image = 'earpiece.png',
            anim = { dict = 'mp_cp_st_pun_01', clip = 'loop_phone' },
            usetime = 1000
        }
    },

    ['bluetooth_radio'] = {
        label = 'Nexus Bluetooth Smart-Radio',
        weight = 800,
        stack = false,
        consume = 0,
        description = 'A high-end radio with smart-sync capabilities. Connects to your phone for tactical group texting.',
        client = {
            image = 'bluetooth_radio.png',
            anim = { dict = 'cellphone@', clip = 'cellphone_text_read_base' },
            usetime = 1000
        }
    },

    ['ransom_base'] = {
        label = 'Raw Ransom Compound',
        weight = 500,
        description = 'A volatile chemical base for the synthetic drug Ransom.',
        client = { image = 'ransom_base.png' }
    },

    ['pure_ransom'] = {
        label = 'Purified Ransom Liquid',
        weight = 300,
        description = 'The refined, concentrated form of Ransom.',
        client = { image = 'ransom_pure.png' }
    },

    ['ransom_baggy'] = {
        label = 'Ransom Dose (Baggy)',
        weight = 50,
        description = 'A lethal, high-value dose of Ransom. Extremely addictive.',
        client = { 
            image = 'ransom_baggy.png',
            status = { stress = -50000, hunger = -10000 },
            anim = { dict = 'mp_suicide', clip = 'pill' },
            usetime = 2500
        }
    },

    ['gps_tracker'] = {
        label = 'Industrial GPS Tracker',
        weight = 200,
        description = 'A high-gain GPS tracker used for monitoring high-tier vehicle assets.',
        client = { image = 'gps_tracker.png' }
    },

    ['gps_jammer'] = {
        label = 'Tactical Signal Jammer',
        weight = 800,
        stack = true,
        description = 'A wide-spectrum signal jammer. Simultaneously neutralizes vehicle GPS trackers and local radio frequencies for a tactical window.',
        client = { 
            image = 'gps_jammer.png',
            usetime = 5000,
            anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
        }
    },

    ['radio_bug'] = {
        label = 'Acoustic Radio Bug',
        weight = 200,
        stack = true,
        description = 'A miniature eavesdropping device. Can be attached to individuals or vehicles to intercept their encrypted radio transmissions.',
        client = { 
            image = 'radio_bug.png',
            usetime = 3000,
            anim = { dict = 'mp_arresting', clip = 'a_uncuff' }
        }
    },

    ['visa_card'] = {
        label = 'Oasis Visa Card',
        weight = 50,
        stack = false,
        description = 'A physical debit card linked to an Oasis personal bank account. Required for ATM withdrawals.',
        client = { image = 'visa_card.png' }
    },

    ['mastercard'] = {
        label = 'Syndicate Mastercard',
        weight = 50,
        stack = false,
        description = 'A high-tier credit card linked to organization offshore accounts.',
        client = { image = 'mastercard.png' }
    },

    ['card_skimmer'] = {
        label = 'ATM Card Skimmer',
        weight = 300,
        stack = true,
        description = 'A covert electronic device designed to intercept and record bank card data from ATM terminals.',
        client = { 
            image = 'skimmer.png',
            usetime = 10000,
            anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
        }
    },

    ['phone'] = {
        label = 'Elite Smartphone',
        weight = 500,
        stack = false,
        description = 'A high-end smartphone for communication and underworld operations.',
        client = { image = 'phone.png' }
    },

    ['speaker'] = {
        label = 'Portable Speaker',
        weight = 1500,
        stack = true,
        description = 'A high-fidelity portable speaker. Can be used to broadcast audio in the area.',
        client = { image = 'speaker.png' }
    },

    ['car_battery'] = {
        label = 'Industrial Car Battery',
        weight = 5000,
        stack = false,
        description = 'A heavy-duty lead-acid battery for vehicle ignition systems.',
        client = { image = 'battery.png' }
    },

    ['metal_detector'] = {
        label = 'Industrial Metal Detector',
        weight = 1200,
        stack = false,
        description = 'A handheld electronic sensor for detecting buried metallic objects. Essential for beach and desert scavenging.',
        client = { 
            image = 'detector.png',
            usetime = 5000,
            anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_stubby' }
        }
    },

    ['engine_oil'] = {
        label = 'Synthetic Engine Oil',
        weight = 1000,
        stack = true,
        description = 'High-performance synthetic oil for high-RPM organization vehicles.',
        client = { image = 'oil.png' }
    },

    ['brake_pads'] = {
        label = 'Ceramic Brake Pads',
        weight = 2000,
        stack = true,
        description = 'Racing-grade ceramic pads to restore stopping power after sabotage.',
        client = { image = 'brake_pads.png' }
    },

    ['lighter'] = {
        label = 'Classic Zippo Lighter',
        weight = 100,
        stack = true,
        description = 'A reliable windproof lighter. Useful for everything from cigarettes to arson.',
        client = { image = 'lighter.png' }
    },

    ['oasis_burger'] = {
        label = 'The Oasis Prime Burger',
        weight = 500,
        stack = true,
        description = 'A premium, high-calorie burger from the city\'s finest kitchen. Restores significant hunger.',
        client = { 
            image = 'burger_prime.png',
            status = { hunger = 50, health = 5 }
        }
    },

    ['syndicate_pizza'] = {
        label = 'Deep-Dish Syndicate Pizza',
        weight = 800,
        stack = true,
        description = 'A heavy, meat-lovers deep dish. Restores maximum hunger.',
        client = { 
            image = 'pizza_elite.png',
            status = { hunger = 100 }
        }
    },

    ['nexus_energy'] = {
        label = 'Nexus Blue Energy',
        weight = 300,
        stack = true,
        description = 'A highly caffeinated beverage. Restores thirst and provides a temporary stamina boost.',
        client = { 
            image = 'energy_nexus.png',
            status = { thirst = 40, stamina = 20 }
        }
    },

    ['bleeder_burger'] = {
        label = 'Burger Shot: The Bleeder',
        weight = 400,
        stack = true,
        description = 'A classic Burger Shot favorite. Greasy, delicious, and slightly concerning.',
        client = { 
            image = 'bs_bleeder.png',
            status = { hunger = 35 }
        }
    },

    ['moneyshot_burger'] = {
        label = 'Burger Shot: Money Shot',
        weight = 600,
        stack = true,
        description = 'The ultimate luxury burger. Topped with everything available.',
        client = { 
            image = 'bs_moneyshot.png',
            status = { hunger = 65, health = 10 }
        }
    },

    ['torpedo_burger'] = {
        label = 'Burger Shot: Torpedo',
        weight = 500,
        stack = true,
        description = 'A long, submarine-style burger for those on the move.',
        client = { 
            image = 'bs_torpedo.png',
            status = { hunger = 45 }
        }
    },

    ['meatclog_burger'] = {
        label = 'Burger Shot: Meat Clog',
        weight = 800,
        stack = true,
        description = 'A heart-stopping amount of processed meat. Use with caution.',
        client = { 
            image = 'bs_meatclog.png',
            status = { hunger = 90, health = -5 }
        }
    },

    ['shot_fries'] = {
        label = 'Burger Shot: Fries',
        weight = 200,
        stack = true,
        description = 'Salty, golden-brown fries.',
        client = { 
            image = 'bs_fries.png',
            status = { hunger = 15 }
        }
    },

    ['creamer_milkshake'] = {
        label = 'Burger Shot: Creamer',
        weight = 300,
        stack = true,
        description = 'A thick, sugary milkshake. Restores thirst and energy.',
        client = { 
            image = 'bs_creamer.png',
            status = { thirst = 30, stamina = 10 }
        }
    },

    ['housing_stove'] = {
        label = 'Industrial Home Stove',
        weight = 15000,
        stack = false,
        description = 'A professional-grade gas stove for home installation. Enables advanced gourmet cooking.',
        client = { 
            image = 'stove.png',
            model = `prop_cooker_03`
        }
    },

    ['housing_sink'] = {
        label = 'Modern Kitchen Sink',
        weight = 8000,
        stack = false,
        description = 'A sleek stainless steel sink. Essential for hygiene and hydration.',
        client = { 
            image = 'sink.png',
            model = `prop_sink_06`
        }
    },

    ['housing_bench'] = {
        label = 'Workshop Workbench',
        weight = 12000,
        stack = false,
        description = 'A heavy-duty workbench for home repairs and small-scale crafting.',
        client = { 
            image = 'bench.png',
            model = `gr_prop_gr_bench_02a`
        }
    },

    ['cutting_board'] = {
        label = 'Pro Cutting Board',
        weight = 2000,
        stack = false,
        description = 'A heavy wooden cutting board. Essential for ingredient preparation.',
        client = { 
            image = 'cutting_board.png',
            model = `prop_cutting_board_01`
        }
    },

    ['recipe_book_elite'] = {
        label = 'The Syndicate Cookbook',
        weight = 500,
        stack = false,
        description = 'A collection of high-tier recipes. Reading this provides knowledge on tactical meal preparation.',
        client = { image = 'recipe_book.png' }
    },

    ['tactical_steak'] = {
        label = 'Medium-Rare Tactical Steak',
        weight = 600,
        stack = true,
        description = 'A perfectly seared steak seasoned with organization herbs. Restores health and provides +25 Armor.',
        client = { 
            image = 'steak_elite.png',
            status = { hunger = 60, health = 20, armor = 25 }
        }
    },

    ['syndicate_manual'] = {
        label = 'Syndicate Operations Manual',
        weight = 500,
        stack = false,
        description = 'A classified tactical guide explaining the mechanics of the city\'s underworld. Essential for new operatives.',
        client = { image = 'manual.png' }
    },

    ['cash_briefcase'] = {
        label = 'Elite Cash Briefcase',
        weight = 5000,
        stack = false,
        description = 'A heavy, reinforced briefcase filled with high-denomination currency and clandestine loot.',
        client = { 
            image = 'briefcase.png',
            model = `prop_cash_case_01`
        }
    },
        label = 'Industrial GPS Tracker',
        weight = 1500,
        stack = false,
        description = 'A magnetic GPS tracking device. Can be attached to vehicles for real-time monitoring.',
        client = {
            image = 'tracker.png',
            anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' },
            usetime = 5000
        }
    },

    ['usb_tier1'] = {
        label = 'USB Drive Mk.I [2 Slots]',
        weight = 50,
        stack = false,
        description = 'A basic USB drive with 2 programmable hack slots. Purchasable from the Blackmarket.',
        client = { image = 'usb_t1.png' }
    },

    ['usb_tier2'] = {
        label = 'USB Drive Mk.II [4 Slots]',
        weight = 50,
        stack = false,
        description = 'A mid-tier encrypted USB drive with 4 hack slots. Requires Blackmarket Silver standing.',
        client = { image = 'usb_t2.png' }
    },

    ['usb_tier3'] = {
        label = 'USB Drive Mk.III [8 Slots]',
        weight = 50,
        stack = false,
        description = 'An elite-grade military USB with 8 programmable hack slots. Rare. Extremely dangerous.',
        client = { image = 'usb_t3.png' }
    },

    ['blood_money'] = {
        label = 'Blood Money',
        weight = 1,
        stack = true,
        description = 'Marked dirty cash seized from a robbery. Cannot be deposited. Must be laundered through a criminal operation.',
        client = {
            image = 'blood_money.svg',
            grade = 4  -- Triggers ox_inventory danger highlight (red slot background)
        }
    },

    ['ransom_drug'] = {
        label = 'Ransom',
        weight = 100,
        stack = true,
        description = 'A premium ultra-potent narcotic. Extremely high street value. Can ONLY be sold by concealing the transaction inside blood money — no clean sale is possible.',
        client = { image = 'ransom_drug.png' }
    },

    ['usb_adapter'] = {
        label = 'USB-C Phone Adapter',
        weight = 30,
        stack = true,
        description = 'A compact adapter that connects any USB drive to your phone. Enables mobile USB hacking and photo syncing.',
        client = { image = 'usb_adapter.png' }
    },

    ['voice_changer'] = {
        label = 'Tactical Voice Modulator',
        weight = 150,
        stack = false,
        description = 'A compact electronic device that digitally modifies your vocal frequency in real-time. 6 presets available.',
        client = { image = 'voice_changer.png' }
    },

    ['crypto_wallet_card'] = {
        label = 'Crypto Wallet Card',
        weight = 10,
        stack = false,
        description = 'A hardware wallet loaded with Oasis crypto. Can be skimmed with a CRYPTO_HACK USB program.',
        client = { image = 'crypto_card.png' }
    },

    ['gps_usb'] = {
        label = 'GPS Covert Tracker USB',
        weight = 50,
        stack = false,
        description = 'A USB drive pre-loaded with covert GPS firmware. Physically install it into a target vehicle to begin remote tracking.',
        client = { 
            image = 'gps_usb.png',
            usetime = 8000,
            anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' }
        }
    },

    ['stolen_tv'] = {
        label = 'Flat Screen TV',
        weight = 8000,
        stack = false,
        description = 'A high-end TV, looks expensive.'
    },

    ['stolen_laptop'] = {
        label = 'Gaming Laptop',
        weight = 1500,
        stack = false,
        description = 'A sleek laptop, likely contains valuable data.'
    },

    ['jewelry_box'] = {
        label = 'Jewelry Box',
        weight = 500,
        stack = true,
        description = 'A box filled with various jewelry pieces.'
    },

    ['precursor_a'] = {
        label = 'Chemical Precursor A',
        weight = 1000,
        stack = true,
        description = 'Highly volatile chemical base. Needs a stabilizer.'
    },

    ['master_keycard'] = {
        label = 'Master Keycard',
        weight = 100,
        stack = false,
        description = 'A high-level clearance card for restricted vaults.'
    },

    ['custom_chain'] = {
        label = 'Custom Jewelry',
        weight = 500,
        stack = false,
        description = 'A uniquely designed piece of jewelry.'
    },

    ['clothing_top'] = { label = 'Premium Top', weight = 1000 },
    ['clothing_pants'] = { label = 'Designer Pants', weight = 1000 },
    ['clothing_shoes'] = { label = 'Luxury Shoes', weight = 1000 },
    ['clothing_mask'] = { label = 'Mask', weight = 500 },
    ['clothing_hat'] = { label = 'Accessory', weight = 500 },

    ['backpack'] = {
        label = 'Rugged Backpack',
        weight = 2000,
        stack = false,
        consume = 0,
        client = {
            anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
            usetime = 2000
        }
    },

    ['wallet'] = {
        label = 'Leather Wallet',
        weight = 200,
        stack = false,
        consume = 0,
        container = {
            slots = 5,
            maxWeight = 1000,
            blacklist = { 'weapon_pistol', 'weapon_smg', 'drill_standard' } -- Only small items
        },
        client = {
            anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
            usetime = 1000,
            prop = 'prop_ld_wallet_01'
        }
    },

    ['bitcoin_miner'] = {
        label = 'BTC Mining Rack',
        weight = 15000,
        stack = false,
        consume = 0,
        description = 'A high-performance GPU rack for digital asset mining.',
        client = { 
            prop = 'v_res_tre_serverrack',
            image = 'bitcoin_miner.png'
        }
    },

    ['bitcoin'] = {
        label = 'Bitcoin (BTC)',
        weight = 0,
        stack = true,
        client = { 
            prop = 'prop_cs_cas_coin_01',
            image = 'bitcoin.png' 
        }
    },

    ['bitcoin_bag'] = {
        label = 'Secure Crypto Bag',
        weight = 500,
        stack = false,
        container = {
            slots = 20,
            maxWeight = 5000,
            whitelist = { 'bitcoin' } -- ONLY Bitcoins
        },
        client = {
            prop = 'prop_poly_bag_01',
            image = 'bitcoin_bag.png'
        }
    },

    ['washing_machine'] = {
        label = 'Industrial Washer',
        weight = 25000,
        stack = false,
        consume = 0,
        description = 'Modified industrial washing machine for cleaning large sums of cash.',
        client = { prop = 'bkr_prop_pr_washing_mach_01a' }
    },

    ['precursor_b'] = {
        label = 'Stabilizing Solvent B',
        weight = 1000,
        stack = true,
        description = 'Used to stabilize volatile chemical bases.'
    },

    ['pure_meth'] = {
        label = 'Pure Methamphetamine',
        weight = 20,
        stack = true,
        description = 'High-purity blue crystal methamphetamine.'
    },

    ['electronic_scrap'] = {
        label = 'Electronic Scrap',
        weight = 100,
        stack = true,
        client = { prop = 'prop_component_01' }
    },

    ['gold_scrap'] = {
        label = 'Raw Gold Scrap',
        weight = 50,
        stack = true,
        client = { image = 'gold_scrap.png' }
    },

    ['crafting_gloves_t1'] = {
        label = 'Oasis Work Gloves',
        weight = 500,
        stack = false,
        description = 'Standard protection. +5% Crafting Quality.',
        client = { image = 'gloves_t1.png' }
    },

    ['crafting_gloves_t2'] = {
        label = 'Syndicate Precision Gloves',
        weight = 400,
        stack = false,
        description = 'Elite Gear. +15% Crafting Quality & Speed.',
        client = { image = 'gloves_t2.png' }
    },

    ['crafting_gloves_t3'] = {
        label = 'Oasis Masterwork Gloves',
        weight = 300,
        stack = false,
        description = 'Legendary Gear. +30% Crafting Quality. Higher chance for ELITE parts.',
        client = { image = 'gloves_t3.png' }
    },

    ['weapon_barrel_elite'] = {
        label = 'Match-Grade Heavy Barrel',
        weight = 1200,
        description = 'Precision rifling. +20% Damage Output.',
        client = { image = 'barrel_elite.png' }
    },

    ['weapon_frame_elite'] = {
        label = 'Titanium Tactical Frame',
        weight = 2000,
        description = 'Ultralight build. -30% Recoil. +10% Fire Rate.',
        client = { image = 'frame_elite.png' }
    },

    ['metal_scrap'] = {
        label = 'Metal Scrap',
        weight = 500,
        stack = true,
        client = { prop = 'prop_cs_scrap_01' }
    },

    ['plastic_scrap'] = {
        label = 'Plastic Scrap',
        weight = 200,
        stack = true,
        client = { prop = 'prop_cs_plastic_01' }
    },

    ['master_keycard'] = {
        label = 'Master Keycard',
        weight = 50,
        stack = false,
        description = 'A high-level encrypted keycard that bypasses residential locks.'
    },

    ['chem_suit'] = {
        label = 'Industrial Hazmat Suit',
        weight = 3000,
        stack = false,
        description = 'Protective gear that significantly reduces the risk of chemical accidents.'
    },

    ['enc_radio'] = {
        label = 'Encrypted Radio',
        weight = 500,
        stack = false,
        description = 'Bypasses local emergency frequencies, reducing the risk of being spotted.'
    },

    ['adv_fertilizer'] = {
        label = 'Nitrogen-Rich Fertilizer',
        weight = 1000,
        stack = true,
        description = 'Powerful growth stimulant that accelerates plant development.'
    },

    ['group_vest'] = {
        label = 'Kevlar Tactical Vest',
        weight = 5000,
        stack = false,
        description = 'Heavy-duty body armor used by elite criminal organizations.'
    },

    ['gold_scrap'] = {
        label = 'Raw Gold Scrap',
        weight = 500,
        description = 'High-purity gold recovered from electronic recycling or jewelry.',
        client = { prop = 'prop_gold_bar' }
    },

    ['silver_scrap'] = {
        label = 'Raw Silver Scrap',
        weight = 500,
        client = { prop = 'prop_silver_bar' }
    },

    ['raw_diamond'] = {
        label = 'Uncut Diamond',
        weight = 50,
        client = { prop = 'prop_jewel_02' }
    },

    ['raw_emerald'] = {
        label = 'Raw Emerald',
        weight = 50,
        client = { prop = 'prop_jewel_03' }
    },

    ['vending_machine'] = {
        label = 'Automated Vendor',
        weight = 60000,
        stack = false,
        consume = 0,
        description = 'A legal passive income machine. Place in high-traffic areas.',
        client = { prop = 'prop_vend_soda_01' }
    },

    ['crafting_bench_standard'] = {
        label = 'Standard Crafting Bench',
        weight = 35000,
        stack = false,
        client = { prop = 'prop_tool_bench_02' }
    },

    ['crafting_bench_elite'] = {
        label = 'Elite Assembly Station',
        weight = 50000,
        stack = false,
        client = { prop = 'prop_lab_bench_01' }
    },

    ['gun_barrel'] = {
        label = 'Precision Rifled Barrel',
        weight = 1500,
        client = { prop = 'w_at_ar_barrel_01' }
    },

    ['gun_magazine'] = {
        label = 'Standard Magazine',
        weight = 500,
        client = { prop = 'w_pi_pistol_mag1' }
    },

    ['gun_stock'] = {
        label = 'Tactical Stock',
        weight = 2000,
        client = { prop = 'w_at_ar_afgrip' }
    },

    ['gun_barrel_match'] = {
        label = 'Match-Grade Barrel',
        weight = 1600,
        description = 'Increases muzzle velocity and effective range. [+DAMAGE]',
        client = { prop = 'w_at_ar_barrel_01' }
    },

    ['gun_foregrip_tactical'] = {
        label = 'Tactical Vertical Grip',
        weight = 350,
        description = 'Significant reduction in vertical recoil. [-RECOIL]',
        client = { prop = 'w_at_ar_afgrip' }
    },

    ['pistol_frame'] = {
        label = 'Steel Pistol Frame',
        weight = 2000,
        client = { prop = 'w_pi_pistol_mag1' }
    },

    ['fishing_rod_basic'] = {
        label = 'Beginner Fishing Rod',
        weight = 1000,
        client = { prop = 'prop_fishing_rod_01' }
    },

    ['fishing_rod_carbon'] = {
        label = 'Carbon-Fiber Rod',
        weight = 1200,
        client = { prop = 'prop_fishing_rod_01' }
    },

    ['fish_mackerel'] = {
        label = 'Pacific Mackerel',
        weight = 500,
        client = { prop = 'prop_fish_01' }
    },

    ['fish_salmon'] = {
        label = 'King Salmon',
        weight = 2000,
        client = { prop = 'prop_fish_02' }
    },

    ['fishing_treasure'] = {
        label = 'Sunken Treasure Box',
        weight = 5000,
        client = { prop = 'prop_box_tea01a' },
        description = 'A rusted, barnacle-covered box. Might contain something valuable.'
    },

    ['smg_frame'] = {
        label = 'Reinforced SMG Receiver',
        weight = 4000,
        client = { prop = 'w_sb_smg_mag1' }
    },

    ['thermite'] = {
        label = 'Thermite Charge',
        weight = 1500,
        client = { prop = 'prop_ld_canister_01' }
    },

    ['lighter_fluid'] = {
        label = 'Lighter Fluid',
        weight = 500,
        client = { prop = 'prop_bottle_01' }
    },

    ['glass_bottle'] = {
        label = 'Empty Bottle',
        weight = 200,
        client = { prop = 'prop_wine_bot_01' }
    },

    ['towel'] = {
        label = 'Clean Towel',
        weight = 100,
        client = { prop = 'prop_towel_01' }
    },

    ['rolling_paper'] = {
        label = 'Rolling Papers',
        weight = 50,
        stack = true,
        client = { prop = 'prop_cigar_pack_01' }
    },

    ['joint'] = {
        label = 'Hand-Rolled Joint',
        weight = 10,
        stack = false,
        client = { prop = 'p_cs_joint_02' }
    },

    ['blunt'] = {
        label = 'Heavy Blunt',
        weight = 20,
        stack = false,
        client = { prop = 'prop_cigar_02' }
    },

    ['lighter'] = {
        label = 'Industrial Lighter',
        weight = 100,
        client = { prop = 'prop_lighter_01' }
    },

    ['cocaine_bench'] = {
        label = 'Cocaine Processing Table',
        weight = 60000,
        client = { prop = 'prop_coke_cut_01' }
    },

    ['meth_lab'] = {
        label = 'Methamphetamine Lab',
        weight = 75000,
        client = { prop = 'prop_meth_setup_01' }
    },

    ['counterfeit_press'] = {
        label = 'Industrial Money Press',
        weight = 80000,
        client = { prop = 'prop_print_press_01' }
    },

    ['jewelry_safe'] = {
        label = 'High-Security Safe',
        weight = 55000,
        client = { prop = 'p_v_43_safe_s' }
    },

    ['server_rack'] = {
        label = 'Industrial Server Rack',
        weight = 75000,
        client = { prop = 'prop_host_rack_01' }
    },

    ['luxury_art'] = {
        label = 'Valuable Artwork',
        weight = 15000,
        client = { prop = 'prop_oil_canvas_01' }
    },

    ['siphon_tube'] = {
        label = 'Tactical Siphon Tube',
        weight = 200,
        stack = true,
        description = 'A high-grade rubber tube for manual fuel transfer.',
        client = { image = 'siphon_tube.png' }
    },

    ['empty_can'] = {
        label = 'Industrial Empty Canister',
        weight = 1500,
        stack = false,
        description = 'A 25L heavy-duty empty Jerry can.',
        client = { image = 'can_empty.png' }
    },

    ['pickaxe'] = {
        label = 'Industrial Pickaxe',
        weight = 5000,
        stack = false,
        description = 'Heavy-duty steel tool for resource extraction.',
        client = { image = 'pickaxe.png' }
    },

    ['gold_ore'] = {
        label = 'Raw Gold Ore',
        weight = 1000,
        stack = true,
        description = 'Unrefined gold extracted from natural rock.',
        client = { image = 'gold_ore.png' }
    },

    ['diamond_ore'] = {
        label = 'Raw Diamond Ore',
        weight = 200,
        stack = true,
        description = 'Extremely rare raw diamond crystal.',
        client = { image = 'diamond_ore.png' }
    },

    ['gold_chain'] = {
        label = 'Oasis Gold Chain',
        weight = 500,
        stack = false,
        description = 'A solid 24k gold handcrafted chain.',
        client = { image = 'gold_chain.png' }
    },

    ['diamond_chain'] = {
        label = 'Syndicate Diamond Chain',
        weight = 500,
        stack = false,
        description = 'An iced-out diamond chain for high-status syndicate members.',
        client = { image = 'diamond_chain.png' }
    },

    ['weapon_tint_gold'] = {
        label = '24k Gold Weapon Finish',
        weight = 500,
        stack = true,
        description = 'A luxurious gold-plating kit for firearms.',
        client = { image = 'tint_gold.png' }
    },

    ['weapon_tint_platinum'] = {
        label = 'Platinum Weapon Finish',
        weight = 500,
        weight = 2000,
        client = { prop = 'w_pi_pistol_mag1' }
    },

    ['fishing_rod_basic'] = {
        label = 'Beginner Fishing Rod',
        weight = 1000,
        client = { prop = 'prop_fishing_rod_01' }
    },

    ['fishing_rod_carbon'] = {
        label = 'Carbon-Fiber Rod',
        weight = 1200,
        client = { prop = 'prop_fishing_rod_01' }
    },

    ['fish_mackerel'] = {
        label = 'Pacific Mackerel',
        weight = 500,
        client = { prop = 'prop_fish_01' }
    },

    ['fish_salmon'] = {
        label = 'King Salmon',
        weight = 2000,
        client = { prop = 'prop_fish_02' }
    },

    ['fishing_treasure'] = {
        label = 'Sunken Treasure Box',
        weight = 5000,
        client = { prop = 'prop_box_tea01a' },
        description = 'A rusted, barnacle-covered box. Might contain something valuable.'
    },

    ['smg_frame'] = {
        label = 'Reinforced SMG Receiver',
        weight = 4000,
        client = { prop = 'w_sb_smg_mag1' }
    },

    ['thermite'] = {
        label = 'Thermite Charge',
        weight = 1500,
        client = { prop = 'prop_ld_canister_01' }
    },

    ['lighter_fluid'] = {
        label = 'Lighter Fluid',
        weight = 500,
        client = { prop = 'prop_bottle_01' }
    },

    ['glass_bottle'] = {
        label = 'Empty Bottle',
        weight = 200,
        client = { prop = 'prop_wine_bot_01' }
    },

    ['towel'] = {
        label = 'Clean Towel',
        weight = 100,
        client = { prop = 'prop_towel_01' }
    },

    ['rolling_paper'] = {
        label = 'Rolling Papers',
        weight = 50,
        stack = true,
        client = { prop = 'prop_cigar_pack_01' }
    },

    ['joint'] = {
        label = 'Hand-Rolled Joint',
        weight = 10,
        stack = false,
        client = { prop = 'p_cs_joint_02' }
    },

    ['blunt'] = {
        label = 'Heavy Blunt',
        weight = 20,
        stack = false,
        client = { prop = 'prop_cigar_02' }
    },

    ['lighter'] = {
        label = 'Industrial Lighter',
        weight = 100,
        client = { prop = 'prop_lighter_01' }
    },

    ['cocaine_bench'] = {
        label = 'Cocaine Processing Table',
        weight = 60000,
        client = { prop = 'prop_coke_cut_01' }
    },

    ['meth_lab'] = {
        label = 'Methamphetamine Lab',
        weight = 75000,
        client = { prop = 'prop_meth_setup_01' }
    },

    ['counterfeit_press'] = {
        label = 'Industrial Money Press',
        weight = 80000,
        client = { prop = 'prop_print_press_01' }
    },

    ['jewelry_safe'] = {
        label = 'High-Security Safe',
        weight = 55000,
        client = { prop = 'p_v_43_safe_s' }
    },

    ['server_rack'] = {
        label = 'Industrial Server Rack',
        weight = 75000,
        client = { prop = 'prop_host_rack_01' }
    },

    ['luxury_art'] = {
        label = 'Valuable Artwork',
        weight = 15000,
        client = { prop = 'prop_oil_canvas_01' }
    },

    ['siphon_tube'] = {
        label = 'Tactical Siphon Tube',
        weight = 200,
        stack = true,
        description = 'A high-grade rubber tube for manual fuel transfer.',
        client = { image = 'siphon_tube.png' }
    },

    ['empty_can'] = {
        label = 'Industrial Empty Canister',
        weight = 1500,
        stack = false,
        description = 'A 25L heavy-duty empty Jerry can.',
        client = { image = 'can_empty.png' }
    },

    ['pickaxe'] = {
        label = 'Industrial Pickaxe',
        weight = 5000,
        stack = false,
        description = 'Heavy-duty steel tool for resource extraction. [VAL: $750]',
        client = { image = 'pickaxe.png' }
    },

    ['gold_ore'] = {
        label = 'Raw Gold Ore',
        weight = 1000,
        stack = true,
        description = 'Unrefined gold extracted from natural rock.',
        client = { image = 'gold_ore.png' }
    },

    ['diamond_ore'] = {
        label = 'Raw Diamond Ore',
        weight = 200,
        stack = true,
        description = 'Extremely rare raw diamond crystal.',
        client = { image = 'diamond_ore.png' }
    },

    ['gold_chain'] = {
        label = 'Oasis Gold Chain',
        weight = 500,
        stack = false,
        description = 'A solid 24k gold handcrafted chain. [VAL: $50,000]',
        client = { image = 'gold_chain.png' }
    },

    ['diamond_chain'] = {
        label = 'Syndicate Diamond Chain',
        weight = 500,
        stack = false,
        description = 'An iced-out diamond chain for elite members. [VAL: $150,000]',
        client = { image = 'diamond_chain.png' }
    },

    ['weapon_tint_gold'] = {
        label = '24k Gold Weapon Finish',
        weight = 500,
        stack = true,
        description = 'A luxurious gold-plating kit for firearms.',
        client = { image = 'tint_gold.png' }
    },

    ['weapon_tint_platinum'] = {
        label = 'Platinum Weapon Finish',
        weight = 500,
        stack = true,
        description = 'A sleek, tactical platinum coating.',
        client = { image = 'tint_platinum.png' }
    },

    ['backpack'] = {
        label = 'Nexus Tactical Backpack',
        weight = 500,
        stack = false,
        description = 'A rugged backpack for long-range operations. +15KG Capacity. [VAL: $2,500]',
        client = { image = 'backpack.png' }
    },

    ['dufflebag'] = {
        label = 'Industrial Dufflebag',
        weight = 1000,
        stack = false,
        description = 'High-capacity storage for narcotics and heist loot. [VAL: $5,000]',
        client = { image = 'dufflebag.png' }
    },

    ['briefcase'] = {
        label = 'Executive Briefcase',
        weight = 800,
        stack = false,
        description = 'A secure case for sensitive documents. [VAL: $1,200]',
        client = { image = 'briefcase.png' }
    },

    ['gym_membership'] = {
        label = 'Oasis Gym Pass',
        weight = 10,
        stack = false,
        description = 'Unlimited access to city-wide fitness centers. [VAL: $250]',
        client = { image = 'gym_pass.png' }
    },

    ['unidentified_item'] = {
        label = 'Unidentified Tactical Relic',
        weight = 2000,
        stack = false,
        description = 'An object of unknown origin. Requires professional appraisal. [VAL: ???]',
        client = { image = 'unidentified.png' }
    },

    ['phone_interceptor'] = {
        label = 'GSM Packet Sniffer',
        weight = 500,
        stack = false,
        description = 'Tactical hardware for intercepting cellular frequencies.',
        client = { image = 'interceptor.png' }
    },

    ['keyfob_cloner'] = {
        label = 'Rolling-Code Signal Cloner',
        weight = 800,
        stack = false,
        description = 'Advanced bypass for modern vehicle security systems.',
        client = { image = 'cloner.png' }
    },

    ['guide_industrial'] = {
        label = 'Industrial Operations Manual',
        weight = 500,
        stack = false,
        description = 'Full details on Mining, Refinement, and Warehouse Management.',
        client = { image = 'book_orange.png' }
    },

    ['guide_cyber'] = {
        label = 'Cyber Warfare Protocol',
        weight = 500,
        stack = false,
        description = 'Advanced techniques for Hacking, Siphoning, and Interception.',
        client = { image = 'book_blue.png' }
    },

    ['guide_tactical'] = {
        label = 'Tactical Heist Almanac',
        weight = 500,
        stack = false,
        description = 'A complete guide to Store Robberies, Heists, and Asset Seizure.',
        client = { image = 'book_red.png' }
    },

    ['drug_lab_bench'] = {
        label = 'Portable Laboratory Bench',
        weight = 15000,
        stack = false,
        description = 'Industrial-grade equipment for high-purity narcotics synthesis. Requires secure interior.',
        client = { image = 'bench.png' }
    },

    ['black_site_keycard'] = {
        label = 'Black-Site Tactical Keycard',
        weight = 100,
        stack = false,
        description = 'Biometric security bypass for deep-underground laboratories.',
        client = { image = 'keycard.png' }
    },

    ['kevlar_plate'] = {
        label = 'Titanium Kevlar Plate',
        weight = 2000,
        stack = true,
        description = 'High-tier ballistic insert. Provides +25% Physical Protection.',
        client = { image = 'plate.png' }
    },

    ['tactical_helmet'] = {
        label = 'Ballistic Breach Helmet',
        weight = 3000,
        stack = false,
        description = 'Reinforced tactical headgear. Reduces headshot lethality.',
        client = { image = 'helmet.png' }
    },

    ['smuggling_manifest'] = {
        label = 'Aerial Smuggling Manifest',
        weight = 100,
        stack = false,
        description = 'Coordinates for high-value drop zones and landing strips.',
        client = { image = 'paper.png' }
    },

    ['farm_milk'] = {
        label = 'Organic Heavy Milk',
        weight = 500,
        stack = true,
        description = 'Raw ingredient from livestock. Base for alchemical elixirs.',
        client = { image = 'milk.png' }
    },

    ['farm_egg'] = {
        label = 'Protein-Rich Egg',
        weight = 100,
        stack = true,
        description = 'Harvested from homestead poultry.',
        client = { image = 'egg.png' }
    },

    ['farm_herb'] = {
        label = 'Grapeseed Mystic Herb',
        weight = 50,
        stack = true,
        description = 'A rare flora used in high-tier alchemy.',
        client = { image = 'herb.png' }
    },

    ['elixir_stamina'] = {
        label = 'Elixir of Endless Drive',
        weight = 200,
        stack = true,
        description = 'Provides +50% Stamina regeneration for 10 minutes.',
        client = { image = 'elixir_blue.png' }
    },

    ['elixir_fortune'] = {
        label = 'Elixir of Liquid Fortune',
        weight = 200,
        stack = true,
        description = 'Provides +10% Luck (Fortune) for 15 minutes.',
        client = { image = 'elixir_gold.png' }
    },
}
