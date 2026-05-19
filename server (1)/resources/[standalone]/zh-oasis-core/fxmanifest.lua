fx_version 'cerulean'
game 'gta5'

description 'Oasis Tactical Core - Unified Operative System'
author 'Antigravity'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/assets/*.png',
    'nui/assets/*.jpg'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/init.lua',
    'client/hud.lua',
    'client/threat.lua',
    'client/inventory.lua',
    'client/buffs.lua',
    'client/phone.lua',
    'client/nexus.lua',
    'client/drones.lua',
    'client/police.lua',
    'client/messenger.lua',
    'client/quests.lua',
    'client/acquisition.lua',
    'client/intel.lua',
    'client/broker.lua',
    'client/hacker.lua',
    'client/clothing.lua',
    'client/pickpocket.lua',
    'client/anim_player.lua',
    'client/mic_radio.lua',
    'client/agriculture.lua',
    'client/blips.lua',
    'client/architect.lua',
    'client/gunshop.lua',
    'client/drug_sales.lua',
    'client/progression.lua',
    'client/tactical_items.lua',
    'client/drug_cooking.lua',
    'client/crafting.lua',
    'client/grave_digging.lua',
    'client/atm_robbery.lua',
    'client/forestry.lua',
    'client/abilities.lua',
    'client/witchcraft_quest.lua',
    'client/mining.lua',
    'client/jewelry.lua',
    'client/laundry.lua',
    'client/carry.lua',
    'client/facilities.lua',
    'client/warehouse.lua',
    'client/spawn.lua',
    'client/clothing.lua',
    'client/coords.lua',
    'client/mechanic.lua',
    'client/hacking.lua',
    'client/workbench.lua',
    'client/safehouses.lua',
    'client/menu.lua'
}

data_file 'FILE' 'nui/assets/anim_data.json'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/threat.lua',
    'server/groups.lua',
    'server/safehouses.lua',
    'server/police.lua',
    'server/drones.lua',
    'server/messenger.lua',
    'server/quests.lua',
    'server/hacker.lua',
    'server/broker.lua',
    'server/valuation.lua',
    'server/banking.lua',
    'server/agriculture.lua',
    'server/gunshop.lua',
    'server/drug_sales.lua',
    'server/progression.lua',
    'server/tactical_items.lua',
    'server/drug_cooking.lua',
    'server/crafting.lua',
    'server/grave_digging.lua',
    'server/atm_robbery.lua',
    'server/forestry.lua',
    'server/mining.lua',
    'server/jewelry.lua',
    'server/laundry.lua',
    'server/radar.lua',
    'server/carry.lua',
    'server/facilities.lua',
    'server/warehouse.lua',
    'server/mechanic.lua',
    'server/hacking.lua',
    'server/workbench.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'ox_target',
    'qbx_core'
}

exports {
    'OpenInventory',
    'TogglePhone',
    'useWallet',
    'GetWitchcraftLevel',
    'GetLaborBonus',
    'GetHackingBonus',
    'GetHeistBonus',
    'GetLootMultiplier',
    'GetYieldMultiplier',
    'GetThreatSalesMultiplier',
    'IncreasePlayerThreat'
}
