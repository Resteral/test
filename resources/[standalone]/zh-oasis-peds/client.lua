local peds = {
    -- Merchants & Shops
    { name = "syndicate_tailor", model = "s_m_m_gentof_01", coords = vec4(425.1, -806.2, 28.5, 90.0), label = "Oasis Tailor", icon = "fas fa-cut", action = function() ExecuteCommand('clothing') end },
    { name = "syndicate_hardware", model = "s_m_m_gaffer_01", coords = vec4(44.3, -1747.5, 29.3, 50.0), label = "Hardware Specialist", icon = "fas fa-tools", action = function() exports.ox_inventory:openInventory('shop', {type = 'AceHardware'}) end },
    { name = "digital_den_clerk", model = "s_m_m_cntrybar_01", coords = vec4(-657.4, -857.0, 24.5, 180.0), label = "Digital Den Tech", icon = "fas fa-microchip", action = function() exports.ox_inventory:openInventory('shop', {type = 'DigitalDen'}) end },
    { name = "blackmarket_dealer", model = "g_m_m_chigoon_01", coords = vec4(1205.5, -3115.1, 4.5, 270.0), label = "Syndicate Fence", icon = "fas fa-skull", action = function() exports.ox_inventory:openInventory('shop', {type = 'BlackmarketShop'}) end },
    { name = "laundry_manager", model = "s_m_y_construct_01", coords = vec4(1135.5, -991.2, 45.1, 180.0), label = "Laundry Manager", icon = "fas fa-soap", action = function() TriggerEvent('zh-laundry:client:openMenu') end },
    { name = "scrap_dealer", model = "s_m_y_garbage", coords = vec4(2403.0, 3127.0, 48.2, 270.0), label = "Scrap Dealer", icon = "fas fa-recycle", action = function() exports.ox_inventory:openInventory('shop', {type = 'ScrapYard'}) end },
    
    -- Coordinators
    { name = "heist_planner", model = "ig_patricia", coords = vec4(-1393.0, -1350.0, 4.7, 270.0), label = "The Architect", icon = "fas fa-plane", action = function() ExecuteCommand('briefing airport') end },
    { name = "vault_whisperer", model = "ig_bankman", coords = vec4(314.0, -279.5, 54.2, 200.0), label = "The Vault Whisperer", icon = "fas fa-vault", action = function() ExecuteCommand('briefing bank') end },
    { name = "inside_man", model = "ig_paper", coords = vec4(441.0, -977.5, 30.7, 0.0), label = "The Inside Man", icon = "fas fa-shield-halved", action = function() ExecuteCommand('briefing police') end },
    
    -- Special Services
    { name = "vip_concierge", model = "s_f_y_clubhouse_01", coords = vec4(-674.0, -1030.0, 20.7, 0.0), label = "VIP Concierge", icon = "fas fa-crown", action = function() ExecuteCommand('vip_menu') end },
    { name = "drug_cook", model = "s_m_m_chemwork_01", coords = vec4(1005.0, -2523.0, 20.5, 90.0), label = "Drug Cook", icon = "fas fa-flask", action = function() exports.ox_inventory:openInventory('shop', {type = 'DrugCook'}) end },
}

-- Interaction Commands
RegisterCommand('briefing', function(source, args)
    local type = args[1]
    local briefs = {
        airport = { title = "Airport Heist", text = "Secure a Laptop and Hacking USB. Infiltrate cargo via employee card." },
        bank = { title = "Bank Siege", text = "Thermite the vault. Use VAULT_CRACK USB on terminal. 2+ crew required." },
        police = { title = "Police Intel", text = "Purchase dispatch leaks to track undercover units or active response." }
    }
    local b = briefs[type]
    if b then
        lib.alertDialog({ header = 'INTEL: ' .. b.title, content = b.text, centered = true })
    end
end)

RegisterCommand('vip_menu', function()
    lib.registerContext({
        id = 'vip_ped_menu',
        title = 'OASIS // VIP_CONCIERGE',
        options = {
            { title = 'Bronze Membership ($500k)', onSelect = function() TriggerServerEvent('zh-vip:server:buy', 'bronze') end },
            { title = 'Silver Membership ($1.5m)', onSelect = function() TriggerServerEvent('zh-vip:server:buy', 'silver') end },
            { title = 'Gold Membership ($5m)', onSelect = function() TriggerServerEvent('zh-vip:server:buy', 'gold') end }
        }
    })
    lib.showContext('vip_ped_menu')
end)

CreateThread(function()
    for _, data in ipairs(peds) do
        lib.requestModel(data.model)
        local ped = CreatePed(0, data.model, data.coords.x, data.coords.y, data.coords.z, data.coords.w, false, false)
        
        SetEntityAsMissionEntity(ped, true, true)
        SetPedCombatAttributes(ped, 46, true)
        SetPedFleeAttributes(ped, 0, 0)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        
        exports.ox_target:addLocalEntity(ped, {
            {
                name = data.name,
                label = data.label,
                icon = data.icon,
                onSelect = data.action
            }
        })
    end
end)
