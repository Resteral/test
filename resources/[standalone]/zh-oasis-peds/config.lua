Config = {}

Config.Peds = {
    {
        model = `s_m_m_highsec_01`,
        coords = vec4(-1147.0, -2002.0, 13.0, 315.0), -- Example: Airport Hangar
        scenario = 'WORLD_HUMAN_GUARD_STAND',
        options = {
            {
                label = 'Inquire about Shipments',
                icon = 'fas fa-box',
                onSelect = function()
                    TriggerEvent('zh-menus:client:openGangLogistics')
                end
            }
        }
    },
    {
        model = `a_f_y_business_02`,
        coords = vec4(-1152.0, -2005.0, 13.0, 45.0),
        scenario = 'WORLD_HUMAN_CLIPBOARD',
        options = {
            {
                label = 'View Properties',
                icon = 'fas fa-house',
                onSelect = function()
                    ExecuteCommand('jobmenu') -- Realtor menu
                end
            }
        }
    },
    {
        model = `ig_benny`,
        coords = vec4(-205.8, -1307.1, 31.2, 260.0), -- Benny's Main Shop
        scenario = 'WORLD_HUMAN_WELDING',
        options = {
            {
                label = 'Repair Vehicle',
                icon = 'fas fa-wrench',
                onSelect = function()
                    ExecuteCommand('jobmenu') -- Mechanic menu
                end
            }
        }
    },
    {
        model = `a_m_m_scavenger_01`,
        coords = vec4(-600.0, -1600.0, 20.0, 90.0), -- Example: Scrapyard
        scenario = 'WORLD_HUMAN_BUM_WASH',
        options = {
            {
                label = 'Talk to Pete',
                icon = 'fas fa-comments',
                onSelect = function()
                    TriggerServerEvent('zh-quests:server:checkQuest', 'scavenger_debt')
                end
            }
        }
    },
    {
        model = `s_m_m_hacker_01`,
        coords = vec4(-1038.0, -2739.0, 14.0, 240.0), -- LSIA Hangar
        scenario = 'WORLD_HUMAN_STAND_MOBILE',
        options = {
            {
                label = 'Check Network Status',
                icon = 'fas fa-wifi',
                onSelect = function()
                    TriggerServerEvent('zh-quests:server:checkQuest', 'network_breach')
                end
            }
        }
    },
    {
        model = `s_m_y_garbage`,
        coords = vec4(-480.0, -1700.0, 19.0, 150.0), -- Main Scrapyard
        scenario = 'WORLD_HUMAN_DRINKING',
        options = {
            {
                label = 'Sell Salvaged Parts',
                icon = 'fas fa-recycle',
                onSelect = function()
                    -- Open sell menu
                    TriggerEvent('zh-scrapping:client:openSellMenu')
                end
            }
        }
    },
    {
        model = `s_m_y_cop_01`,
        coords = vec4(441.2, -982.0, 30.7, 180.0), -- MRPD Front Desk
        scenario = 'WORLD_HUMAN_CLIPBOARD',
        options = {
            {
                label = 'Toggle Duty',
                icon = 'fas fa-clipboard-check',
                onSelect = function()
                    TriggerServerEvent('QBCore:ToggleDuty')
                end,
                job = 'police'
            }
        }
    },
    {
        model = `s_m_y_armour_01`,
        coords = vec4(452.4, -980.1, 30.7, 90.0), -- MRPD Armory
        scenario = 'WORLD_HUMAN_STAND_GUARD',
        options = {
            {
                label = 'Access Armory',
                icon = 'fas fa-gun',
                onSelect = function()
                    TriggerEvent('zh-mrpd:client:openArmory')
                end,
                job = 'police'
            }
        }
    },
    {
        model = `u_m_y_mani`,
        coords = vec4(-624.9, -232.8, 38.0, 310.0), -- Vangelico Jewelry
        scenario = 'WORLD_HUMAN_BUM_STANDING',
        options = {
            {
                label = 'Craft Custom Chain',
                icon = 'fas fa-gem',
                onSelect = function()
                    TriggerEvent('zh-jewelry:client:craftChain')
                end
            }
        }
    },
    {
        model = `ig_old_man2`,
        coords = vec4(425.1, -806.3, 29.5, 90.0), -- Clothing Store
        scenario = 'WORLD_HUMAN_CLIPBOARD',
        options = {
            {
                label = 'Consult Stylist',
                icon = 'fas fa-shirt',
                onSelect = function()
                    TriggerEvent('zh-clothing:client:openShop')
                end
            }
        }
    },
    {
        model = `s_m_y_construct_01`,
        coords = vec4(1185.1, -3301.2, 5.9, 0.0), -- Elysian Island Docks
        scenario = 'WORLD_HUMAN_CLIPBOARD',
        options = {
            {
                label = 'Manage Industrial Hub',
                icon = 'fas fa-warehouse',
                onSelect = function()
                    TriggerEvent('zh-warehouses:client:openMenu')
                end
            }
        }
    },
    {
        model = `s_m_m_docwork_01`,
        coords = vec4(-75.1, -819.3, 32.6, 160.0), -- Vinewood Library
        scenario = 'WORLD_HUMAN_CLIPBOARD',
        options = {
            {
                label = 'Consult Librarian',
                icon = 'fas fa-book-open',
                onSelect = function()
                    TriggerEvent('zh-quests:client:openMerchant')
                end
            }
        }
    },
    {
        model = `a_m_y_business_03`,
        coords = vec4(-709.84, -152.09, 37.42, 116.14), -- Portola Boutique
        scenario = 'WORLD_HUMAN_STAND_MOBILE',
        options = {
            {
                label = 'Interact with Boutique POS',
                icon = 'fas fa-cash-register',
                onSelect = function()
                    exports['zh-tailor-elite']:OpenTailorMenu()
                end
            }
        }
    }
}
