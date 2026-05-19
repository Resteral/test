fx_version 'cerulean'
game 'gta5'

description 'Custom Inventory System'
author '3D-Agent'
version '2.42.1'

shared_scripts {
    'shared/items.lua',
    'shared/config.lua',
}

client_scripts {
    'client/main.lua',
    'client/drops.lua',
    'client/hotbar.lua',
    'client/backpack.lua',
}

server_scripts {
    'server/main.lua',
    'server/commands.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/inventory.js',
    'html/backpack.js',
    'html/images/*.png',
}

exports {
    -- Client exports
    'OpenInventory',
    'CloseInventory',
    'openInventory',
    'closeInventory',
    'GetPlayerItems',
    'HasItem',
    'GetEquippedBackpack',
    'IsBackpackOpen',
    'GetItemDef',
    -- Ox compatibility client exports
    'GetPlayerWeight',
    'GetPlayerMaxWeight',
    'Search',
    'GetItemCount',
    'getCurrentWeapon',
    'displayMetadata',
    'Items',
}

server_exports {
    -- Server exports
    'GetInventory',
    'AddItem',
    'RemoveItem',
    'SetItem',
    'HasItem',
    'GetItemCount',
    'SetInventory',
    'ClearInventory',
    'GetBackpackInventory',
    -- Ox compatibility server exports
    'Search',
    'GetPlayerItems',
    'GetItem',
    'RegisterStash',
    'forceOpenInventory',
    'SetMaxWeight',
    'registerHook',
    'RegisterShop',
    'CanCarryItem',
    'Items',
}

lua54 'yes'
