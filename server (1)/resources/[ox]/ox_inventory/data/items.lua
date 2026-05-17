return {
    ['hacking_laptop_adapter'] = { label = 'Laptop Hacking Adapter', weight = 200, stack = false, description = 'A physical cable adapter used to connect malicious USB drives to targeted mobile devices.', client = { image = 'usb_adapter.png' } },
    ['custom_business_card'] = { label = 'Business Card', weight = 1, stack = true, description = 'A printed card with contact information.' },
    ['standard_wallet'] = { label = 'Leather Wallet', weight = 100, stack = false, description = 'A standard bi-fold wallet for storing identification and cash.' },
    ['gun_photo'] = { label = 'Weapon Blueprint Photo', weight = 10, stack = false, description = 'A polaroid photo detailing the schematic breakdown of a firearm.', client = { image = 'evidence.png' } },
    ['smartphone'] = { label = 'Smartphone', weight = 200, stack = false, description = 'A modern mobile device. Connects to the local cell towers.', client = { image = 'iphone.png' } },
    ['tactical_phone'] = { label = 'Encrypted Tactical Phone', weight = 250, stack = false, description = 'A hardened mobile device running a secure OS. Immune to standard tracking.', client = { image = 'samsungphone.png' } },
    ['ransom_wrapped'] = {
        label = 'Ransom Wrapped Brick',
        weight = 200,
        stack = true,
        close = true,
        description = 'Premium Ransom drug brick wrapped tightly in dark, soaked blood money.',
        client = {
            image = 'ransom_wrapped.png',
        }
    },
    ['crypto_wallet_card'] = { label = 'Hardware Crypto Wallet', weight = 100, stack = false, description = 'A rugged secure cold storage card. Shows active cryptocurrency balance in metadata.', client = { image = 'crypto_wallet_card.png' } },
    ['security_usb'] = { label = 'Encrypted Security USB', weight = 50, stack = true, description = 'A blank forensic drive. Requires hacking protocols to be flashed.' },
    ['data_pack'] = { label = 'Exfiltrated Data Pack', weight = 100, stack = true, description = 'Encrypted mobile data. Highly valuable to the Syndicate.' },
    ['visa_card'] = { label = 'Visa Credit Card', weight = 10, stack = true, description = 'A standard financial instrument. Linked to your banking application.' },
    ['backpack'] = { label = 'Tactical Backpack', weight = 1000, stack = false, close = true, client = { export = 'zh-oasis-core.useApparel' } },
    
    -- Intrusion & Tagging
    ['encrypted_usb'] = { label = 'Encrypted USB', weight = 50, stack = false, description = 'Contains aggressive hacking protocols for breaking electronic deadbolts and sabotaging CCTV networks.' },
    ['spraypaint'] = { label = 'Spraypaint Can', weight = 300, stack = true, description = 'A can of aerosol paint. Used to tag businesses to disrespect rival gangs. Warning: Highly illegal.' },
    
    -- Heist & Test Items
    ['heist_test_kit'] = { label = 'Tactical Heist Bundle', weight = 0, stack = false, description = 'A crate dropped by drone containing high-tier heist gear.' },
    
    -- Clothing with Price Tags
    ['price_tag_shirt'] = { label = 'Luxury Silk Shirt ($2,500)', weight = 500, stack = false, description = 'Designer shirt with the price tag still attached. Operative status symbol.', client = { export = 'zh-oasis-core.useApparel' }, metadata = { component = 11, drawable = 11, texture = 2 } },
    ['price_tag_pants'] = { label = 'Armored Designer Slacks ($4,200)', weight = 800, stack = false, description = 'Tailored pants with price tag. Offers style and subtle ballistic protection.', client = { export = 'zh-oasis-core.useApparel' }, metadata = { component = 4, drawable = 4, texture = 5 } },
    ['price_tag_shoes'] = { label = 'Carbon Fiber Runners ($1,800)', weight = 400, stack = false, description = 'Lightweight tactical footwear with price tag attached.', client = { export = 'zh-oasis-core.useApparel' }, metadata = { component = 6, drawable = 6, texture = 1 } },
    ['ballistic_helmet'] = { label = 'Elite Ballistic Helmet ($8,500)', weight = 1500, stack = false, description = 'High-grade ballistic protection with matte luxury finish.', client = { export = 'zh-oasis-core.useApparel' }, metadata = { component = 'prop', propId = 0, drawable = 125, texture = 0 } },
    ['gas_mask'] = { label = 'Designer CBRN Mask ($12,000)', weight = 800, stack = false, description = 'Premium grade filtration system for high-end operative safety.', client = { export = 'zh-oasis-core.useApparel' }, metadata = { component = 1, drawable = 46, texture = 0 } },
    ['night_vision_goggles'] = { label = 'Elite Night Vision Optics ($25,000)', weight = 1200, stack = false, description = 'Panoramic night vision optics for low-light dominance.', client = { export = 'zh-oasis-core.useApparel' }, metadata = { component = 'prop', propId = 0, drawable = 116, texture = 0 } },
    ['luxury_wig'] = { label = 'Elite Synthetic Wig ($3,200)', weight = 200, stack = false, description = 'High-end styling for professional operative disguises.', client = { export = 'zh-oasis-core.useApparel' }, metadata = { component = 2, drawable = 10, texture = 1 } },

    
    ['acetone'] = {
        label = 'Acetone',
        weight = 100,
    },

    
    ['acrylic_nails'] = {
        label = 'Elite Acrylic Nails',
        weight = 100,
        description = 'Professional grade acrylic nails for a flawless finish.',
        client = { image = 'nails.png' }
    },

    
    ['adv_fertilizer'] = {
        label = 'Nitrogen-Rich Fertilizer',
        weight = 1000,
        stack = true,
        description = 'Powerful growth stimulant that accelerates plant development.'
    },

    
    ['advancedlockpick'] = {
        label = 'Advanced Lockpick',
        weight = 500,
    },

    
    ['advancedrepairkit'] = {
        label = 'Advanced Repair Kit',
        weight = 4000,
    },

    
    ['aluminum'] = {
        label = 'Aluminium',
        weight = 100,
    },

    
    ['antipatharia_coral'] = {
        label = 'Antipatharia',
        weight = 1000,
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

    
    ['backpack'] = {
        label = 'Nexus Tactical Backpack',
        weight = 500,
        stack = false,
        description = 'A rugged backpack for long-range operations. +15KG Capacity. [VAL: $2,500]',
        client = { image = 'backpack.png' }
    },

    
    ['bandage'] = {
        label = 'Bandage',
        weight = 115,
    },

    
    ['beer'] = {
        label = 'Beer',
        weight = 200,
    },

    
    ['binoculars'] = {
        label = 'Binoculars',
        weight = 800,
    },

    
    ['thermal_goggles'] = { client = { export = 'zh-oasis-core.use_thermal_goggles' }, label = 'Thermal Optics', weight = 500, stack = false, description = 'Experimental thermal vision headgear.', rarity = 'epic' },
    ['signal_jammer'] = { client = { export = 'zh-oasis-core.use_signal_jammer' }, label = 'Signal Scrambler', weight = 1200, stack = true, description = 'Disrupts local communication signals.', rarity = 'rare' },
    ['industrial_charge'] = { label = 'Breaching Charge', weight = 3000, stack = true, description = 'High-yield explosive for structural entry.', rarity = 'rare' },
    ['bio_stim'] = { client = { export = 'zh-oasis-core.use_bio_stim' }, label = 'Adrenaline Stim', weight = 100, stack = true, description = 'Rapid biological recovery serum.', rarity = 'common' },
    ['coca_leaves'] = { label = 'Coca Leaves', weight = 100, stack = true, description = 'Raw leaves for cocaine production.', rarity = 'common' },
    ['ammonia'] = { label = 'Liquid Ammonia', weight = 500, stack = true, description = 'Used for chemical processing.', rarity = 'common' },
    ['chemical_base'] = { label = 'Industrial Chemical Base', weight = 800, stack = true, description = 'Foundational reagent for meth.', rarity = 'rare' },
    ['phenylacetic_acid'] = { label = 'Phenylacetic Acid', weight = 1000, stack = true, description = 'Precursor for methamphetamine.', rarity = 'rare' },
    ['cooking_pot'] = { label = 'Heavy Cooking Pot', weight = 2000, stack = false, description = 'Used for rudimentary cooking.', rarity = 'common' },
    ['aspirin'] = { client = { export = 'zh-oasis-core.use_aspirin' }, label = 'Aspirin', weight = 10, stack = true, description = 'Mild pain relief.', rarity = 'common' },
    ['painkillers'] = { client = { export = 'zh-oasis-core.use_painkillers' }, label = 'Painkillers', weight = 20, stack = true, description = 'Effective analgesics.', rarity = 'common' },
    ['antibiotics'] = { label = 'Antibiotics', weight = 50, stack = true, description = 'Fights bacterial infections.', rarity = 'rare' },
    ['stimulant_extract'] = { label = 'Stimulant Extract', weight = 100, stack = true, description = 'High-purity extract for biological synthesis.', rarity = 'rare' },
    ['empty_capsule'] = { label = 'Empty Capsule', weight = 1, stack = true, description = 'Pharmaceutical grade capsules.', rarity = 'common' },
    ['stim_pill'] = { label = 'Adderall', weight = 10, stack = true, description = 'Pharmaceutical stimulant for rapid tactical focus and recovery.', rarity = 'epic', client = { export = 'zh-oasis-core.use_stim_pill' } },
    ['firstaid_kit'] = { client = { export = 'zh-oasis-core.use_firstaid_kit' }, label = 'First Aid Kit', weight = 1500, stack = true, description = 'Comprehensive trauma kit.', rarity = 'rare' },
    ['armor_plate'] = { label = 'Ceramic Armor Plate', weight = 2000, stack = true, description = 'High-density plate for tactical vests.', rarity = 'rare' },
    ['industrial_motor'] = { label = 'Industrial Motor', weight = 5000, stack = true, description = 'High-torque motor for heavy machinery.', rarity = 'rare' },
    ['aluminum_powder'] = { label = 'Aluminum Powder', weight = 100, stack = true, description = 'Fine metallic powder for incendiaries.', rarity = 'common' },
    ['diamond_tester'] = { label = 'Precision Diamond Tester', weight = 500, stack = false, description = 'A specialized acoustic tester used to verify the diamond density and authenticity of tactical jewelry.', rarity = 'rare', client = { export = 'zh-oasis-core.useDiamondTester' } },
    ['diamond_chain'] = { label = 'Iced-Out Operative Chain', weight = 1000, stack = false, description = 'A heavy platinum chain encrusted with high-clarity diamonds. Emits a visible neural glow.', rarity = 'epic', client = { export = 'zh-oasis-core.useDiamondChain' } },
    ['chameleon_suit'] = { label = 'Chameleon Stealth Rig', weight = 5000, stack = false, description = 'Experimental light-bending fabric that provides extended ghost-protocol invisibility.', rarity = 'legendary', client = { export = 'zh-oasis-core.useChameleon' } },
    ['midas_glove'] = { label = 'Midas Extraction Glove', weight = 1500, stack = false, description = 'Gold-plated kinetic glove that optimizes currency extraction during heists.', rarity = 'legendary', client = { export = 'zh-oasis-core.useMidasGlove' } },
    ['titanium_crowbar'] = { label = 'Titanium Tactical Crowbar', weight = 2000, stack = false, description = 'Indestructible titanium prying tool for high-tier structural breaching.', rarity = 'rare' },
    ['titanium_barrel'] = { label = 'Titanium Rifled Barrel', weight = 1500, stack = false, description = 'High-precision titanium barrel for increased muzzle velocity and heat dissipation.', rarity = 'rare' },
    ['obsidian_blade'] = { label = 'Obsidian Tactical Blade', weight = 500, stack = false, description = 'A volcanic glass blade capable of molecular-level sharpness.', rarity = 'epic' },
    ['neural_compensator'] = { label = 'Neural Recoil Compensator', weight = 300, stack = false, description = 'Cybernetic weapon attachment that synchronizes with the operative to neutralize recoil.', rarity = 'legendary' },
    ['titanium_ore'] = { label = 'Raw Titanium Ore', weight = 1000, stack = true, description = 'Dense, high-strength mineral used in aerospace and tactical manufacturing.', rarity = 'rare' },
    ['gold_ore'] = { label = 'Raw Gold Ore', weight = 1200, stack = true, description = 'A precious metal often found in deep geological veins.', rarity = 'rare' },
    ['obsidian_fragment'] = { label = 'Volcanic Obsidian', weight = 800, stack = true, description = 'Extremely sharp volcanic glass, used for high-tier blade manufacturing.', rarity = 'epic' },
    ['neural_crystal'] = { label = 'Neural Resonance Crystal', weight = 200, stack = true, description = 'A geologically impossible crystal that vibrates with neural static. Used for legendary witchcraft.', rarity = 'legendary' },
    ['wood_plank'] = { label = 'Hardwood Plank', weight = 1000, stack = true, description = 'Structural timber for crafting.', rarity = 'common' },
    ['hacking_usb'] = { label = 'Malicious Hacking USB', weight = 100, stack = true, description = 'Pre-loaded with brute-force bank decryption payloads.', rarity = 'epic' },
    ['tactical_manual'] = { label = 'Neural Grimoire', weight = 1500, stack = false, description = 'An encrypted field manual containing advanced operative combat techniques and neural abilities.', rarity = 'legendary', client = { export = 'zh-oasis-core.useGrimoire' } },
    ['scavenger_pack'] = { label = 'Scavenger Rucksack', weight = 2000, stack = false, description = 'Industrial-grade rucksack that optimizes resource storage and harvesting yields.', rarity = 'epic', client = { export = 'zh-oasis-core.useScavengerPack' } },
    ['encrypted_laptop'] = { label = 'Encrypted Tactical Laptop', weight = 3000, stack = false, description = 'Mobile workstation for remote network intrusion and surveillance management.', rarity = 'legendary', client = { export = 'zh-oasis-core.useLaptop' } },
    ['grapple_gun'] = { label = 'Pneumatic Grapple Gun', weight = 2500, stack = false, description = 'High-tension cable launcher for scaling vertical city infrastructure.', rarity = 'epic', client = { export = 'zh-oasis-core.useGrappleGun' } },
    ['emp_grenade'] = { label = 'EMP Disruptor Grenade', weight = 500, stack = true, description = 'Generates a localized electromagnetic pulse to disable vehicles and electronics.', rarity = 'epic' },
    ['trauma_kit'] = { label = 'Advanced Trauma Manifest', weight = 2000, stack = false, description = 'High-fidelity medical kit for full biometric restoration and injury patching.', rarity = 'epic', client = { export = 'zh-oasis-core.useTraumaKit' } },
    ['advanced_drone'] = { label = 'Wraith Recon Drone', weight = 4000, stack = false, description = 'Heavy-duty drone with integrated thermal sensors and extended flight manifest.', rarity = 'legendary', client = { export = 'zh-oasis-core.useAdvancedDrone' } },
    ['tactical_watch'] = { label = 'OASIS Smart-Watch', weight = 100, stack = false, description = 'Tactical terminal that synchronizes with city infrastructure to monitor law enforcement activity.', rarity = 'epic', client = { export = 'zh-oasis-core.useTacticalWatch' } },
    ['neural_link'] = { label = 'Neural Interface Link', weight = 100, stack = false, description = 'Cybernetic implant that synchronizes with local networks to accelerate hacking.', rarity = 'legendary', client = { export = 'zh-oasis-core.useNeuralLink' } },
    ['thermal_boots'] = { label = 'Thermal Compression Boots', weight = 1000, stack = false, description = 'Advanced footwear that optimizes oxygen flow and stamina recovery.', rarity = 'epic', client = { export = 'zh-oasis-core.useThermalBoots' } },
    ['chemical_mask'] = { label = 'Industrial Chemical Mask', weight = 500, stack = false, description = 'Protects against toxic chemical fumes and biological agents.', rarity = 'rare' },
    ['nvg_goggles'] = { label = 'Night Vision Optics', weight = 800, stack = false, description = 'Enhanced low-light visualization for nocturnal operations.', rarity = 'epic', client = { export = 'zh-oasis-core.useNVG' } },
    ['radio_bug'] = { label = 'Encrypted Radio Bug', weight = 50, stack = true, description = 'Microscopic transmitter for covert network interception.', rarity = 'rare' },
    ['signal_scrambler'] = { label = 'Signal Scrambler', weight = 1200, stack = true, description = 'Disrupts local communication signals and electronic devices.', rarity = 'rare' },
    ['armor_repair_kit'] = { label = 'Tactical Armor Repair Kit', weight = 1500, stack = true, description = 'Industrial resin and ceramic patches for field-repairing ballistic vests.', rarity = 'rare', client = { export = 'zh-oasis-core.useArmorKit' } },
    ['zipties'] = { label = 'Heavy-Duty Zipties', weight = 50, stack = true, description = 'Industrial strength nylon restraints for securing hostiles.', rarity = 'common' },
    ['body_bag'] = { label = 'Bio-Hazard Body Bag', weight = 1000, stack = true, description = 'Reinforced containment bag for exfiltrating... anatomical assets.', rarity = 'common' },
    ['tactical_flare'] = { label = 'Phosphorus Flare', weight = 200, stack = true, description = 'High-intensity emergency signal for exfiltration markers.', rarity = 'common' },
    ['weapon_flashlight'] = { label = 'Tactical Flashlight Mod', weight = 300, stack = true, description = 'Weapon-mounted illumination module.', rarity = 'rare' },
    ['bio_scanner'] = { label = 'Tactical Bio-Scanner', weight = 300, stack = false, description = 'Handheld sensor for monitoring life signs and biometric integrity.', rarity = 'rare' },
    ['grip_gloves'] = { label = 'Precision Grip Gloves', weight = 200, stack = false, description = 'Specialized high-friction gloves. Increases efficiency in placing incendiaries and handling bulk currency exfiltration.', rarity = 'epic', client = { export = 'zh-oasis-core.useGripGloves' } },
    ['reinforced_gloves'] = { label = 'Reinforced Work Gloves', weight = 200, stack = false, description = 'High-grip gloves that improve manual labor efficiency.', rarity = 'rare', client = { export = 'zh-oasis-core.useReinforcedGloves' } },
    ['running_shoes'] = { label = 'Elite Sprint Trainers', weight = 500, stack = false, description = 'Lightweight shoes designed for maximum operational speed.', rarity = 'rare', client = { export = 'zh-oasis-core.useRunningShoes' } },
    ['heavy_rope'] = { label = 'Industrial Tow Rope', weight = 2000, stack = true, description = 'High-tensile steel-reinforced rope.', rarity = 'rare' },
    ['tactical_hatchet'] = { label = 'Tactical Hatchet', weight = 1500, stack = false, description = 'High-carbon steel hatchet for forestry and combat.', rarity = 'common', client = { export = 'zh-oasis-core.use_hatchet' } },
    ['shovel'] = { label = 'Industrial Shovel', weight = 3000, stack = false, description = 'Used for excavation and... other dark tasks.', rarity = 'common', client = { export = 'zh-oasis-core.use_shovel' } },
    ['clay'] = { label = 'Raw Clay', weight = 500, stack = true, description = 'Malleable earth for pottery.', rarity = 'common' },
    ['organic_compost'] = { label = 'Organic Compost', weight = 1000, stack = true, description = 'High-nutrient soil additive.', rarity = 'common' },
    ['butane_canister'] = { label = 'Butane Canister', weight = 500, stack = true, description = 'Fuel for blowtorches and industrial tools.', rarity = 'common' },
    ['industrial_wire'] = { label = 'Industrial Wire', weight = 100, stack = true, description = 'High-tensile copper wiring.', rarity = 'common' },
    ['empty_canister'] = { label = 'Empty Fuel Canister', weight = 1000, stack = true, description = 'Used for siphoning and transporting volatile liquids.', rarity = 'common' },
    ['hacking_software'] = { label = 'Malware Payload', weight = 100, stack = true, description = 'Raw encrypted software for cyber-warfare.', rarity = 'rare' },
    ['ceramic_powder'] = { label = 'Ceramic Powder', weight = 500, stack = true, description = 'Used for hardening tactical gear.', rarity = 'rare' },
    ['battery'] = { label = 'High-Capacity Battery', weight = 200, stack = true, description = 'Power source for handheld electronics.', rarity = 'common' },
    ['tactical_radio'] = { label = 'Encrypted Radio', weight = 500, stack = false, description = 'Military-grade comms with frequency hopping.', rarity = 'epic' },
    ['siphon_hose'] = { label = 'Siphon Hose', weight = 300, stack = true, description = 'Standard hose for fuel exfiltration.', rarity = 'common' },
    ['gps_tracker'] = { label = 'Magnetic GPS Tracker', weight = 200, stack = true, description = 'Can be attached to vehicles for long-range tracking.', rarity = 'rare' },
    ['drone_controller'] = { label = 'Tactical Drone Controller', weight = 800, stack = false, description = 'Handheld terminal for drone exfiltration.', rarity = 'epic' },
    ['weapon_suppressor'] = { label = 'Tactical Suppressor', weight = 500, stack = true, description = 'Reduces muzzle flash and acoustic signature.', rarity = 'epic' },
    ['iron_oxide'] = { label = 'Iron Oxide', weight = 100, stack = true, description = 'Rust-based oxidant for thermite.', rarity = 'common' },
    ['thermite'] = { label = 'Thermite Charge', weight = 1000, stack = true, description = 'High-temperature incendiary for structural melting.', rarity = 'epic' },
    ['laboratory_glassware'] = { label = 'Laboratory Glassware', weight = 1500, stack = false, description = 'High-precision glass for chemical synthesis.', rarity = 'rare' },
    ['encrypted_data_drive'] = { label = 'Encrypted SSD', weight = 200, stack = true, description = 'Contains high-value corporate telemetry.', rarity = 'rare' },
    ['steel_refined'] = { label = 'Refined Steel Ingots', weight = 1000, stack = true, description = 'High-purity steel used for tactical crafting.' },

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

    
    ['black_money'] = {
        label = 'Blood Money',
        client = { 
            undroppable = true,
            prop = 'prop_anim_cash_pile_01',
            image = 'black_money.png'
        },
        description = 'Currency harvested from dead players. Usable in select stores. Requires 15m Wash for full clean.'
    },

    
    ['black_site_keycard'] = {
        label = 'Black-Site Tactical Keycard',
        weight = 100,
        stack = false,
        description = 'Biometric security bypass for deep-underground laboratories.',
        client = { image = 'keycard.png' }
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

    
    ['blunt'] = {
        label = 'Heavy Blunt',
        weight = 20,
        stack = false,
        client = { prop = 'prop_cigar_02' }
    },

    
    ['brake_fluid'] = {
        label = 'Dot-4 Brake Fluid',
        weight = 300,
        description = 'Essential fluid for maintaining braking response and safety.',
        client = { image = 'brake_fluid.png' }
    },

    
    ['brake_pads'] = {
        label = 'Ceramic Brake Pads',
        weight = 2000,
        stack = true,
        description = 'Racing-grade ceramic pads to restore stopping power after sabotage.',
        client = { image = 'brake_pads.png' }
    },

    
    ['briefcase'] = {
        label = 'Executive Briefcase',
        weight = 800,
        stack = false,
        description = 'A secure case for sensitive documents. [VAL: $1,200]',
        client = { image = 'briefcase.png' }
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

    
    ['business_card'] = {
        label = 'Business Card',
        stack = true,
        client = { prop = 'p_ld_id_card_01' }
    },

    
    ['car_battery'] = {
        label = 'Industrial Car Battery',
        weight = 5000,
        stack = false,
        description = 'A heavy-duty lead-acid battery for vehicle ignition systems.',
        client = { image = 'battery.png' }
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

    
    ['cash_briefcase'] = {
        label = 'Elite Cash Briefcase FIXED',
        weight = 5000,
        stack = false,
        description = 'A heavy, reinforced briefcase filled with high-denomination currency and clandestine loot.',
        client = { 
            image = 'briefcase.png',
            model = `prop_cash_case_01`
        }
    },

    
    ['checkbook'] = {
        label = 'Premium Leather Checkbook',
        weight = 500,
        description = 'A high-status financial tool for elite wire transfers and business deals.',
        client = { image = 'checkbook.png' }
    },

    
    ['chem_suit'] = {
        label = 'Industrial Hazmat Suit',
        weight = 3000,
        stack = false,
        description = 'Protective gear that significantly reduces the risk of chemical accidents.'
    },

    
    ['cleaningkit'] = {
        label = 'Cleaning Kit',
        weight = 500,
    },

    
    ['clothing'] = {
        label = 'Clothing',
        consume = 0,
    },

    ['clothing_hat'] = { label = 'Accessory', weight = 500, client = { export = 'zh-oasis-core.useApparel' } },

    ['clothing_mask'] = { label = 'Mask', weight = 500, client = { export = 'zh-oasis-core.useApparel' } },

    ['clothing_pants'] = { label = 'Designer Pants', weight = 1000, client = { export = 'zh-oasis-core.useApparel' } },

    ['clothing_shoes'] = { label = 'Luxury Shoes', weight = 1000, client = { export = 'zh-oasis-core.useApparel' } },
    
    ['clothing_top'] = { label = 'Premium Top', weight = 1000, client = { export = 'zh-oasis-core.useApparel' } },

    
    ['starter_clothing'] = { label = 'Thrifted Apparel', weight = 1000, stack = true, description = 'Basic garments found in a donation bin. Can be sold at thrift shops.' },

    
    ['coca_leaf'] = {
        label = 'Coca Leaf',
        weight = 40,
    },

    
    ['coca_seed'] = {
        label = 'Coca Seed',
        weight = 10,
        client = {
            export = 'zh-druglab.useCocaSeed'
        }
    },

    
    ['cocaine_bench'] = {
        label = 'Cocaine Processing Table',
        weight = 60000,
        client = { prop = 'prop_coke_cut_01' }
    },

    
    ['coffee'] = {
        label = 'Coffee',
        weight = 200,
    },

    
    ['coke_baggy'] = {
        label = 'Cocaine Baggy',
        weight = 20,
    },

    
    ['coke_brick'] = {
        label = 'Coke Brick',
        weight = 2000,
    },

    
    ['coke_small_brick'] = {
        label = 'Coke Package',
        weight = 1000,
    },

    
    ['cokebaggy'] = {
        label = 'Bag of Coke',
        weight = 100,
    },

    
    ['common_kicks'] = {
        label = 'Standard Street Kicks',
        weight = 500,
        description = 'Basic street shoes. No tactical advantage.',
        client = { image = 'shoes_common.png' }
    },

    
    ['coolant_can'] = {
        label = 'Engine Coolant',
        weight = 1000,
        description = 'Prevents engine overheating during high-performance driving.',
        client = { image = 'coolant.png' }
    },

    
    ['copper'] = {
        label = 'Copper',
        weight = 100,
    },

    
    ['counterfeit_press'] = {
        label = 'Industrial Money Press',
        weight = 80000,
        client = { prop = 'prop_print_press_01' }
    },

    
    ['crack_baggy'] = {
        label = 'Crack Baggy',
        weight = 100,
    },

    
    ['crafting_bench_elite'] = {
        label = 'Elite Assembly Station',
        weight = 50000,
        stack = false,
        client = { prop = 'prop_lab_bench_01' }
    },

    ['heavy_crate'] = {
        label = 'Heavy Industrial Crate',
        weight = 25000,
        description = 'A reinforced crate for bulk transport. Can be tossed and used as cover.',
    },

    ['industrial_tire'] = {
        label = 'Industrial Vehicle Tire',
        weight = 15000,
        description = 'A heavy-duty tire. Can be tossed or used to create temporary obstacles.',
    },

    
    ['crafting_bench_standard'] = {
        label = 'Standard Crafting Bench',
        weight = 35000,
        stack = false,
        client = { prop = 'prop_tool_bench_02' }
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

    
    ['crypto_wallet_card'] = {
        label = 'Crypto Wallet Card',
        weight = 10,
        stack = false,
        description = 'A hardware wallet loaded with Oasis crypto. Can be skimmed with a CRYPTO_HACK USB program.',
        client = { image = 'crypto_card.png' }
    },

    
    ['cryptostick'] = {
        label = 'Crypto Stick',
        weight = 100,
    },

    
    ['custom_chain'] = {
        label = 'Custom Jewelry',
        weight = 500,
        stack = false,
        description = 'A uniquely designed piece of jewelry.'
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

    
    ['cyber_v3_sneakers'] = {
        label = 'Cyber V3 Hyper-Kicks',
        weight = 300,
        description = 'Experimental hyper-sneakers. Boosts movement speed by 30% and reduces stamina drain.',
        client = { image = 'shoes_elite.png' }
    },

    
    ['decrypted_notes'] = {
        label = 'Decrypted Intelligence Logs',
        weight = 100,
        stack = false,
        description = 'A collection of encrypted notes and memos exfiltrated from a target mobile device.',
        client = { image = 'paper.png' }
    },

    
    ['dendrogyra_coral'] = {
        label = 'Dendrogyra',
        weight = 1000,
    },

    
    ['designer_perfume'] = {
        label = 'Oasis Signature Scent',
        weight = 200,
        description = 'A luxurious fragrance that lingers in the air.',
        client = { image = 'perfume.png' }
    },

    
    ['diamond_chain'] = {
        label = 'Syndicate Diamond Chain',
        weight = 500,
        stack = false,
        description = 'An iced-out diamond chain for elite members. [VAL: $150,000]',
        client = { image = 'diamond_chain.png' }
    },

    
    ['diamond_ore'] = {
        label = 'Raw Diamond Ore',
        weight = 200,
        stack = true,
        description = 'Extremely rare raw diamond crystal.',
        client = { image = 'diamond_ore.png' }
    },

    
    ['diamond_ring'] = {
        label = 'Diamond',
        weight = 1500,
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

    
    ['diving_fill'] = {
        label = 'Diving Tube',
        weight = 3000,
    },

    
    ['diving_gear'] = {
        label = 'Diving Gear',
        weight = 30000,
    },

    
    ['drill'] = {
        label = 'Drill',
        weight = 5000,
    },

    
    ['drill_diamond'] = {
        label = 'Diamond-Tipped Drill',
        weight = 5000,
        stack = false,
        description = 'An elite drill capable of penetrating reinforced titanium plating.'
    },

    
    ['drill_standard'] = {
        label = 'Standard Steel Drill',
        weight = 4000,
        stack = false,
        description = 'A reliable industrial drill for basic safe and vault doors.'
    },

    
    ['driver_license'] = {
        label = 'Drivers License',
    },

    
    ['drug_lab_bench'] = {
        label = 'Portable Laboratory Bench',
        weight = 15000,
        stack = false,
        description = 'Industrial-grade equipment for high-purity narcotics synthesis. Requires secure interior.',
        client = { image = 'bench.png' }
    },

    
    ['dufflebag'] = {
        label = 'Industrial Dufflebag',
        weight = 1000,
        stack = false,
        description = 'High-capacity storage for narcotics and heist loot. [VAL: $5,000]',
        client = { image = 'dufflebag.png' }
    },

    
    ['electronic_scrap'] = {
        label = 'Electronic Scrap',
        weight = 100,
        stack = true,
        client = { prop = 'prop_component_01' }
    },

    
    ['electronickit'] = {
        label = 'Electronic Kit',
        weight = 500,
    },

    
    ['elixir_fortune'] = {
        label = 'Elixir of Liquid Fortune',
        weight = 200,
        stack = true,
        description = 'Provides +10% Luck (Fortune) for 15 minutes.',
        client = { image = 'elixir_gold.png' }
    },

    
    ['elixir_stamina'] = {
        label = 'Elixir of Endless Drive',
        weight = 200,
        stack = true,
        description = 'Provides +50% Stamina regeneration for 10 minutes.',
        client = { image = 'elixir_blue.png' }
    },

    
    ['empty_baggy'] = {
        label = 'Empty Baggy',
        weight = 5,
    },

    
    ['empty_can'] = {
        label = 'Industrial Empty Canister',
        weight = 1500,
        stack = false,
        description = 'A 25L heavy-duty empty Jerry can.',
        client = { image = 'can_empty.png' }
    },

    
    ['empty_evidence_bag'] = {
        label = 'Empty Evidence Bag',
        weight = 200,
    },

    
    ['empty_weed_bag'] = {
        label = 'Empty Weed Bag',
        weight = 0,
    },

    
    ['enc_radio'] = {
        label = 'Encrypted Radio',
        weight = 500,
        stack = false,
        description = 'Bypasses local emergency frequencies, reducing the risk of being spotted.'
    },

    
    ['engine_oil'] = {
        label = 'Synthetic Engine Oil',
        weight = 1000,
        stack = true,
        description = 'High-performance synthetic oil for high-RPM organization vehicles.',
        client = { image = 'oil.png' }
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

    
    ['farm_milk'] = {
        label = 'Organic Heavy Milk',
        weight = 500,
        stack = true,
        description = 'Raw ingredient from livestock. Base for alchemical elixirs.',
        client = { image = 'milk.png' }
    },

    
    ['fertilizer'] = {
        label = 'Plant Fertilizer',
        weight = 80,
    },

    
    ['filled_evidence_bag'] = {
        label = 'Filled Evidence Bag',
        weight = 200,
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

    
    ['firstaid'] = {
        label = 'First Aid',
        weight = 2500,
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

    
    ['fishing_treasure'] = {
        label = 'Sunken Treasure Box',
        weight = 5000,
        client = { prop = 'prop_box_tea01a' },
        description = 'A rusted, barnacle-covered box. Might contain something valuable.'
    },

    
    ['food_crate_bulk'] = {
        label = 'Bulk Ingredient Crate',
        weight = 15000,
        description = 'A heavy industrial crate filled with high-grade restaurant ingredients.',
        client = { image = 'crate_food.png' }
    },

    
    ['garbage'] = {
        label = 'Garbage',
    },

    
    ['gatecrack'] = {
        label = 'Gatecrack',
        weight = 1000,
    },

    
    ['glass'] = {
        label = 'Glass',
        weight = 100,
    },

    
    ['glass_bottle'] = {
        label = 'Empty Bottle',
        weight = 200,
        client = { prop = 'prop_wine_bot_01' }
    },

    
    ['gold_chain'] = {
        label = 'Oasis Gold Chain',
        weight = 500,
        stack = false,
        description = 'A solid 24k gold handcrafted chain. [VAL: $50,000]',
        client = { image = 'gold_chain.png' }
    },

    
    ['gold_ore'] = {
        label = 'Raw Gold Ore',
        weight = 1000,
        stack = true,
        description = 'Unrefined gold extracted from natural rock.',
        client = { image = 'gold_ore.png' }
    },

    
    ['gold_scrap'] = {
        label = 'Raw Gold Scrap',
        weight = 500,
        description = 'High-purity gold recovered from electronic recycling or jewelry.',
        client = { prop = 'prop_gold_bar' }
    },

    
    ['goldbar'] = {
        label = 'Gold Bar',
        weight = 1500,
    },

    
    ['goldchain'] = {
        label = 'Golden Chain',
        weight = 1500,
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

    
    ['gps_tracker'] = {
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

    
    ['grape'] = {
        label = 'Grape',
        weight = 10,
    },

    
    ['grapejuice'] = {
        label = 'Grape Juice',
        weight = 200,
    },

    
    ['group_vest'] = {
        label = 'Kevlar Tactical Vest',
        weight = 5000,
        stack = false,
        description = 'Heavy-duty body armor used by elite criminal organizations.'
    },

    
    ['guide_cyber'] = {
        label = 'Cyber Warfare Protocol',
        weight = 500,
        stack = false,
        description = 'Advanced techniques for Hacking, Siphoning, and Interception.',
        client = { image = 'book_blue.png' }
    },

    
    ['guide_industrial'] = {
        label = 'Industrial Operations Manual',
        weight = 500,
        stack = false,
        description = 'Full details on Mining, Refinement, and Warehouse Management.',
        client = { image = 'book_orange.png' }
    },

    
    ['guide_tactical'] = {
        label = 'Tactical Heist Almanac',
        weight = 500,
        stack = false,
        description = 'A complete guide to Store Robberies, Heists, and Asset Seizure.',
        client = { image = 'book_red.png' }
    },

    
    ['gun_barrel'] = {
        label = 'Precision Rifled Barrel',
        weight = 1500,
        client = { prop = 'w_at_ar_barrel_01' }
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

    
    ['gym_membership'] = {
        label = 'Oasis Gym Pass',
        weight = 10,
        stack = false,
        description = 'Unlimited access to city-wide fitness centers. [VAL: $250]',
        client = { image = 'gym_pass.png' }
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

    
    ['hacking_usb'] = {
        label = 'NFC Hacking USB',
        weight = 100,
        stack = true,
        description = 'A specialized USB drive capable of proximity-based mobile breaches and data exfiltration.',
        client = { image = 'usb_hardware.png' }
    },

    
    ['handcuffs'] = {
        label = 'Handcuffs',
        weight = 200,
    },

    -- ============================================================================
    -- ZH-DRUGLAB ITEMS
    -- ============================================================================,

    
    ['harness'] = {
        label = 'Harness',
        weight = 200,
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

    
    ['id_card'] = {
        label = 'Identification Card',
        client = { prop = 'p_ld_id_card_01' }
    },

    
    ['ifaks'] = {
        label = 'Individual First Aid Kit',
        weight = 2500,
    },

    
    ['iron'] = {
        label = 'Iron',
        weight = 100,
    },

    
    ['jammer'] = {
        label = 'Radio Jammer',
        weight = 10000,
        allowArmed = true,
        client = {
            event = 'mm_radio:client:usejammer'
        }
    },

    
    ['jerry_can'] = {
        label = 'Jerrycan',
        weight = 3000,
    },

    
    ['jewelry_box'] = {
        label = 'Jewelry Box',
        weight = 500,
        stack = true,
        description = 'A box filled with various jewelry pieces.'
    },

    
    ['jewelry_safe'] = {
        label = 'High-Security Safe',
        weight = 55000,
        client = { prop = 'p_v_43_safe_s' }
    },

    
    ['joint'] = {
        label = 'Hand-Rolled Joint',
        weight = 10,
        stack = false,
        client = { prop = 'p_cs_joint_02' }
    },

    
    ['kevlar_plate'] = {
        label = 'Titanium Kevlar Plate',
        weight = 2000,
        stack = true,
        description = 'High-tier ballistic insert. Provides +25% Physical Protection.',
        client = { image = 'plate.png' }
    },

    
    ['keyfob_cloner'] = {
        label = 'Rolling-Code Signal Cloner',
        weight = 800,
        stack = false,
        description = 'Advanced bypass for modern vehicle security systems.',
        client = { image = 'cloner.png' }
    },

    
    ['kitchen_hardware'] = {
        label = 'Industrial Kitchen Kit',
        weight = 10000,
        description = 'Professional-grade ovens, mixers, and prep stations for industrial kitchens.',
        client = { image = 'kitchen.png' }
    },

    
    ['lab_equipment'] = {
        label = 'Lab Equipment',
        weight = 200,
        client = {
            export = 'zh-druglab.useLabEquipment'
        }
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

    
    ['laser_cutter'] = {
        label = 'Plasma Laser Cutter',
        weight = 3000,
        stack = false,
        description = 'State-of-the-art silent entry tool for high-security glass and electronics.'
    },

    
    ['lawyerpass'] = {
        label = 'Lawyer Pass',
    },

    
    ['lighter'] = {
        label = 'Industrial Lighter',
        weight = 100,
        client = { prop = 'prop_lighter_01' }
    },

    
    ['lighter_fluid'] = {
        label = 'Lighter Fluid',
        weight = 500,
        client = { prop = 'prop_bottle_01' }
    },

    
    ['lithium'] = {
        label = 'Lithium Strip',
        weight = 20,
    },

    
    ['lockpick'] = {
        label = 'Lockpick',
        weight = 160,
    },

    
    ['luxury_art'] = {
        label = 'Valuable Artwork',
        weight = 15000,
        client = { prop = 'prop_oil_canvas_01' }
    },

    
    ['luxury_wig'] = {
        label = 'Premium Lace-Front Wig',
        weight = 500,
        description = 'A high-end, human-hair wig for elite identity changes.',
        client = { image = 'wig.png' }
    },

    
    ['makeup_kit'] = {
        label = 'Pro Contour Palette',
        weight = 300,
        description = 'A high-fidelity makeup kit for tactical facial adjustment.',
        client = { image = 'makeup.png' }
    },

    
    ['master_keycard'] = {
        label = 'Master Keycard',
        weight = 50,
        stack = false,
        description = 'A high-level encrypted keycard that bypasses residential locks.'
    },

    
    ['mastercard'] = {
        label = 'Syndicate Mastercard',
        weight = 50,
        stack = false,
        description = 'A high-tier credit card linked to organization offshore accounts.',
        client = { image = 'mastercard.png' }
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

    
    ['metal_scrap'] = {
        label = 'Metal Scrap',
        weight = 500,
        stack = true,
        client = { prop = 'prop_cs_scrap_01' }
    },

    
    ['meth'] = {
        label = 'Methamphetamine',
        weight = 100,
    },

    
    ['meth_baggy'] = {
        label = 'Crystal Meth Baggy',
        weight = 20,
    },

    
    ['meth_lab'] = {
        label = 'Methamphetamine Lab',
        weight = 75000,
        client = { prop = 'prop_meth_setup_01' }
    },

    
    ['money'] = {
        label = 'Money',
        client = { 
            undroppable = true,
            prop = 'prop_cash_pile_01',
            image = 'cash.png'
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

    
    ['nexus_runners'] = {
        label = 'Nexus Velocity Runners',
        weight = 400,
        description = 'High-performance running shoes. Boosts movement speed by 15%.',
        client = { image = 'shoes_rare.png' }
    },

    
    ['nitrous'] = {
        label = 'Nitrous',
        weight = 1000,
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

    
    ['oxy'] = {
        label = 'Oxycodone',
        weight = 100,
    },

    
    ['painkillers'] = { client = { export = 'zh-oasis-core.use_painkillers' },
        label = 'Painkillers',
        weight = 400,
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

    
    ['paperbag'] = {
        label = 'Paper Bag',
        weight = 1,
        stack = false,
        close = false,
        consume = 0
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

    
    ['phone'] = {
        label = 'Elite Smartphone',
        weight = 500,
        stack = false,
        description = 'A high-end smartphone for communication and underworld operations.',
        client = { image = 'phone.png' }
    },

    
    ['phone_emerald'] = {
        label = 'Ransom Elite: Emerald Green',
        weight = 500,
        stack = false,
        description = 'A vibrant, custom-tuned smartphone for those who demand visual excellence.',
        client = { image = 'phone_green.png' }
    },

    
    ['phone_gold'] = {
        label = 'Ransom Elite: Oasis Gold',
        weight = 500,
        stack = false,
        description = 'A limited-edition smartphone featuring an 18k gold-plated frame and elite encryption.',
        client = { image = 'phone_gold.png' }
    },

    
    ['phone_ice'] = {
        label = 'Ransom Elite: Glacial White',
        weight = 500,
        stack = false,
        description = 'A premium smartphone with a frosted-glass finish and high-fidelity display.',
        client = { image = 'phone_white.png' }
    },

    
    ['phone_interceptor'] = {
        label = 'GSM Packet Sniffer',
        weight = 500,
        stack = false,
        description = 'Tactical hardware for intercepting cellular frequencies.',
        client = { image = 'interceptor.png' }
    },

    
    ['phone_obsidian'] = {
        label = 'Ransom Elite: Obsidian Black',
        weight = 500,
        stack = false,
        description = 'A sleek, tactical smartphone designed for stealth and high-stakes operations.',
        client = { image = 'phone_black.png' }
    },

    
    ['phone_tracker'] = {
        label = 'Phone Signal Triangulator',
        weight = 500,
        stack = false,
        description = 'An advanced handheld device used to intercept and triangulate target mobile signals.',
        client = { image = 'phone_tracker.png' }
    },

    ['key_fob'] = {
        label = 'Blank Tactical Fob',
        weight = 100,
        stack = true,
        description = 'A programmable proximity fob used for bypassing electronic locks on mailboxes and vending machines.',
        client = { image = 'keyfob.png' }
    },

    ['signal_scanner'] = {
        label = 'Signal Interceptor',
        weight = 400,
        stack = false,
        description = 'A high-frequency scanner used to clone rolling codes for vehicle entry and ATM bypasses.',
        client = { image = 'scanner.png' }
    },

    
    ['pickaxe'] = {
        label = 'Industrial Pickaxe',
        weight = 5000,
        stack = false,
        description = 'Heavy-duty steel tool for resource extraction. [VAL: $750]',
        client = { image = 'pickaxe.png' }
    },

    
    ['pistol_frame'] = {
        label = 'Steel Pistol Frame',
        weight = 2000,
        client = { prop = 'w_pi_pistol_mag1' }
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

    
    ['plastic'] = {
        label = 'Plastic',
        weight = 100,
    },

    
    ['plastic_scrap'] = {
        label = 'Plastic Scrap',
        weight = 200,
        stack = true,
        client = { prop = 'prop_cs_plastic_01' }
    },

    
    ['precursor_a'] = {
        label = 'Chemical Precursor A',
        weight = 1000,
        stack = true,
        description = 'Highly volatile chemical base. Needs a stabilizer.'
    },

    
    ['precursor_b'] = {
        label = 'Stabilizing Solvent B',
        weight = 1000,
        stack = true,
        description = 'Used to stabilize volatile chemical bases.'
    },

    
    ['pseudoephedrine'] = {
        label = 'Pseudoephedrine',
        weight = 30,
    },

    
    ['pure_meth'] = {
        label = 'Pure Methamphetamine',
        weight = 20,
        stack = true,
        description = 'High-purity blue crystal methamphetamine.'
    },

    
    ['pure_ransom'] = {
        label = 'Purified Ransom Liquid',
        weight = 300,
        description = 'The refined, concentrated form of Ransom.',
        client = { image = 'ransom_pure.png' }
    },

    ['pokemon_pack'] = {
        label = 'Oasis TCG: Booster Pack',
        weight = 100,
        stack = true,
        description = 'Contains 5 randomized Pokemon trading cards. Will you find a Holographic?',
        client = { 
            image = 'pokemon_pack.png',
            usetime = 2500,
            anim = { dict = 'mp_arresting', clip = 'a_uncuff' }
        }
    },

    ['pokemon_card'] = {
        label = 'Pokemon Card',
        weight = 10,
        stack = false,
        description = 'A collectible trading card.',
        client = { 
            image = 'pokemon_card.png',
            event = 'zh-pokemon-cards:client:viewCard'
        }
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

    
    ['radiocell'] = {
        label = 'AAA Cells',
        weight = 1000,
        stack = true,
        allowArmed = true,
        client = {
            event = 'mm_radio:client:recharge'
        }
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

    
    ['ransom_base'] = {
        label = 'Raw Ransom Compound',
        weight = 500,
        description = 'A volatile chemical base for the synthetic drug Ransom.',
        client = { image = 'ransom_base.png' }
    },

    
    ['ransom_drug'] = {
        label = 'Ransom',
        weight = 100,
        stack = true,
        description = 'A premium ultra-potent narcotic. Extremely high street value. Can ONLY be sold by concealing the transaction inside blood money Ã¢â‚¬â€ no clean sale is possible.',
        client = { image = 'ransom_drug.png' }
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

    
    ['recipe_book_elite'] = {
        label = 'The Syndicate Cookbook',
        weight = 500,
        stack = false,
        description = 'A collection of high-tier recipes. Reading this provides knowledge on tactical meal preparation.',
        client = { image = 'recipe_book.png' }
    },

    
    ['repairkit'] = {
        label = 'Repair Kit',
        weight = 2500,
    },

    
    ['restaurant_license'] = {
        label = 'Commercial Food License',
        weight = 100,
        description = 'A legal permit required to operate a commercial restaurant or bar.',
        client = { image = 'license.png' }
    },

    
    ['rolex'] = {
        label = 'Golden Watch',
        weight = 1500,
    },

    
    ['rolling_paper'] = {
        label = 'Rolling Papers',
        weight = 50,
        stack = true,
        client = { prop = 'prop_cigar_pack_01' }
    },

    
    ['rubber'] = {
        label = 'Rubber',
        weight = 100,
    },

    
    ['sandwich'] = {
        label = 'Sandwich',
        weight = 200,
    },

    
    ['screwdriverset'] = {
        label = 'Screwdriver Set',
        weight = 500,
    },

    
    ['security_card_01'] = {
        label = 'Security Card A',
        weight = 100,
    },

    
    ['security_card_02'] = {
        label = 'Security Card B',
        weight = 100,
    },

    
    ['server_rack'] = {
        label = 'Industrial Server Rack',
        weight = 75000,
        client = { prop = 'prop_host_rack_01' }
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

    
    ['signal_jammer'] = { client = { export = 'zh-oasis-core.use_signal_jammer' },
        label = 'Signal Jammer',
        weight = 800,
        stack = true,
        description = 'An electronic device that disrupts radio and alarm frequencies.'
    },

    
    ['silver_scrap'] = {
        label = 'Raw Silver Scrap',
        weight = 500,
        client = { prop = 'prop_silver_bar' }
    },

    
    ['siphon_tube'] = {
        label = 'Tactical Siphon Tube',
        weight = 200,
        stack = true,
        description = 'A high-grade rubber tube for manual fuel transfer.',
        client = { image = 'siphon_tube.png' }
    },

    
    ['small_tv'] = {
        label = 'Small TV',
        weight = 100,
    },

    
    ['smg_frame'] = {
        label = 'Reinforced SMG Receiver',
        weight = 4000,
        client = { prop = 'w_sb_smg_mag1' }
    },

    
    ['smuggling_manifest'] = {
        label = 'Aerial Smuggling Manifest',
        weight = 100,
        stack = false,
        description = 'Coordinates for high-value drop zones and landing strips.',
        client = { image = 'paper.png' }
    },

    
    ['speaker'] = {
        label = 'Portable Speaker',
        weight = 1500,
        stack = true,
        description = 'A high-fidelity portable speaker. Can be used to broadcast audio in the area.',
        client = { image = 'speaker.png' }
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

    
    ['steel'] = {
        label = 'Steel',
        weight = 100,
    },

    
    ['stickynote'] = {
        label = 'Sticky Note',
        weight = 0,
    },

    
    ['stolen_laptop'] = {
        label = 'Gaming Laptop',
        weight = 1500,
        stack = false,
        description = 'A sleek laptop, likely contains valuable data.'
    },

    
    ['stolen_tv'] = {
        label = 'Flat Screen TV',
        weight = 8000,
        stack = false,
        description = 'A high-end TV, looks expensive.'
    },

    
    ['syndicate_manual'] = {
        label = 'Syndicate Operations Manual',
        weight = 500,
        stack = false,
        description = 'A classified tactical guide explaining the mechanics of the city\'s underworld. Essential for new operatives.',
        client = { image = 'manual.png' }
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

    
    ['tactical_helmet'] = {
        label = 'Ballistic Breach Helmet',
        weight = 3000,
        stack = false,
        description = 'Reinforced tactical headgear. Reduces headshot lethality.',
        client = { image = 'helmet.png' }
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

    
    ['thermite'] = {
        label = 'Thermite Charge',
        weight = 1500,
        client = { prop = 'prop_ld_canister_01' }
    },

    
    ['toaster'] = {
        label = 'Toaster',
        weight = 5000,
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

    
    ['towel'] = {
        label = 'Clean Towel',
        weight = 100,
        client = { prop = 'prop_towel_01' }
    },

    
    ['trojan_usb'] = {
        label = 'Trojan USB',
        weight = 100,
    },

    
    ['unidentified_item'] = {
        label = 'Unidentified Tactical Relic',
        weight = 2000,
        stack = false,
        description = 'An object of unknown origin. Requires professional appraisal. [VAL: ???]',
        client = { image = 'unidentified.png' }
    },

    
    ['usb_adapter'] = {
        label = 'Mobile Data Port Adapter',
        weight = 100,
        stack = true,
        description = 'A compact adapter used to bridge physical USB hacking tools with target mobile devices.',
        client = { image = 'adapter.png' }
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

    
    ['vending_machine'] = {
        label = 'Automated Vendor',
        weight = 60000,
        stack = false,
        consume = 0,
        description = 'A legal passive income machine. Place in high-traffic areas.',
        client = { prop = 'prop_vend_soda_01' }
    },

    
    ['visa_card'] = {
        label = 'Oasis Visa Card',
        weight = 50,
        stack = false,
        description = 'A physical debit card linked to an Oasis personal bank account. Required for ATM withdrawals.',
        client = { image = 'visa_card.png' }
    },

    
    ['vodka'] = {
        label = 'Vodka',
        weight = 500,
    },

    
    ['voice_changer'] = {
        label = 'Tactical Voice Modulator',
        weight = 150,
        stack = false,
        description = 'A compact electronic device that digitally modifies your vocal frequency in real-time. 6 presets available.',
        client = { image = 'voice_changer.png' }
    },

    
    ['walking_stick'] = {
        label = 'Walking Stick',
        weight = 1000,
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

    
    ['washing_machine'] = {
        label = 'Industrial Washer',
        weight = 25000,
        stack = false,
        consume = 0,
        description = 'Modified industrial washing machine for cleaning large sums of cash.',
        client = { prop = 'bkr_prop_pr_washing_mach_01a' }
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

    
    ['water_bottle'] = {
        label = 'Water Bottle',
        weight = 500,
    },

    
    ['weapon_barrel'] = {
        label = 'Rifled Barrel',
        weight = 500,
        stack = true,
        client = { image = 'weapon_barrel.png' },
        description = 'High-precision steel barrel.'
    },

    
    ['weapon_barrel_elite'] = {
        label = 'Match-Grade Heavy Barrel',
        weight = 1200,
        description = 'Precision rifling. +20% Damage Output.',
        client = { image = 'barrel_elite.png' }
    },

    
    ['weapon_frame'] = {
        label = 'Steel Weapon Frame',
        weight = 1000,
        stack = true,
        client = { image = 'weapon_frame.png' },
        description = 'The chassis of a modern firearm.'
    },

    
    ['weapon_frame_elite'] = {
        label = 'Titanium Tactical Frame',
        weight = 2000,
        description = 'Ultralight build. -30% Recoil. +10% Fire Rate.',
        client = { image = 'frame_elite.png' }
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

    
    ['weapon_trigger'] = {
        label = 'Trigger Mechanism',
        weight = 100,
        stack = true,
        client = { image = 'weapon_trigger.png' },
        description = 'Essential components for firing mechanism.'
    },

    
    ['weaponlicense'] = {
        label = 'Weapon License',
    },

    
    ['weed_ak47'] = {
        label = 'AK47 2g',
        weight = 200,
    },

    
    ['weed_ak47_seed'] = {
        label = 'AK47 Seed',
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

    
    ['weed_baggy'] = {
        label = 'Marijuana Baggy',
        weight = 30,
    },

    
    ['weed_brick'] = {
        label = 'Weed Brick',
        weight = 2000,
    },

    
    ['weed_nutrition'] = {
        label = 'Plant Fertilizer',
        weight = 2000,
    },

    
    ['weed_og-kush'] = {
        label = 'OGKush 2g',
        weight = 200,
    },

    
    ['weed_og-kush_seed'] = {
        label = 'OGKush Seed',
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

    
    ['weed_raw'] = {
        label = 'Raw Marijuana',
        weight = 50,
    },

    
    ['weed_seed'] = {
        label = 'Marijuana Seed',
        weight = 10,
        client = {
            export = 'zh-druglab.useWeedSeed'
        }
    },

    
    ['weed_skunk'] = {
        label = 'Skunk 2g',
        weight = 200,
    },

    
    ['weed_skunk_seed'] = {
        label = 'Skunk Seed',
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

    
    ['whiskey'] = {
        label = 'Whiskey',
        weight = 200,
    },

    
    ['wine'] = {
        label = 'Wine',
        weight = 500,
    },

    
    ['xtcbaggy'] = {
        label = 'Bag of Ecstasy',
        weight = 100,
    },

    ['shoe_sole_t1'] = {
        label = 'Standard Rubber Sole',
        weight = 300,
        stack = true,
        description = 'Basic industrial rubber sole.',
        client = { image = 'sole_t1.png' }
    },
    ['shoe_sole_t2'] = {
        label = 'Reinforced Carbon Sole',
        weight = 500,
        stack = true,
        description = 'A heavy-duty carbon fiber sole. Required for tactical footwear.',
        client = { image = 'sole_t2.png' }
    },
    ['shoe_sole_t3'] = {
        label = 'Elite Nanotube Sole',
        weight = 400,
        stack = true,
        description = 'Experimental lightweight sole with superior grip and durability.',
        client = { image = 'sole_t3.png' }
    },

    ['glove_mesh_t1'] = {
        label = 'Synthetic Fiber Mesh',
        weight = 100,
        stack = true,
        description = 'Standard protective mesh.',
        client = { image = 'mesh_t1.png' }
    },
    ['glove_mesh_t2'] = {
        label = 'Kevlar Weave Inlay',
        weight = 200,
        stack = true,
        description = 'Advanced ballistic mesh for protective gloves.',
        client = { image = 'mesh_t2.png' }
    },
    ['glove_mesh_t3'] = {
        label = 'Graphene-Infused Mesh',
        weight = 150,
        stack = true,
        description = 'Ultra-strong mesh providing near-perfect protection.',
        client = { image = 'mesh_t3.png' }
    },

    ['servo_module_t1'] = {
        label = 'Basic Actuator',
        weight = 400,
        stack = true,
        description = 'Standard consumer-grade servo.',
        client = { image = 'servo_t1.png' }
    },
    ['servo_module_t2'] = {
        label = 'Industrial Servo Module',
        weight = 800,
        stack = true,
        description = 'A compact actuator module used in precision gear.',
        client = { image = 'servo_t2.png' }
    },
    ['servo_module_t3'] = {
        label = 'Military-Grade Core',
        weight = 600,
        stack = true,
        description = 'Highly responsive core for elite tactical equipment.',
        client = { image = 'servo_t3.png' }
    },
    ['spray_can'] = {
        label = 'Industrial Spray Can',
        weight = 500,
        stack = true,
        description = 'Used for marking group territory and increasing influence.',
        client = { 
            image = 'spray_can.png',
            export = 'zh-turf-elite.useSprayCan',
            anim = { dict = 'switch@franklin@lamar_tagging', clip = 'lamar_tagging_exit_loop_lamar' },
            usetime = 8000,
            prop = 'prop_tool_spraycan'
        }
    },

    ['hacker_fob'] = {
        label = 'Signal Emulator Fob',
        weight = 500,
        stack = false,
        description = 'Advanced rolling-code cloner. Use near a vehicle to synchronize signals.',
        client = { 
            image = 'keyfob.png',
            export = 'zh-fob-hacker.useHackerFob'
        }
    },

    ['boosting_laptop'] = {
        label = 'Nexus Boosting Terminal',
        weight = 3000,
        stack = false,
        description = 'Tactical laptop for accessing vehicle extraction contracts.',
        client = { 
            image = 'hacking_laptop.png',
            export = 'zh-boosting-elite.useBoostingLaptop'
        }
    },

    -- Agricultural Entities & Produce
    ['cow_entity'] = { label = 'Livestock: Cow', weight = 5000, description = 'Deployable livestock.', client = { image = 'cow.png', export = 'zh-oasis-core.useAnimal' } },
    ['chicken_entity'] = { label = 'Livestock: Chicken', weight = 2000, description = 'Deployable livestock.', client = { image = 'chicken.png', export = 'zh-oasis-core.useAnimal' } },
    ['tomato'] = { label = 'Fresh Tomato', weight = 50, stack = true, client = { image = 'tomato.png', anim = 'eating', prop = 'apple', usetime = 1500, status = { hunger = 5000 } } },
    ['corn'] = { label = 'Ear of Corn', weight = 80, stack = true, client = { image = 'corn.png', anim = 'eating', prop = 'apple', usetime = 1500, status = { hunger = 10000 } } },
    ['farm_egg'] = { label = 'Farm Egg', weight = 30, stack = true, client = { image = 'egg.png' } },
    ['farm_milk'] = { label = 'Fresh Milk', weight = 200, stack = true, client = { image = 'milk.png', anim = 'drinking', prop = 'milk', usetime = 2000, status = { thirst = 25000 } } },
    ['raw_beef'] = { label = 'Raw Beef', weight = 400, stack = true, client = { image = 'meat.png' } },
    ['raw_chicken'] = { label = 'Raw Chicken', weight = 300, stack = true, client = { image = 'chicken_meat.png' } },

    -- Restaurant Meals (With Props and Animations)
    ['gourmet_burger'] = {
        label = 'Gourmet Burger',
        weight = 350,
        client = {
            image = 'gourmet_burger.png',
            status = { hunger = 200000, stamina = 50000 },
            anim = 'eating',
            prop = 'burger',
            usetime = 3500,
            notification = 'A high-tier gourmet burger.'
        }
    },
    ['fried_chicken'] = {
        label = 'Fried Chicken Meal',
        weight = 300,
        client = {
            image = 'fried_chicken.png',
            status = { hunger = 150000 },
            anim = 'eating',
            prop = 'burger',
            usetime = 3000
        }
    },
    ['tomato_soup'] = {
        label = 'Tomato Soup',
        weight = 400,
        client = {
            image = 'tomato_soup.png',
            status = { hunger = 100000, thirst = 100000 },
            anim = 'eating',
            prop = 'bowl',
            usetime = 4000
        }
    },
    ['cornbread'] = {
        label = 'Homemade Cornbread',
        weight = 150,
        client = {
            image = 'cornbread.png',
            status = { hunger = 80000 },
            anim = 'eating',
            prop = 'burger',
            usetime = 2000
        }
    },
    ['steak_dinner'] = {
        label = 'Premium Steak Dinner',
        weight = 600,
        client = {
            image = 'steak_dinner.png',
            status = { hunger = 250000, stamina = 100000 },
            anim = 'eating',
            prop = 'bowl',
            usetime = 5000,
            notification = 'A masterpiece of culinary excellence.'
        }
    },

	['mechanic_tablet'] = {
		label = 'OBD Diagnostic Tablet',
		weight = 500,
		description = 'Advanced diagnostic software to read vehicle part states.',
		client = {
			image = 'mechanic_tablet.png',
			usetime = 1000
		}
	},
	['motor_oil'] = {
		label = 'Motor Oil',
		weight = 1000,
		description = 'High-grade synthetic motor oil.',
		client = {
			image = 'motor_oil.png'
		}
	},
	['transmission_parts'] = {
		label = 'Transmission Parts',
		weight = 3000,
		description = 'Gears, fluid, and belts for a transmission overhaul.',
		client = {
			image = 'transmission_parts.png'
		}
	},
	['brake_pads'] = {
		label = 'Ceramic Brake Pads',
		weight = 1500,
		description = 'Heavy duty brake pads.',
		client = {
			image = 'brake_pads.png'
		}
	},
	['radiator_fluid'] = {
		label = 'Radiator Coolant',
		weight = 1000,
		description = 'Engine coolant to prevent overheating.',
		client = {
			image = 'radiator_fluid.png'
		}
	},
	['blank_usb'] = {
		label = 'Blank USB Drive',
		weight = 100,
		description = 'A completely empty flash drive ready for payload injection.',
		client = {
			image = 'blank_usb.png'
		}
	},
	['programmed_usb'] = {
		label = 'Exploit Drive',
		weight = 100,
		description = 'A programmed USB drive containing malicious security exploits.',
		client = {
			image = 'programmed_usb.png'
		}
	},
	['usb_tier1'] = {
		label = 'USB Exploit Drive (Tier 1)',
		weight = 100,
		description = 'Standard exploit drive holding exactly 1 program payload.',
		client = {
			image = 'usb_tier1.png'
		}
	},
	['usb_tier2'] = {
		label = 'USB Exploit Drive (Tier 2)',
		weight = 100,
		description = 'Advanced exploit drive holding up to 2 program payloads.',
		client = {
			image = 'usb_tier2.png'
		}
	},
	['usb_tier3'] = {
		label = 'USB Exploit Drive (Tier 3)',
		weight = 100,
		description = 'Master exploit drive holding up to 3 program payloads.',
		client = {
			image = 'usb_tier3.png'
		}
	},

	['money_laundry_machine'] = {
		label = 'Chemical Money Washer',
		weight = 25000,
		description = 'Heavy industrial washing tumbler to wash black/dirty bills.',
		client = {
			image = 'money_laundry_machine.png',
			export = 'zh-oasis-core.useHeavyItem'
		}
	},
	['drug_table'] = {
		label = 'Clandestine Processing Table',
		weight = 15000,
		description = 'A specialized table with glassware to process chemical compounds.',
		client = {
			image = 'drug_table.png',
			export = 'zh-oasis-core.useHeavyItem'
		}
	},
	['crafting_bench'] = {
		label = 'Heavy Customizing Workbench',
		weight = 30000,
		description = 'A workstation for crafting tactical armor and customizing weapon parts.',
		client = {
			image = 'crafting_bench.png',
			export = 'zh-oasis-core.useHeavyItem'
		}
	},
	['bitcoin_miner'] = {
		label = 'Viper-Node Mining Rig',
		weight = 12000,
		description = 'An advanced GPU computing node to mine crypto assets.',
		client = {
			image = 'bitcoin_miner.png',
			export = 'zh-oasis-core.useHeavyItem'
		}
	}
,
	['heist_test_kit'] = {
		label = 'Heist Supply Kit',
		weight = 5000,
		description = 'Advanced hardware diagnostic receiver to coordinate high-stakes drops.',
		client = {
			image = 'heist_test_kit.png'
		}
	},
	['blood_money'] = {
		label = 'Blood Money',
		weight = 100,
		description = 'Illicit and sequential bills from armored transport robberies.',
		client = {
			image = 'blood_money.png'
		}
	},
	['ransom_drug'] = {
		label = 'Packaged Narcotics',
		weight = 1000,
		description = 'High-grade packaged Ransom ready for clandestine sale.',
		client = {
			image = 'ransom_drug.png'
		}
	},
	['chameleon_suit'] = {
		label = 'Chameleon Operations Suit',
		weight = 2000,
		description = 'Bespoke tactical weave that minimizes dynamic thermal signature.',
		client = {
			image = 'chameleon_suit.png'
		}
	},
	['titanium_crowbar'] = {
		label = 'Titanium Crowbar',
		weight = 4000,
		description = 'Unbreakable compound steel crowbar designed to breach vault structures.',
		client = {
			image = 'titanium_crowbar.png'
		}
	},
	['neural_link'] = {
		label = 'Neural Stealth Bypass',
		weight = 500,
		description = 'Injects a local suppression code into surrounding satellite sweeps.',
		client = {
			image = 'neural_link.png'
		}
	},
	['tactical_watch'] = {
		label = 'Spectre Bio-Watch',
		weight = 200,
		description = 'Measures active user pulse, stamina levels, and proximity telemetry.',
		client = {
			image = 'tactical_watch.png'
		}
	},
	['syndicate_wallet'] = {
		label = 'Syndicate Hardware Card',
		weight = 50,
		description = 'Physical ledger storing encrypted blockchain keys.',
		client = {
			image = 'syndicate_wallet.png'
		}
	},
	['usb_adapter'] = {
		label = 'Bypass Exploitation Adapter',
		weight = 150,
		description = 'Physically adapts exploit payloads to match commercial network ports.',
		client = {
			image = 'usb_adapter.png'
		}
	},

	-- ZH Weed Grow Items
	['weed_pot'] = {
		label = 'Grow Pot',
		weight = 2000,
		stack = true,
		description = 'A sturdy pot for growing plants.',
		client = {
			export = 'zh-weed-grow.usePot'
		}
	},

	['soil_bag'] = {
		label = 'Bag of Soil',
		weight = 1500,
		stack = true,
		description = 'Rich soil perfect for growing.',
	},

	['weed_bud'] = {
		label = 'Weed Bud',
		weight = 50,
		stack = true,
		description = 'Freshly harvested marijuana bud.',
	},

    ['concealed_ransom'] = {
        label = 'Concealed Ransom X',
        weight = 200,
        stack = true,
        description = 'Ransom X cleverly wrapped and rubber-banded inside a roll of dirty blood money. Ready for high-profile street sales.',
        client = { image = 'concealed_ransom.png' }
    },

    ['latex_gloves'] = {
        label = 'Latex Gloves',
        weight = 100,
        stack = true,
        description = 'Disposable latex gloves. No fingerprints at crime scenes.',
        client = { image = 'latex_gloves.png' }
    },
    ['sales_gloves'] = {
        label = 'Hustler Gloves',
        weight = 200,
        stack = false,
        description = 'Smooth leather gloves. Dealers trust you more — +15% sell prices.',
        client = { image = 'sales_gloves.png' }
    },
    ['hacking_gloves'] = {
        label = 'Hacking Gloves',
        weight = 300,
        stack = false,
        description = 'Conductive fingertip gloves with micro-sensors. Hacking minigames are easier — wider timing window.',
        client = { image = 'hacking_gloves.png' }
    },
    ['graverobbing_gloves'] = {
        label = 'Graverobber Gloves',
        weight = 300,
        stack = false,
        description = 'Reinforced leather gloves with bone dust residue. +30% chance for rare loot from graves.',
        client = { image = 'graverobbing_gloves.png' }
    },
    ['black_market_gloves'] = {
        label = 'Black Market Gloves',
        weight = 300,
        stack = false,
        description = 'Military-grade tactical gloves. +25% sales, no fingerprints, faster processing.',
        client = { image = 'black_market_gloves.png' }
    },
    ['ghost_gloves'] = {
        label = 'Ghost Gloves',
        weight = 200,
        stack = false,
        description = 'Ultra-rare stealth gloves. No police alerts, +20% grave loot.',
        client = { image = 'ghost_gloves.png' }
    },
    ['usb_hack_tool'] = {
        label = 'USB Hack Tool',
        weight = 100,
        stack = true,
        description = 'Plug into ATMs and computers to crack them. Single use.',
        client = { image = 'usb_hack_tool.png' }
    },
    ['digital_scale'] = {
        label = 'Digital Scale',
        weight = 300,
        stack = false,
        description = 'Precision digital scale. +20% yield when processing drugs.',
        client = { image = 'digital_scale.png' }
    },
    ['burner_phone'] = {
        label = 'Burner Phone',
        weight = 200,
        stack = true,
        description = 'Disposable phone. Call in anonymous drug deals.',
        client = { image = 'burner_phone.png' }
    },
    ['gps_tracker'] = {
        label = 'GPS Tracker',
        weight = 100,
        stack = true,
        description = 'Plant on a vehicle or person to track their location for 30 minutes.',
        client = { image = 'gps_tracker.png' }
    },
    ['thermal_scanner'] = {
        label = 'Thermal Scanner',
        weight = 500,
        stack = false,
        description = 'Reveals hidden stashes, buried items, and warm bodies through walls.',
        client = { image = 'thermal_scanner.png' }
    },
    ['night_vision'] = {
        label = 'Night Vision Goggles',
        weight = 800,
        stack = false,
        description = 'Military-grade NVGs. See in the dark during night raids and grave robbing.',
        client = { image = 'night_vision.png' }
    },
    ['emp_device'] = {
        label = 'EMP Device',
        weight = 2000,
        stack = false,
        description = 'Electromagnetic pulse. Disables electronics and vehicles in a 50m radius. Single use.',
        client = { image = 'emp_device.png' }
    },
    ['advanced_lockpick'] = {
        label = 'Advanced Lockpick',
        weight = 300,
        stack = true,
        description = 'Titanium pick set. Wider timing window, works on medium-security locks.',
        client = { image = 'advanced_lockpick.png' }
    },
    ['electronic_lockpick'] = {
        label = 'Electronic Lockpick',
        weight = 500,
        stack = false,
        description = 'Auto-picking device. Opens any lock in seconds. Rechargeable.',
        client = { image = 'electronic_lockpick.png' }
    },
    ['duffel_bag'] = {
        label = 'Duffel Bag',
        weight = 1000,
        stack = false,
        description = 'Canvas duffel bag. +10 inventory slots when equipped.',
        client = { image = 'duffel_bag.png' }
    },
    ['tactical_backpack'] = {
        label = 'Tactical Backpack',
        weight = 2000,
        stack = false,
        description = 'Tactical MOLLE pack. +20 slots and +35kg weight capacity.',
        client = { image = 'tactical_backpack.png' }
    },
    ['ancient_ring'] = {
        label = 'Ancient Ring',
        weight = 50,
        stack = true,
        description = 'A tarnished ring from a forgotten era. Valuable to the right buyer.',
        client = { image = 'ancient_ring.png' }
    },
    ['cursed_amulet'] = {
        label = 'Cursed Amulet',
        weight = 100,
        stack = true,
        description = 'A dark amulet radiating cold energy. Very rare, extremely valuable.',
        client = { image = 'cursed_amulet.png' }
    },
    ['bone_fragment'] = {
        label = 'Bone Fragment',
        weight = 200,
        stack = true,
        description = 'A piece of old bone. Someone out there collects these...',
        client = { image = 'bone_fragment.png' }
    },
    ['burial_jewelry'] = {
        label = 'Burial Jewelry',
        weight = 100,
        stack = true,
        description = 'Gold and silver jewelry buried with the dead. Worth a lot.',
        client = { image = 'burial_jewelry.png' }
    },
    ['grave_dirt'] = {
        label = 'Grave Dirt',
        weight = 300,
        stack = true,
        description = 'Dirt from a disturbed grave. Used in occult rituals... or fertilizer.',
        client = { image = 'grave_dirt.png' }
    },
    ['shovel'] = { label = 'Shovel', weight = 2500, description = 'A sturdy shovel. Useful for digging.', stack = false, client = { export = 'zh-oasis-core.useShovel' } },
    ['bone_fragment'] = { label = 'Bone Fragment', weight = 100, description = 'A piece of human bone.' },
    ['ancient_ring'] = { label = 'Ancient Ring', weight = 50, description = 'An old, valuable ring.' },
    ['cursed_amulet'] = { label = 'Cursed Amulet', weight = 200, description = 'An amulet that emits a strange aura.' },
    ['graverobbing_gloves'] = { label = 'Gravedigger Gloves', weight = 100, description = 'Gloves suited for exhuming dirt.' },
    ['digital_scale'] = { label = 'Digital Scale', weight = 500, description = 'Used for weighing narcotics accurately.', client = { export = 'zh-oasis-core.useDigitalScale' } },
    ['weed_stage1'] = { label = 'Weed Seedling', weight = 200, description = 'A small weed seedling.', stack = false, client = { export = 'zh-oasis-core.placeWeed' } },
    ['weed_stage2'] = { label = 'Growing Weed', weight = 500, description = 'A partially grown weed plant.' },
    ['weed_stage3'] = { label = 'Mature Weed', weight = 1000, description = 'A fully grown weed plant ready for harvest.', client = { export = 'zh-oasis-core.harvestWeed' } },
    ['emp_device'] = { label = 'EMP Device', weight = 4000, description = 'Emits an electromagnetic pulse to disable electronics.', stack = false, client = { export = 'zh-oasis-core.useEMPGrenade' } },
    ['signal_jammer'] = { label = 'Signal Jammer', weight = 3000, description = 'Blocks incoming and outgoing communications.', stack = false, client = { export = 'zh-oasis-core.use_signal_jammer' } },
    ['gps_tracker'] = { label = 'GPS Tracker', weight = 200, description = 'Can be attached to a vehicle to track its location.', client = { export = 'zh-oasis-core.useGPSTracker' } },
    ['thermal_scanner'] = { label = 'Thermal Scanner', weight = 1500, description = 'Provides thermal vision capabilities.', stack = false, client = { export = 'zh-oasis-core.use_thermal_goggles' } },
    ['night_vision'] = { label = 'Night Vision Goggles', weight = 1200, description = 'Allows you to see in the dark.', stack = false, client = { export = 'zh-oasis-core.useNightVision' } },
    ['electronic_lockpick'] = { label = 'Electronic Lockpick', weight = 500, description = 'Advanced tool for hacking electronic locks.', client = { export = 'zh-oasis-core.useElectronicLockpick' } },
    ['advanced_lockpick'] = { label = 'Advanced Lockpick', weight = 300, description = 'A durable lockpick for tough mechanical locks.', client = { export = 'zh-oasis-core.useAdvancedLockpick' } },
    ['usb_hack_tool'] = { label = 'USB Hack Tool', weight = 100, description = 'Preloaded with scripts for bypassing security systems.' },
    ['burner_phone'] = { label = 'Burner Phone', weight = 150, description = 'An untraceable prepaid mobile device.' },
    ['tactical_backpack'] = { label = 'Tactical Backpack', weight = 2000, description = 'A large capacity backpack for operatives.', client = { image = 'tactical_backpack.png' } },
    ['duffel_bag'] = { label = 'Duffel Bag', weight = 1500, description = 'A sturdy bag for carrying large amounts of cash or loot.' },
    ['latex_gloves'] = { label = 'Latex Gloves', weight = 50, description = 'Prevents leaving fingerprints.' },
    ['sales_gloves'] = { label = 'Sales Gloves', weight = 100, description = 'Tactical gloves for handling product.' },
    ['ghost_gloves'] = { label = 'Ghost Gloves', weight = 100, description = 'Specialized infiltration gloves.' },
    ['hacking_gloves'] = { label = 'Hacking Gloves', weight = 100, description = 'Anti-static gloves for digital warfare.' },
    ['black_market_gloves'] = { label = 'Black Market Gloves', weight = 100, description = 'Premium underground gear.' },
}