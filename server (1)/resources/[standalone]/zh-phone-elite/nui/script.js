if (typeof GetParentResourceName === 'undefined') {
    window.GetParentResourceName = () => "zh-phone-elite";
}

let isPhoneOpen = false;
let currentApp = null;
let installedApps = ['phone', 'messages', 'banking', 'settings', 'appstore', 'scanner', 'syndicate', 'nexus', 'squads', 'logistics', 'contracts'];

const availableApps = [
    { id: 'nexus', label: 'Nexus Hub', icon: 'fas fa-microchip', color: '#1a1a1a' },
    { id: 'scanner', label: 'Threat Scanner', icon: 'fas fa-eye', color: '#e74c3c' },
    { id: 'darkweb', label: 'Darkweb', icon: 'fas fa-spider', color: '#1a1a1a' },
    { id: 'contracts', label: 'Contracts', icon: 'fas fa-file-contract', color: '#8e44ad' },
    { id: 'syndicate', label: 'Syndicate', icon: 'fas fa-dna', color: '#c0392b' },
    { id: 'squads', label: 'Squads', icon: 'fas fa-users-viewfinder', color: '#2980b9' },
    { id: 'logistics', label: 'Logistics', icon: 'fas fa-truck-ramp-box', color: '#e67e22' },
];

const coreApps = [
    { id: 'phone', label: 'Phone', icon: 'fas fa-phone-flip', color: '#4cd964', dock: true },
    { id: 'messages', label: 'Messages', icon: 'fas fa-message', color: '#007aff', dock: true },
    { id: 'banking', label: 'Banking', icon: 'fas fa-building-columns', color: '#22c55e', dock: true },
    { id: 'settings', label: 'Settings', icon: 'fas fa-gear', color: '#8e8e93', dock: true },
    { id: 'appstore', label: 'App Store', icon: 'fas fa-store', color: '#f59e0b' },
];

window.addEventListener('message', (event) => {
    const data = event.data;
    if (data.action === 'openPhone') {
        isPhoneOpen = true;
        document.getElementById('phone-wrapper').classList.add('active');
        renderApps();
        fetchBalance();
    } else if (data.action === 'closePhone') {
        closePhone();
    } else if (data.action === 'updateSyndicate') {
        renderSyndicateData(data.payload);
    } else if (data.action === 'updateSquad') {
        renderSquadData(data.squad);
    }
});

function renderApps() {
    const grid = document.getElementById('main-app-grid');
    const dock = document.getElementById('dock-app-grid');
    grid.innerHTML = '';
    dock.innerHTML = '';

    coreApps.forEach(app => {
        const html = `<div class="app-icon" onclick="openApp('${app.id}', '${app.label}')">
            <div class="icon-inner" style="background: ${app.color}"><i class="${app.icon}"></i></div>
            ${app.dock ? '' : `<div class="app-label">${app.label}</div>`}
        </div>`;
        if (app.dock) dock.innerHTML += html;
        else grid.innerHTML += html;
    });

    availableApps.forEach(app => {
        if (installedApps.includes(app.id)) {
            grid.innerHTML += `<div class="app-icon" onclick="openApp('${app.id}', '${app.label}')">
                <div class="icon-inner" style="background: ${app.color}"><i class="${app.icon}"></i></div>
                <div class="app-label">${app.label}</div>
            </div>`;
        }
    });
}

function openApp(id, label) {
    currentApp = id;
    document.getElementById('current-app-name').innerText = label.toUpperCase();
    document.getElementById('app-container').classList.add('active');
    const content = document.getElementById('app-content-area');
    
    if (id === 'phone') {
        content.innerHTML = `<div class="phone-app" style="display: flex; flex-direction: column; gap: 15px; align-items: center; justify-content: center; height: 100%;">
            <div style="font-size: 24px; font-weight: 800; color: var(--accent); margin-bottom: 20px;">ENCRYPTED_CALLS</div>
            <div style="font-size: 11px; opacity: 0.5;">ENTER OPERATIVE SIGNATURE</div>
            <input type="text" placeholder="OPERATIVE_ID" style="background: rgba(255,255,255,0.05); border: 1px solid var(--glass-border); padding: 10px; border-radius: 8px; color: #fff; text-align: center; width: 80%;">
            <button class="phone-btn" style="width: 80%;">INITIATE_SECURE_COMMS</button>
        </div>`;
    } else if (id === 'contracts') {
        content.innerHTML = `<div class="contracts-app" style="display: flex; flex-direction: column; gap: 15px;">
            <div style="font-size: 10px; opacity: 0.5;">AVAILABLE_CONTRACTS</div>
            <div style="background: rgba(255,255,255,0.03); padding: 12px; border-radius: 8px; border: 1px solid var(--glass-border);">
                <div style="font-weight: 800; font-size: 12px;">VANGELICO_HEIST_SUPPORT</div>
                <div style="font-size: 9px; opacity: 0.5; margin-top: 5px;">Disable camera node sectors.</div>
                <div style="font-size: 10px; color: var(--accent); margin-top: 8px;">PAYOUT: 2500 RC</div>
            </div>
            <div style="background: rgba(255,255,255,0.03); padding: 12px; border-radius: 8px; border: 1px solid var(--glass-border);">
                <div style="font-weight: 800; font-size: 12px;">FLEEING_DRONE_ABDUCTION</div>
                <div style="font-size: 9px; opacity: 0.5; margin-top: 5px;">Retrieve exfiltrated Syndicate harddrives.</div>
                <div style="font-size: 10px; color: var(--accent); margin-top: 8px;">PAYOUT: 4000 RC</div>
            </div>
        </div>`;
    } else if (id === 'nexus') {
        content.innerHTML = `<div class="nexus-app">
            <div style="font-size: 10px; opacity: 0.5; margin-bottom: 20px;">ESTABLISHING_LINK...</div>
            <button class="phone-btn" onclick="triggerNexus()">ACCESS_HUB_INTERFACE</button>
            <div style="margin-top: 20px; font-size: 8px; opacity: 0.3;">REMOTE_ARCHITECT_SESSION_v4.0</div>
        </div>`;
    } else if (id === 'banking') {
        content.innerHTML = `<div class="banking-app">
            <div class="bank-card" style="background: #1a1a1a; border: 1px solid var(--glass-border); margin-bottom: 10px;">
                <span class="label">SECURE_CASH (USD)</span>
                <span class="value" id="bank-cash" style="color: #2ecc71;">$0.00</span>
            </div>
            <div class="bank-card" style="background: linear-gradient(135deg, #ffcc00, #cc9900); color: #000;">
                <span class="label" style="color: rgba(0,0,0,0.6);">RANSOM_CREDITS (RC)</span>
                <span class="value" id="bank-crypto">0.0 RC</span>
            </div>
            <div style="flex: 1;"></div>
            <button class="phone-btn" onclick="depositBitcoin()">CONVERT_BITCOIN_TO_RC</button>
        </div>`;
        fetchBalance();
    } else if (id === 'syndicate') {
        content.innerHTML = `<div class="syndicate-app">
            <div id="syndicate-info" style="margin-bottom: 20px;">
                <div style="font-size: 10px; opacity: 0.5;">ACTIVE_CELL</div>
                <div id="cell-name" style="font-size: 18px; font-weight: 800; color: var(--accent);">CONNECTING...</div>
            </div>
            <div style="font-size: 10px; opacity: 0.5; margin-bottom: 10px;">GLOBAL_HIERARCHY</div>
            <div id="leaderboard-list" style="display: flex; flex-direction: column; gap: 8px;"></div>
        </div>`;
        fetch(`https://${GetParentResourceName()}/getSyndicateData`, { method: 'POST' });
    } else if (id === 'logistics') {
        content.innerHTML = `<div class="logistics-app">
            <div style="font-size: 10px; opacity: 0.5; margin-bottom: 20px;">AERIAL_SUPPLY_CHAIN</div>
            <div class="logistics-card" style="background: rgba(255,255,255,0.03); padding: 15px; border-radius: 12px; margin-bottom: 15px;">
                <div style="font-size: 11px; font-weight: 800;">ELITE_OPERATIVE_CRATE</div>
                <div style="font-size: 9px; opacity: 0.5; margin-top: 5px;">CONTAINS: ARMOR, WEAPONS, FORENSIC_TOOLS</div>
                <div style="font-size: 10px; color: var(--accent); margin-top: 10px;">PRICE: 1500 RC</div>
                <button class="phone-btn" style="margin-top: 15px;" onclick="requestDrone('elite')">REQUEST_DROP</button>
            </div>
            <div style="margin-top: 10px; font-size: 8px; opacity: 0.3; text-align: center;">SIGNAL_STRENGTH: OPTIMAL</div>
        </div>`;
    } else if (id === 'appstore') {
        content.innerHTML = `<div class="app-store">
            ${availableApps.map(app => `
                <div style="display: flex; align-items: center; gap: 15px; margin-bottom: 15px; background: rgba(255,255,255,0.05); padding: 10px; border-radius: 12px;">
                    <div class="icon-inner" style="width: 40px; height: 40px; font-size: 16px; background: ${app.color}"><i class="${app.icon}"></i></div>
                    <div style="flex: 1;">
                        <div style="font-size: 11px; font-weight: 800;">${app.label}</div>
                        <div style="font-size: 8px; opacity: 0.5;">v1.2 // SECURE_SIGNAL</div>
                    </div>
                    <button class="phone-btn" style="padding: 5px 15px; width: 80px;" onclick="installApp('${app.id}')">${installedApps.includes(app.id) ? 'OPEN' : 'GET'}</button>
                </div>
            `).join('')}
        </div>`;
    } else if (id === 'settings') {
        content.innerHTML = `<div class="settings-app">
            <div class="setting-row">
                <span style="font-size: 11px; font-weight: 800;">FLIGHT_MODE</span>
                <div class="phone-btn" style="padding: 5px 10px;">OFF</div>
            </div>
            <div class="setting-row">
                <span style="font-size: 11px; font-weight: 800;">ENCRYPTION_LEVEL</span>
                <span style="color: var(--accent); font-size: 10px;">AES-256</span>
            </div>
            <div class="setting-row">
                <span style="font-size: 11px; font-weight: 800;">WALLPAPER</span>
                <div class="phone-btn" style="padding: 5px 10px;">CHANGE</div>
            </div>
        </div>`;
    } else if (id === 'messages') {
        content.innerHTML = `<div class="messages-app">
            <div class="msg-item">
                <div style="font-size: 10px; font-weight: 900; color: var(--accent);">UNKNOWN_SOURCE</div>
                <div style="font-size: 11px; margin-top: 5px;">The package is in position. Signal when clear.</div>
            </div>
            <div class="msg-item" style="opacity: 0.5;">
                <div style="font-size: 10px; font-weight: 900;">SYSTEM</div>
                <div style="font-size: 11px; margin-top: 5px;">Oasis Kernel update successful.</div>
            </div>
        </div>`;
    } else if (id === 'scanner') {
        content.innerHTML = `<div class="scanner-app">
            <div class="scanner-wave"></div>
            <div style="text-align: center; margin-top: 10px;">
                <div style="font-size: 12px; font-weight: 900;">SEARCHING_FREQUENCIES...</div>
                <div style="font-size: 9px; opacity: 0.5; margin-top: 5px;">NO_ACTIVE_THREADS_FOUND</div>
            </div>
        </div>`;
    } else if (id === 'darkweb') {
        content.innerHTML = `<div class="darkweb-app">
            <div style="background: #111; padding: 15px; border-radius: 12px; border: 1px solid #333;">
                <div style="font-size: 10px; color: #ff3e3e; font-weight: 900; margin-bottom: 10px;">!!! SECURITY_ALERT !!!</div>
                <div style="font-size: 11px; opacity: 0.8;">You are browsing an unindexed node. Trace protection active.</div>
            </div>
            <button class="phone-btn" style="background: #222; color: #fff;">VIEW_MARKET_LISTINGS</button>
        </div>`;
    } else if (id === 'squads') {
        content.innerHTML = `<div class="squads-app">
            <div id="squad-status" style="margin-bottom: 20px;">
                <div style="font-size: 10px; opacity: 0.5;">CURRENT_SQUAD</div>
                <div id="squad-id" style="font-size: 18px; font-weight: 800; color: var(--accent);">NO_ACTIVE_SQUAD</div>
            </div>
            <div id="squad-members" style="display: flex; flex-direction: column; gap: 8px; margin-bottom: 20px;">
                <!-- Members listed here -->
            </div>
            <div style="display: flex; flex-direction: column; gap: 10px;">
                <button class="phone-btn" id="squad-action-btn" onclick="toggleSquad()">CREATE_NEW_SQUAD</button>
                <button class="phone-btn" style="background: #333; color: #fff;" onclick="inviteOperative()">INVITE_NEARBY_OPERATIVE</button>
            </div>
        </div>`;
        fetch(`https://${GetParentResourceName()}/getSquadData`, { method: 'POST' });
    }
}

function requestDrone(type) {
    fetch(`https://${GetParentResourceName()}/requestDrone`, {
        method: 'POST',
        body: JSON.stringify({ type: type })
    }).then(res => res.json()).then(data => {
        if (data.success) {
            closePhone();
            lib.notify({ title: 'Logistics Initialized', description: 'Drone unit manifest in your sector. Stand by for delivery.', type: 'success' });
        }
    });
}

function triggerNexus() {
    closePhone();
    fetch(`https://${GetParentResourceName()}/triggerNexus`, { method: 'POST' });
}

function renderSyndicateData(data) {
    if (data.group) document.getElementById('cell-name').innerText = data.group.name.toUpperCase();
    const list = document.getElementById('leaderboard-list');
    if (data.leaderboard) {
        list.innerHTML = data.leaderboard.map((g, i) => `
            <div style="background: rgba(255,255,255,0.03); padding: 10px; border-radius: 8px; display: flex; justify-content: space-between;">
                <span style="font-size: 10px; font-weight: 800;">#${i+1} ${g.name}</span>
                <span style="font-size: 10px; color: var(--accent);">${g.influence || '0%'}</span>
            </div>
        `).join('');
    }
}

function fetchBalance() {
    fetch(`https://${GetParentResourceName()}/getBalance`, { method: 'POST' })
        .then(res => res.json())
        .then(data => {
            if (document.getElementById('bank-cash')) document.getElementById('bank-cash').innerText = '$' + data.bank.toLocaleString();
            if (document.getElementById('bank-crypto')) document.getElementById('bank-crypto').innerText = data.crypto + ' RC';
        });
}

function installApp(id) {
    fetch(`https://${GetParentResourceName()}/installApp`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: id })
    }).then(() => {
        if (!installedApps.includes(id)) {
            installedApps.push(id);
        }
        renderApps();
        openApp('appstore', 'App Store');
    });
}

function closePhone() {
    if (!isPhoneOpen) return;
    isPhoneOpen = false;
    const wrapper = document.getElementById('phone-wrapper');
    if (wrapper) wrapper.classList.remove('active');
    
    // Clear any active app state
    if (currentApp) closeApp();
    
    fetch(`https://${GetParentResourceName()}/closePhone`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    }).catch(err => console.error('Failed to notify client of phone closure:', err));
}

function closeApp() {
    currentApp = null;
    document.getElementById('app-container').classList.remove('active');
}

function handleHomeClick() {
    if (currentApp) {
        closeApp();
    } else {
        closePhone();
    }
}

function toggleSquad() {
    fetch(`https://${GetParentResourceName()}/toggleSquad`, { method: 'POST' });
}

function inviteOperative() {
    fetch(`https://${GetParentResourceName()}/inviteOperative`, { method: 'POST' });
}

function editSquadProfile() {
    fetch(`https://${GetParentResourceName()}/editSquadProfile`, { method: 'POST' });
}

function renderSquadData(squad) {
    const squadIdEl = document.getElementById('squad-id');
    const memberList = document.getElementById('squad-members');
    const actionBtn = document.getElementById('squad-action-btn');
    
    if (!squadIdEl) return;

    if (squad) {
        squadIdEl.innerText = squad.name || squad.id || "ACTIVE_SQUAD";
        actionBtn.innerText = "LEAVE_SQUAD";
        actionBtn.style.background = "#e74c3c";
        
        const repHtml = `
            <div style="display: flex; gap: 15px; align-items: center; background: var(--accent-dim); padding: 15px; border-radius: 12px; margin-bottom: 15px; border: 1px solid var(--accent);">
                <img src="${squad.logo || 'https://i.ibb.co/v3ZzXjD/tactical-silhouette.png'}" style="width: 50px; height: 50px; border-radius: 8px; object-fit: cover; border: 1px solid var(--accent);">
                <div>
                    <div style="font-size: 8px; font-weight: 900; opacity: 0.6;">SQUAD_RANK: ${squad.rank || "ROOKIE_UNIT"}</div>
                    <div style="font-size: 16px; font-weight: 900; color: var(--accent);">${squad.reputation || 0} RP</div>
                </div>
            </div>
            ${squad.leader ? `<button class="phone-btn" style="background: #333; color: var(--accent); border: 1px solid var(--accent); margin-bottom: 15px;" onclick="editSquadProfile()">EDIT_SQUAD_PROFILE</button>` : ''}
        `;
        
        memberList.innerHTML = repHtml + squad.members.map(m => `
            <div style="background: rgba(255,255,255,0.03); padding: 10px; border-radius: 8px; display: flex; align-items: center; gap: 10px;">
                <i class="fas fa-user-shield" style="color: ${m == squad.leader ? 'var(--accent)' : '#fff'};"></i>
                <span style="font-size: 11px; font-weight: 800;">OPERATIVE_${m}</span>
                ${m == squad.leader ? '<span style="font-size: 8px; background: var(--accent); color: #000; padding: 2px 5px; border-radius: 4px;">LEADER</span>' : ''}
            </div>
        `).join('');
    } else {
        squadIdEl.innerText = "NO_ACTIVE_SQUAD";
        actionBtn.innerText = "CREATE_NEW_SQUAD";
        actionBtn.style.background = "var(--accent)";
        memberList.innerHTML = '';
    }
}

window.addEventListener('keydown', (e) => {
    if (isPhoneOpen) {
        if (e.key === 'Escape' || e.key === 'Backspace') {
            if (currentApp) {
                closeApp();
            } else {
                closePhone();
            }
        } else if (e.key.toLowerCase() === 'm') {
            // Optional: Toggle close on M if same as open key
            closePhone();
        }
    }
});
