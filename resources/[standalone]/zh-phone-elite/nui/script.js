let isPhoneOpen = false;
let currentApp = null;
let installedApps = ['phone', 'messages', 'banking', 'settings', 'appstore', 'scanner', 'syndicate', 'nexus'];

const availableApps = [
    { id: 'nexus', label: 'Nexus Hub', icon: 'fas fa-microchip', color: '#1a1a1a' },
    { id: 'scanner', label: 'Threat Scanner', icon: 'fas fa-eye', color: '#e74c3c' },
    { id: 'darkweb', label: 'Darkweb', icon: 'fas fa-spider', color: '#1a1a1a' },
    { id: 'contracts', label: 'Contracts', icon: 'fas fa-file-contract', color: '#8e44ad' },
    { id: 'syndicate', label: 'Syndicate', icon: 'fas fa-dna', color: '#c0392b' },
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
    
    if (id === 'nexus') {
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

function closePhone() {
    isPhoneOpen = false;
    document.getElementById('phone-wrapper').classList.remove('active');
    fetch(`https://${GetParentResourceName()}/closePhone`, { method: 'POST' });
}

function closeApp() {
    currentApp = null;
    document.getElementById('app-container').classList.remove('active');
}

document.onkeydown = (e) => {
    if (e.which === 27 || e.which === 77) { // ESC or M
        if (currentApp) {
            closeApp();
        } else {
            closePhone();
        }
    }
};
