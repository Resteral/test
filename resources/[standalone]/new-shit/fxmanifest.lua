fx_version 'cerulean'
game 'gta5'

description 'Drug System - Grow, Process, Sell'
author '3D-Agent'
version '1.0.0'

dependencies {
    'custom-inventory',
}

ui_page 'html/index.html'

shared_scripts {
    'shared/config.lua',
}

client_scripts {
    'client/weed_grow.lua',
    'client/minigame.lua',
    'client/floating_ui.lua',
    'client/drug_system.lua',
}

server_scripts {
    'server/main.lua',
}

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
}

data_file 'DLC_ITYP_REQUEST' 'stream/crafting_bench.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/weed_stage1.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/weed_stage2.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/weed_stage3.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bitcoin_miner.ytyp'

lua54 'yes'
