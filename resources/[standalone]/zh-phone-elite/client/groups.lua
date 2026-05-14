local qbx = exports.qbx_core

local function openGroupManagement()
    local myGroup = lib.callback.await('zh-groups:server:getMyGroup', false)
    
    if not myGroup then
        lib.registerContext({
            id = 'groups_create',
            title = 'SYNDICATE // NEW_REGISTRY',
            options = {
                {
                    title = 'Register New Syndicate',
                    description = 'Found a new operative cell',
                    icon = 'fas fa-plus',
                    onSelect = function()
                        local input = lib.inputDialog('Syndicate Registration', {
                            {type = 'input', label = 'Syndicate Name', description = 'Choose a secure codename', required = true, min = 3, max = 20},
                        })
                        if input then
                            TriggerServerEvent('zh-groups:server:createGroup', input[1])
                        end
                    end
                },
                {
                    title = 'Browse Active Cells',
                    description = 'Search for recruiting syndicates',
                    icon = 'fas fa-search',
                    onSelect = function()
                        local groups = lib.callback.await('zh-groups:server:getAvailableGroups', false)
                        local options = {}
                        for _, g in ipairs(groups) do
                            table.insert(options, {
                                title = g.name,
                                description = 'Owner: ' .. g.owner .. ' | Recruiting: OPEN',
                                icon = g.icon or 'fas fa-users',
                                onSelect = function()
                                    TriggerServerEvent('zh-groups:server:joinGroup', g.id)
                                end
                            })
                        end
                        lib.registerContext({
                            id = 'groups_browse',
                            title = 'SYNDICATE // NETWORK',
                            menu = 'groups_create',
                            options = options
                        })
                        lib.showContext('groups_browse')
                    end
                }
            }
        })
        lib.showContext('groups_create')
        return
    end

    -- Management Menu for existing group
    lib.registerContext({
        id = 'groups_manage',
        title = 'SYNDICATE // ' .. myGroup.name:upper(),
        options = {
            {
                title = 'Operational Guidebook',
                description = 'Comprehensive manual for all city systems.',
                icon = 'fas fa-book-skull',
                onSelect = function() ExecuteCommand('guide') end
            },
            {
                title = 'Syndicate Battlepass',
                description = 'View your seasonal progression and rewards.',
                icon = 'fas fa-star',
                onSelect = function() ExecuteCommand('battlepass') end
            },
            {
                title = 'Elite Store',
                description = 'Purchase premium assets and organization perks.',
                icon = 'fas fa-cart-shopping',
                onSelect = function() ExecuteCommand('store') end
            },
            {
                title = 'Edit Records',
                description = 'Modify name, icon, and recruitment status',
                icon = 'fas fa-edit',
                disabled = myGroup.rank < 1,
                onSelect = function()
                    local input = lib.inputDialog('Modify Syndicate Records', {
                        {type = 'input', label = 'Name', default = myGroup.name},
                        {type = 'input', label = 'Icon (FontAwesome)', default = myGroup.icon},
                        {type = 'checkbox', label = 'Open for Recruits', checked = myGroup.recruiting == 1}
                    })
                    if input then
                        TriggerServerEvent('zh-groups:server:updateGroup', {
                            name = input[1],
                            icon = input[2],
                            recruiting = input[3]
                        })
                    end
                end
            },
            {
                title = 'Operative Roster',
                description = 'View and manage active members (' .. myGroup.members .. ')',
                icon = 'fas fa-id-badge',
                onSelect = function()
                    -- Logic for listing members could go here
                end
            },
            {
                title = 'Syndicate Leaderboard',
                description = 'View top performing cells',
                icon = 'fas fa-trophy',
                onSelect = function()
                    local lb = lib.callback.await('zh-groups:server:getLeaderboard', false)
                    local lbOptions = {}
                    for i, g in ipairs(lb) do
                        table.insert(lbOptions, {
                            title = '#' .. i .. ' ' .. g.name,
                            description = 'XP: ' .. g.xp,
                            icon = g.icon or 'fas fa-users',
                            readOnly = true
                        })
                    end
                    lib.registerContext({
                        id = 'groups_leaderboard',
                        title = 'SYNDICATE // LEADERBOARD',
                        menu = 'groups_manage',
                        options = lbOptions
                    })
                    lib.showContext('groups_leaderboard')
                end
            },
            {
                title = 'Disband / Leave',
                description = 'Sever connection with this cell',
                icon = 'fas fa-sign-out-alt',
                onSelect = function()
                    -- Logic for leaving
                end
            }
        }
    })
    lib.showContext('groups_manage')
end

RegisterCommand('manage_syndicate', function()
    openGroupManagement()
end, false)

RegisterKeyMapping('manage_syndicate', 'Open Syndicate Management', 'keyboard', 'F7')
