let currentApp = null;
let radioFrequency = 0.0;

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'openPhone') {
        document.getElementById('phone-wrapper').classList.add('visible');
        updateTime();
    } else if (data.action === 'closePhone') {
        document.getElementById('phone-wrapper').classList.remove('visible');
    } else if (data.action === 'updateSyndicate') {
        if (currentApp === 'syndicate') {
            renderSyndicate(data.payload);
        } else if (currentApp === 'leaderboard') {
            renderLeaderboard(data.payload.leaderboard);
        }
    } else if (data.action === 'startHackerGame') {
        startHackerGame(data.type, data.difficulty);
    }
});

function updateTime() {
    const now = new Date();
    const timeStr = now.getHours().toString().padStart(2, '0') + ':' + now.getMinutes().toString().padStart(2, '0');
    document.getElementById('phone-time').innerText = timeStr;
}
setInterval(updateTime, 1000);

// App Routing
document.querySelectorAll('.app-icon').forEach(icon => {
    icon.addEventListener('click', () => {
        if (icon.classList.contains('folder')) {
            const folder = icon.getAttribute('data-folder');
            openFolder(folder);
        } else {
            const app = icon.getAttribute('data-app');
            openApp(app);
        }
    });
});

const folderData = {
    ops: {
        name: 'OPERATIONS',
        apps: [
            { id: 'nexus', name: 'Ransom Hub', icon: 'microchip' },
            { id: 'quests', name: 'Ransom Log', icon: 'book' },
            { id: 'syndicate', name: 'Ransom Ops', icon: 'shield-halved' },
            { id: 'leaderboard', name: 'Ranks', icon: 'trophy' },
            { id: 'blackmarket', name: 'Ghost', icon: 'ghost' }
        ]
    },
    social: {
        name: 'SOCIAL_HUB',
        apps: [
            { id: 'phone', name: 'Comms', icon: 'phone' },
            { id: 'birdy', name: 'Birdy', icon: 'crow' },
            { id: 'messages', name: 'Signal', icon: 'message' },
            { id: 'contacts', name: 'Intel', icon: 'address-book' }
        ]
    },
    city: {
        name: 'CITY_SERVICES',
        apps: [
            { id: 'banking', name: 'Finance', icon: 'bank' },
            { id: 'housing', name: 'Oasis', icon: 'home' },
            { id: 'jobs', name: 'Work', icon: 'briefcase' },
            { id: 'nav', name: 'GPS', icon: 'location-arrow' }
        ]
    },
    hardware: {
        name: 'HARDWARE',
        apps: [
            { id: 'forge', name: 'Forge', icon: 'hammer' },
            { id: 'radio', name: 'Link', icon: 'radio' },
            { id: 'settings', name: 'Config', icon: 'cog' }
        ]
    }
};

function openFolder(folderId) {
    const data = folderData[folderId];
    const overlay = document.getElementById('folder-overlay');
    const name = document.getElementById('folder-name');
    const grid = document.getElementById('folder-app-grid');

    name.innerText = data.name;
    grid.innerHTML = '';

    data.apps.forEach(app => {
        const el = document.createElement('div');
        el.className = 'app-icon';
        el.innerHTML = `<div class="icon-inner"><i class="fas fa-${app.icon}"></i></div><span class="app-label">${app.name}</span>`;
        el.onclick = () => {
            overlay.style.display = 'none';
            openApp(app.id);
        };
        grid.appendChild(el);
    });

    overlay.style.display = 'flex';
}

function closeFolder() {
    document.getElementById('folder-overlay').style.display = 'none';
}

function openApp(app) {
    currentApp = app;
    const container = document.getElementById('app-container');
    const content = document.getElementById('app-content');
    const title = document.getElementById('app-title');

    container.classList.add('active');
    content.innerHTML = '<div style="text-align: center; margin-top: 50px;"><i class="fas fa-spinner fa-spin fa-2x" style="color: var(--accent)"></i></div>';

    if (app === 'syndicate') {
        title.innerText = 'Empire';
        fetch(`https://${GetParentResourceName()}/getSyndicateData`, { method: 'POST' });
    } else if (app === 'breach') {
        title.innerText = 'Breach';
        renderBreach();
    } else if (app === 'jobs') {
        title.innerText = 'Job Center';
        renderJobs();
    } else if (app === 'leaderboard') {
        title.innerText = 'Ranking';
        fetch(`https://${GetParentResourceName()}/getSyndicateData`, { method: 'POST' });
    } else if (app === 'forge') {
        title.innerText = 'Forge';
        renderForge();
    } else if (app === 'radio') {
        title.innerText = 'Radio';
        renderRadio();
    } else if (app === 'quests') {
        title.innerText = 'Nexus Hub';
        renderQuests();
    } else if (app === 'blackmarket') {
        title.innerText = 'The Ghost';
        renderBlackmarket();
    } else if (app === 'settings') {
        title.innerText = 'Pet Master';
        renderPets();
    } else if (app === 'notes') {
        title.innerText = 'Cloud Notes';
        renderNotes();
    } else if (app === 'browser') {
        title.innerText = 'Nexus Browser';
        renderBrowser();
    } else if (app === 'banking') {
        fetch(`https://${GetParentResourceName()}/openBanking`, { method: 'POST' });
    } else if (app === 'housing') {
        fetch(`https://${GetParentResourceName()}/openHousing`, { method: 'POST' });
    } else if (app === 'contacts') {
        title.innerText = 'Contacts';
        renderContacts();
    } else if (app === 'messages') {
        title.innerText = 'Messages';
        renderMessages();
    } else {
        title.innerText = app.charAt(0).toUpperCase() + app.slice(1);
        content.innerHTML = `<div style="text-align: center; margin-top: 50px; color: var(--text-dim)">
            <i class="fas fa-tools fa-3x" style="margin-bottom: 20px;"></i>
            <p>Application under maintenance.</p>
        </div>`;
    }
}

function closeApp() {
    if (currentApp) {
        document.getElementById('app-container').classList.remove('active');
        currentApp = null;
    } else {
        closePhone();
    }
}

function closePhone() {
    fetch(`https://${GetParentResourceName()}/closePhone`, { method: 'POST' });
    document.getElementById('phone-wrapper').classList.remove('visible');
    currentApp = null;
    document.getElementById('app-container').classList.remove('active');
}

// Renderers
function renderBreach() {
    const targets = [
        { name: 'PDM Showroom', security: 'High', status: 'Ready', reward: '+$150k' },
        { name: 'Paleto Bank', security: 'Maximum', status: 'Locked', reward: '+$500k' },
        { name: 'Casino Vault', security: 'Elite', status: 'In Progress', reward: '+$1.2M' }
    ];

    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card" style="border-left: 4px solid var(--accent);">
            <div style="font-size: 11px; color: var(--text-dim);">NETWORK STATUS</div>
            <div style="font-size: 18px; font-weight: 800; color: var(--success);">ONLINE_SECURE</div>
        </div>

        ${targets.map(t => `
            <div class="syndicate-card">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px;">
                    <div style="font-weight: 800; color: white;">${t.name}</div>
                    <div style="font-size: 10px; padding: 4px 8px; background: ${t.status === 'Ready' ? 'var(--success)' : 'var(--danger)'}; border-radius: 5px; color: black; font-weight: 800;">${t.status}</div>
                </div>
                <div class="stat-row"><span>Security</span><span style="color: var(--accent)">${t.security}</span></div>
                <div class="stat-row"><span>Est. Payoff</span><span style="color: var(--success)">${t.reward}</span></div>
                <button class="btn-action" style="margin-top: 10px; font-size: 11px; height: 35px;">Analyze Target</button>
            </div>
        `).join('')}
    `;
}

function renderWork() {
    const content = document.getElementById('app-content');
    const jobs = [
        { id: 'window_wash', label: 'Window Washing', pay: '$250/Site', stat: 'Stamina', icon: 'broom' },
        { id: 'heavy_lift', label: 'Warehouse Lifting', pay: '$15/Crate', stat: 'Strength', icon: 'box-open' },
        { id: 'delivery', label: 'Parcel Delivery', pay: '$500/Drop', stat: 'Stamina', icon: 'truck' }
    ];

    content.innerHTML = `
        <div class="syndicate-card" style="text-align: center; background: linear-gradient(rgba(255,255,255,0.05), transparent);">
            <i class="fas fa-briefcase fa-2x" style="color: var(--accent); margin-bottom: 10px;"></i>
            <h3>Employment_Center</h3>
            <p style="font-size: 11px; opacity: 0.5;">Available legal opportunities in Los Santos.</p>
        </div>

        ${jobs.map(j => `
            <div class="syndicate-card">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px;">
                    <div style="font-weight: 800; color: white;"><i class="fas fa-${j.icon}" style="margin-right: 10px; color: var(--accent);"></i>${j.label}</div>
                    <div style="font-size: 10px; padding: 4px 8px; background: rgba(0,255,163,0.1); border-radius: 5px; color: var(--accent); font-weight: 800;">+${j.stat}</div>
                </div>
                <div style="font-size: 11px; color: var(--text-secondary); margin-bottom: 15px;">Est. Pay: ${j.pay}</div>
                <button class="btn-action" style="height: 35px; font-size: 11px;" onclick="startJob('${j.id}')">START_SHIFT</button>
            </div>
        `).join('')}
    `;
}

window.startJob = (jobId) => {
    fetch(`https://${GetParentResourceName()}/startJob`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: jobId })
    });
};

function renderSyndicate(payload) {
    const content = document.getElementById('app-content');
    if (!payload.group) {
        content.innerHTML = `
            <div style="text-align: center; padding: 40px 10px;">
                <i class="fas fa-users-slash" style="font-size: 48px; color: var(--text-dim); margin-bottom: 20px;"></i>
                <h3>Unassociated</h3>
                <p style="color: var(--text-dim); font-size: 13px; margin-top: 10px;">Establish your own organization to unlock Syndicate features.</p>
            </div>
        `;
        return;
    }
    content.innerHTML = `
        <div class="syndicate-card" style="background: linear-gradient(135deg, rgba(175, 82, 222, 0.2), transparent);">
            <h2 style="font-weight: 800; letter-spacing: -1px; font-size: 24px;">${payload.group.name}</h2>
            <div style="display: flex; gap: 10px; margin-top: 10px;">
                <button class="btn-action" style="height: 30px; font-size: 10px;" onclick="renderSyndicateView('stats')">Empire</button>
                <button class="btn-action" style="height: 30px; font-size: 10px;" onclick="renderSyndicateView('leaderboard')">Ranks</button>
            </div>
        </div>

        <div id="syndicate-view-content">
            <div class="stat-row"><span>Influence Points</span><span style="color: var(--accent)">${payload.group.points}</span></div>
            <div class="stat-row"><span>Controlled Turfs</span><span>${payload.stats.turfCount}</span></div>
            <div class="stat-row"><span>Weekly Credits</span><span style="color: var(--success)">+$${payload.stats.profit.toLocaleString()}</span></div>
        </div>

        ${payload.hideout ? `
            <h4 style="font-size: 11px; margin: 20px 0 10px; color: var(--text-dim); letter-spacing: 2px;">HQ_LOCATION</h4>
            <div class="syndicate-card">
                <div style="font-weight: 800; color: white; margin-bottom: 5px;">${payload.hideout.label}</div>
                <div style="font-size: 11px; color: var(--text-secondary); margin-bottom: 15px;">Secure frequency locked to this sector.</div>
                <button class="btn-action" style="background: var(--accent); height: 40px;" onclick="setGPS(${payload.hideout.coords.x}, ${payload.hideout.coords.y}, '${payload.hideout.label}')">SET_GPS_COORDS</button>
            </div>
        ` : ''}

        <h4 style="font-size: 11px; margin: 20px 0 10px; color: var(--text-dim); letter-spacing: 2px;">LAUNDRY_SITES</h4>
        <div id="biz-list">
            ${payload.businesses.map(b => `
                <div class="syndicate-card" style="display: flex; justify-content: space-between; align-items: center; border-left: 2px solid var(--accent);">
                    <div>
                        <div style="font-size: 14px; font-weight: 800; color: white;">${b.name}</div>
                        <div style="font-size: 11px; color: var(--text-dim);">$${b.accumulated.toLocaleString()} Pending</div>
                    </div>
                    ${b.accumulated > 0 ? `<button onclick="collectFromPhone('${b.id}')" style="background: var(--success); border: none; padding: 6px 10px; border-radius: 6px; color: black; font-size: 10px; cursor: pointer; font-weight: 800;">WASH</button>` : ''}
                </div>
            `).join('')}
        </div>
    `;
}

window.renderSyndicateView = (view) => {
    const viewContent = document.getElementById('syndicate-view-content');
    if (view === 'leaderboard') {
        viewContent.innerHTML = `
            <div class="stat-row" style="border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 10px; margin-bottom: 10px;">
                <span style="font-weight: 800;">TOP SYNDICATES</span>
                <span style="color: var(--accent)">PROFIT</span>
            </div>
            <div class="stat-row"><span>1. The Lost</span><span style="color: var(--success)">$1.2M</span></div>
            <div class="stat-row"><span>2. Vagos Intl</span><span style="color: var(--success)">$850k</span></div>
            <div class="stat-row"><span>3. Ballas Elite</span><span style="color: var(--success)">$420k</span></div>
        `;
    } else {
        viewContent.innerHTML = `
            <div class="stat-row"><span>Influence Points</span><span style="color: var(--accent)">DATA_SECURE</span></div>
            <div class="stat-row"><span>Controlled Turfs</span><span>4</span></div>
            <div class="stat-row"><span>Weekly Credits</span><span style="color: var(--success)">+$25,000</span></div>
        `;
    }
}

// Job Center App
function renderJobs() {
    const jobs = [
        { id: 'unemployed', label: 'Unemployed', icon: 'fa-user-slash', color: 'var(--text-dim)' },
        { id: 'taxi', label: 'Taxi Driver', icon: 'fa-taxi', color: '#f1c40f' },
        { id: 'garbage', label: 'Sanitation (Scavenging)', icon: 'fa-trash', color: '#2ecc71' },
        { id: 'tow', label: 'Towing Service', icon: 'fa-truck-pickup', color: '#e67e22' },
        { id: 'trucker', label: 'Logistics', icon: 'fa-truck', color: '#3498db' }
    ];

    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card" style="text-align: center; border-bottom: 2px solid var(--accent);">
            <h4 style="margin-bottom: 5px;">Employment Hub</h4>
            <p style="color: var(--text-dim); font-size: 11px;">Select a vocation to begin earning legal tender.</p>
        </div>

        ${jobs.map(j => `
            <div class="syndicate-card" style="display: flex; justify-content: space-between; align-items: center;">
                <div style="display: flex; align-items: center; gap: 15px;">
                    <div style="width: 40px; height: 40px; background: rgba(255,255,255,0.05); border-radius: 10px; display: flex; align-items: center; justify-content: center; color: ${j.color}; font-size: 18px;">
                        <i class="fas ${j.icon}"></i>
                    </div>
                    <div>
                        <div style="font-weight: 800; color: white;">${j.label}</div>
                        <div style="font-size: 10px; color: var(--text-dim);">City Contract Available</div>
                    </div>
                </div>
                <button class="btn-action" onclick="setJob('${j.id}')" style="width: auto; padding: 6px 12px; font-size: 10px;">APPLY</button>
            </div>
        `).join('')}
    `;
}

window.setJob = (jobId) => {
    fetch(`https://${GetParentResourceName()}/setJob`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: jobId })
    });
};

function renderRadio() {
    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="radio-display">
            <i class="fas fa-broadcast-tower" style="font-size: 40px; color: var(--text-dim); margin-bottom: 20px;"></i>
            <div class="freq-box" id="radio-freq">${radioFrequency.toFixed(1)}</div>
            <div style="color: var(--text-dim); font-size: 12px; letter-spacing: 2px;">MEGAHERTZ</div>
        </div>

        <div class="dial-controls">
            <div class="dial-btn" onclick="changeFreq(-1.0)"><i class="fas fa-minus"></i></div>
            <div class="dial-btn" onclick="changeFreq(1.0)"><i class="fas fa-plus"></i></div>
        </div>

        <div style="margin-top: 50px;">
            <button class="btn-action" onclick="setRadioFreq()" style="background: ${radioFrequency > 0 ? 'var(--success)' : 'var(--accent)'}">
                ${radioFrequency > 0 ? 'DISCONNECT' : 'CONNECT'}
            </button>
        </div>

        <div style="margin-top: 30px; text-align: center; font-size: 11px; color: var(--text-dim);">
            Encrypted Radio: Active
        </div>
    `;
}

window.changeFreq = (amt) => {
    radioFrequency = Math.max(0, Math.min(999, radioFrequency + amt));
    document.getElementById('radio-freq').innerText = radioFrequency.toFixed(1);
};

window.setRadioFreq = () => {
    fetch(`https://${GetParentResourceName()}/setRadioFreq`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ freq: radioFrequency })
    });
    renderRadio();
};


function renderForge() {
    const recipes = [
        { id: 'lockpick', label: 'Lockpick', cost: '5x Scrap' },
        { id: 'thermite', label: 'Thermite Charge', cost: '5x Scrap, 2x Prec' },
        { id: 'hacking_laptop', label: 'Hacking Laptop', cost: '20x Elec, 5x Plas' },
        { id: 'master_keycard', label: 'Master Keycard', cost: '50x Elec, 1x Laptop' },
        { id: 'gps_tracker', label: 'GPS Tracker', cost: '15x Elec, 5x Plas' }
    ];

    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card" style="background: var(--warning); color: #333; font-weight: 600; text-align: center;">
            <i class="fas fa-triangle-exclamation"></i> DO NOT REVEAL SCHEMATICS
        </div>
        ${recipes.map(r => `
            <div class="syndicate-card">
                <div style="font-weight: 700; margin-bottom: 5px;">${r.label}</div>
                <div style="font-size: 11px; color: var(--text-dim); margin-bottom: 12px;">Requires: ${r.cost}</div>
                <div style="background: rgba(255,255,255,0.05); padding: 5px; border-radius: 4px; font-size: 9px; text-align: center; color: var(--accent);">USE PHYSICAL WORKBENCH</div>
            </div>
        `).join('')}
    `;
}

// Nexus Quests App
function renderNotes() {
    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card" style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--border); padding-bottom: 15px;">
            <div style="font-size: 14px; font-weight: 800;">ENCRYPTED_LOGS</div>
            <button class="btn-action" style="width: 35px; height: 35px; border-radius: 50%; display: flex; align-items: center; justify-content: center;" onclick="createNewNote()"><i class="fas fa-plus"></i></button>
        </div>
        <div id="notes-container" style="margin-top: 15px; display: flex; flex-direction: column; gap: 10px;">
            <div class="syndicate-card">
                <div style="font-weight: 800; color: white;">Drop Location: Boneyard</div>
                <div style="font-size: 11px; opacity: 0.5;">Shared by: The Ghost</div>
                <button class="btn-action" style="margin-top: 10px; height: 30px; font-size: 10px;" onclick="shareNote(1)">SHARE_CONTACT</button>
            </div>
        </div>
    `;
}
function renderQuests() {
    const quests = [
        { id: 1, title: 'The Silent Partner', desc: 'Find the contact at the docks.', reward: '+$5,000', status: 'Active' },
        { id: 2, title: 'Data Extraction', desc: 'Hack the FIB terminal in the city.', reward: '+$12,500', status: 'Locked' }
    ];

    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card" style="border-left: 4px solid var(--success);">
            <div style="font-size: 11px; color: var(--text-dim);">SYSTEM_MESSAGE</div>
            <div style="font-size: 15px; font-weight: 700;">Incoming transmissions found.</div>
        </div>

        ${quests.map(q => `
            <div class="syndicate-card" style="opacity: ${q.status === 'Locked' ? '0.5' : '1'}">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px;">
                    <div style="font-weight: 800; color: var(--accent);">${q.title}</div>
                    <div style="font-size: 10px; color: var(--text-dim);">${q.status}</div>
                </div>
                <div style="font-size: 12px; margin-bottom: 12px; color: white;">${q.desc}</div>
                <div style="display: flex; justify-content: space-between; align-items: center;">
                    <div style="color: var(--success); font-weight: 800; font-size: 12px;">${q.reward}</div>
                    ${q.status === 'Active' ? `<button class="btn-action" style="width: auto; padding: 6px 12px; font-size: 10px;">TRACK</button>` : ''}
                </div>
            </div>
        `).join('')}
    `;
}

// The Ghost (Blackmarket) App
function renderBlackmarket() {
    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card" style="text-align: center; border: 1px solid var(--danger); background: rgba(255,51,102,0.05);">
            <i class="fas fa-user-secret fa-3x" style="color: var(--danger); margin-bottom: 15px;"></i>
            <h4 style="color: var(--danger);">THE GHOST</h4>
            <p style="font-size: 11px; color: var(--text-dim); margin-top: 5px;">"The shadows move when you stop looking."</p>
        </div>

        <div class="syndicate-card">
            <div style="font-size: 11px; color: var(--text-dim); margin-bottom: 5px;">CURRENT_LOCATION</div>
            <div style="font-weight: 800; color: white; letter-spacing: 1px;" id="ghost-loc">SEARCHING_SIGNAL...</div>
            <div style="font-size: 10px; color: var(--accent); margin-top: 5px;">Signal Decrypted: 12.5%</div>
        </div>

        <button class="btn-action" style="background: var(--danger); margin-top: 10px;" onclick="trackGhost()">PING_SIGNAL</button>
        
        <div style="margin-top: 30px; padding: 0 10px;">
            <div style="font-size: 10px; color: var(--text-dim); margin-bottom: 15px;">ENCRYPTED_MESSAGE</div>
            <p style="font-size: 13px; font-style: italic; color: white;">"Meet me where the ships go to die. I have the hardware you need."</p>
        </div>
    `;
    
    fetch(`https://${GetParentResourceName()}/getGhostStatus`, { method: 'POST' });
}

window.trackGhost = () => {
    fetch(`https://${GetParentResourceName()}/trackGhost`, { method: 'POST' });
    lib.notify({ title: 'Signal Sent', description: 'Attempting to triangulate Ghost position...', type: 'inform' });
};

// Settings & Customization
function renderSettings() {
    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card">
            <h4 style="margin-bottom: 15px;">Display Appearance</h4>
            <div style="display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px;">
                <div class="color-swatch" style="background: #af52de;" onclick="setAccent('#af52de')"></div>
                <div class="color-swatch" style="background: #34c759;" onclick="setAccent('#34c759')"></div>
                <div class="color-swatch" style="background: #007aff;" onclick="setAccent('#007aff')"></div>
                <div class="color-swatch" style="background: #ff9500;" onclick="setAccent('#ff9500')"></div>
                <div class="color-swatch" style="background: #f1c40f;" onclick="setAccent('#f1c40f')"></div>
                <div class="color-swatch" style="background: #00ffcc;" onclick="setAccent('#00ffcc')"></div>
                <div class="color-swatch" style="background: #e74c3c;" onclick="setAccent('#e74c3c')"></div>
                <div class="color-swatch" style="background: #ffffff;" onclick="setAccent('#ffffff')"></div>
            </div>
        </div>

        <div class="syndicate-card">
            <h4 style="margin-bottom: 15px;">Wallpapers</h4>
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px;">
                <div class="wp-thumb" style="background-image: url('https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=200');" onclick="setWallpaper('https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800')"></div>
                <div class="wp-thumb" style="background-image: url('https://images.unsplash.com/photo-1635776062127-d379bfcba9f8?w=200');" onclick="setWallpaper('https://images.unsplash.com/photo-1635776062127-d379bfcba9f8?w=800')"></div>
            </div>
        </div>

        <div style="text-align: center; color: var(--text-dim); font-size: 11px; margin-top: 20px;">
            Software Version: ZH-OS 2.1<br>
            Serial Number: ZX-99120
        </div>
    `;
}

window.setAccent = (color) => {
    document.documentElement.style.setProperty('--accent', color);
    localStorage.setItem('phone-accent', color);
};

window.setWallpaper = (url) => {
    document.getElementById('phone-wrapper').style.backgroundImage = `url('${url}')`;
    localStorage.setItem('phone-wallpaper', url);
};

// Pet Master App
function renderPets() {
    const pets = [
        { id: 'parrot', label: 'Shoulder Parrot', type: 'Premium' },
        { id: 'monkey', label: 'Shoulder Monkey', type: 'Elite' },
        { id: 'dog', label: 'German Shepherd', type: 'Follower' },
        { id: 'cat', label: 'Stray Cat', type: 'Follower' }
    ];

    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="syndicate-card" style="text-align: center;">
            <i class="fas fa-paw fa-3x" style="color: var(--accent); margin-bottom: 15px;"></i>
            <h4 style="margin-bottom: 5px;">Active Companion</h4>
            <p style="color: var(--text-dim); font-size: 12px;">Manage your active pets here.</p>
        </div>

        ${pets.map(p => `
            <div class="syndicate-card" style="display: flex; justify-content: space-between; align-items: center;">
                <div>
                    <div style="font-weight: 600;">${p.label}</div>
                    <div style="font-size: 11px; color: var(--text-dim);">${p.type}</div>
                </div>
                <button class="btn-action" onclick="spawnPet('${p.id}')" style="width: auto; padding: 8px 15px; font-size: 12px;">Summon</button>
            </div>
        `).join('')}

        <button class="btn-action" onclick="removePets()" style="background: var(--danger); margin-top: 20px;">Dismiss All Pets</button>
    `;
}

window.spawnPet = (id) => {
    fetch(`https://${GetParentResourceName()}/spawnPet`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id })
    });
};

window.removePets = () => {
    fetch(`https://${GetParentResourceName()}/removePets`, { method: 'POST' });
};

// Initialization
const savedAccent = localStorage.getItem('phone-accent');
if (savedAccent) document.documentElement.style.setProperty('--accent', savedAccent);

const savedWP = localStorage.getItem('phone-wallpaper');
if (savedWP) document.getElementById('phone-wrapper').style.backgroundImage = `url('${savedWP}')`;

// Minigame Logic
let simonSequence = [];
let playerSequence = [];

function startHackerGame(type, difficulty) {
    document.getElementById('hack-container').style.display = 'flex';
    document.getElementById('home-screen').style.display = 'none';
    
    const seqDisplay = document.getElementById('hack-sequence');
    const input = document.getElementById('hack-input');
    const grid = document.getElementById('hack-grid');

    seqDisplay.style.display = 'none';
    input.style.display = 'none';
    grid.style.display = 'none';

    if (type === 'memory') {
        const sequence = Math.floor(1000 + Math.random() * 9000).toString();
        seqDisplay.style.display = 'block';
        seqDisplay.innerText = sequence;
        
        setTimeout(() => {
            seqDisplay.innerText = '****';
            input.style.display = 'block';
            input.value = '';
            input.focus();
        }, 2000);
        
        input.onkeydown = (e) => {
            if (e.key === 'Enter') finishHackerGame(input.value === sequence);
        };
    } else if (type === 'simon') {
        grid.style.display = 'grid';
        simonSequence = [];
        playerSequence = [];
        for(let i=0; i<4; i++) simonSequence.push(Math.floor(1 + Math.random() * 9));
        playSimonSequence();
    }
}

async function playSimonSequence() {
    for (let id of simonSequence) {
        await new Promise(r => setTimeout(r, 600));
        const btn = document.querySelector(`.hack-btn[data-id="${id}"]`);
        btn.classList.add('active');
        await new Promise(r => setTimeout(r, 400));
        btn.classList.remove('active');
    }
}

document.querySelectorAll('.hack-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        const id = parseInt(btn.getAttribute('data-id'));
        btn.classList.add('active');
        setTimeout(() => btn.classList.remove('active'), 200);
        playerSequence.push(id);
        if (playerSequence[playerSequence.length-1] !== simonSequence[playerSequence.length-1]) finishHackerGame(false);
        else if (playerSequence.length === simonSequence.length) finishHackerGame(true);
    });
});

function finishHackerGame(success) {
    document.getElementById('hack-container').style.display = 'none';
    document.getElementById('home-screen').style.display = 'flex';
    fetch(`https://${GetParentResourceName()}/hackerGameResult`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ success })
    });
}

function craftItem(id) {
    fetch(`https://${GetParentResourceName()}/craftItem`, { method: 'POST', body: JSON.stringify({ id }) });
}

function collectFromPhone(id) {
    fetch(`https://${GetParentResourceName()}/collectBusiness`, { method: 'POST', body: JSON.stringify({ id }) });
}

// Call Logic
window.toggleSpeaker = () => {
    const btn = document.getElementById('btn-speaker');
    btn.classList.toggle('active');
    fetch(`https://${GetParentResourceName()}/toggleSpeaker`, { method: 'POST' });
};

window.toggleRadioMute = () => {
    const btn = document.getElementById('btn-mute-radio');
    btn.classList.toggle('active');
    fetch(`https://${GetParentResourceName()}/toggleRadioMute`, { method: 'POST' });
};

window.toggleCallMute = () => {
    const btn = document.getElementById('btn-mute-call');
    btn.classList.toggle('active');
    fetch(`https://${GetParentResourceName()}/toggleCallMute`, { method: 'POST' });
};

window.acceptCall = () => {
    document.getElementById('call-status').innerText = '00:01';
    fetch(`https://${GetParentResourceName()}/acceptCall`, { method: 'POST' });
};

window.endCall = () => {
    document.getElementById('call-overlay').style.display = 'none';
    fetch(`https://${GetParentResourceName()}/endCall`, { method: 'POST' });
};

// Browser App Logic
function renderBrowser(url = '') {
    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="browser-wrapper">
            <div class="browser-url-bar">
                <i class="fas fa-lock" style="font-size: 10px; color: var(--success); margin-right: 10px;"></i>
                <input type="text" id="browser-url" placeholder="Enter URL..." value="${url}">
                <button onclick="navigateBrowser()"><i class="fas fa-arrow-right"></i></button>
            </div>
            <div id="browser-content" class="browser-body">
                ${url ? getBrowserPage(url) : `
                    <div style="text-align: center; margin-top: 50px; color: var(--text-dim);">
                        <i class="fas fa-search fa-3x" style="margin-bottom: 20px;"></i>
                        <h3>Nexus Search</h3>
                        <p style="font-size: 12px; margin-top: 10px;">Securely browsing the underworld.</p>
                        <div style="display: flex; flex-direction: column; gap: 10px; margin-top: 30px;">
                            <div class="syndicate-card" onclick="renderBrowser('/recipes')" style="cursor: pointer;">/recipes</div>
                            <div class="syndicate-card" onclick="renderBrowser('/help')" style="cursor: pointer;">/help</div>
                            <div class="syndicate-card" onclick="renderBrowser('/schematics')" style="cursor: pointer;">/schematics</div>
                        </div>
                    </div>
                `}
            </div>
        </div>
    `;

    document.getElementById('browser-url').onkeydown = (e) => {
        if (e.key === 'Enter') navigateBrowser();
    };
}

window.navigateBrowser = () => {
    const url = document.getElementById('browser-url').value;
    renderBrowser(url);
};

function getBrowserPage(url) {
    if (url === '/recipes') {
        return `
            <div class="syndicate-card">
                <h4 style="color: var(--accent); margin-bottom: 10px;">CRIMINAL RECIPES</h4>
                <div class="stat-row"><span>Lockpick</span><span>5x Scrap</span></div>
                <div class="stat-row"><span>Thermite</span><span>10x Scrap, 2x Chemical</span></div>
                <div class="stat-row"><span>Drill Bit</span><span>15x Metal, 5x Rubber</span></div>
                <div class="stat-row"><span>Signal Jammer</span><span>20x Electronics</span></div>
            </div>
        `;
    } else if (url === '/help') {
        return `
            <div class="syndicate-card">
                <h4 style="color: var(--success); margin-bottom: 10px;">OASIS SUPPORT</h4>
                <p style="font-size: 12px; margin-bottom: 10px;">Welcome to Oasis. Use your hub to track XP and VIP status.</p>
                <div style="font-size: 11px; opacity: 0.7;">
                    • Press [K] for Main Hub<br>
                    • Use Hacking Laptop at Digital Den<br>
                    • Visit Black Market for high-tier USBs<br>
                    • <span style="color: var(--accent);">SCAVENGING:</span> Search city bins while on Garbage Shift to find rare mechanic parts.
                </div>
            </div>
        `;
    } else if (url === '/schematics') {
        return `
            <div class="syndicate-card" style="border: 1px solid var(--warning);">
                <h4 style="color: var(--warning); margin-bottom: 10px;">CLASSIFIED SCHEMATICS</h4>
                <p style="font-size: 11px; margin-bottom: 15px; opacity: 0.8;">Hacking USB Tier Progression:</p>
                <div class="stat-row"><span>USB Mk.I</span><span>2 Slots // ATM/GPS</span></div>
                <div class="stat-row"><span>USB Mk.II</span><span>4 Slots // Vault/Radio</span></div>
                <div class="stat-row"><span>USB Mk.III</span><span>8 Slots // Military/Full</span></div>
            </div>
        `;
    } else {
        return `
            <div style="text-align: center; margin-top: 50px;">
                <i class="fas fa-exclamation-triangle fa-2x" style="color: var(--danger); margin-bottom: 10px;"></i>
                <p>404: Signal Not Found</p>
                <button onclick="renderBrowser('')" class="btn-action" style="margin-top: 20px;">Return Home</button>
            </div>
        `;
    }
}

document.onkeydown = (e) => { if (e.key === 'Escape') closeApp(); };

function renderContacts() {
    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div class="browser-url-bar" style="margin-bottom: 15px;">
            <i class="fas fa-search" style="font-size: 10px; color: var(--text-dim); margin-right: 10px;"></i>
            <input type="text" id="contact-search" placeholder="Search contacts..." onkeyup="searchContacts()">
        </div>
        <div id="contacts-list" style="display: flex; flex-direction: column; gap: 8px;">
            <div class="syndicate-card" style="display: flex; align-items: center; gap: 15px;">
                <div style="width: 35px; height: 35px; background: var(--accent); border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 800; color: black;">G</div>
                <div>
                    <div style="font-weight: 700;">The Ghost</div>
                    <div style="font-size: 10px; color: var(--text-dim);">ENCRYPTED_SIGNAL</div>
                </div>
            </div>
            <div class="syndicate-card" style="display: flex; align-items: center; gap: 15px;">
                <div style="width: 35px; height: 35px; background: #34c759; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 800; color: black;">D</div>
                <div>
                    <div style="font-weight: 700;">Downtown Cab Co</div>
                    <div style="font-size: 10px; color: var(--text-dim);">555-0100</div>
                </div>
            </div>
        </div>
    `;
}

function renderMessages() {
    const content = document.getElementById('app-content');
    content.innerHTML = `
        <div id="messages-list" style="display: flex; flex-direction: column; gap: 10px;">
            <div class="syndicate-card" style="border-left: 3px solid var(--accent);">
                <div style="display: flex; justify-content: space-between; margin-bottom: 5px;">
                    <span style="font-weight: 800; color: var(--accent);">The Ghost</span>
                    <span style="font-size: 9px; color: var(--text-dim);">14:02</span>
                </div>
                <p style="font-size: 12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">Meet me at the boneyard. Bring the hardware.</p>
            </div>
            <div class="syndicate-card">
                <div style="display: flex; justify-content: space-between; margin-bottom: 5px;">
                    <span style="font-weight: 800;">Maze Bank</span>
                    <span style="font-size: 9px; color: var(--text-dim);">Yesterday</span>
                </div>
                <p style="font-size: 12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">Your daily transaction report is available.</p>
            </div>
        </div>
    `;
}

function openApp(appId) {
    currentApp = appId;
    const screens = document.querySelectorAll('.app-screen');
    screens.forEach(s => s.classList.remove('active'));
    
    const target = document.getElementById(`app-${appId}`);
    if (target) {
        target.classList.add('active');
        document.getElementById('home-screen').style.display = 'none';
    } else {
        document.getElementById('home-screen').style.display = 'block';
    }

    if (appId === 'birdy') {
        renderBirdy();
    } else if (appId === 'nexus') {
        renderNexusHub();
    } else if (appId === 'quests') {
        renderQuestlog();
    } else if (appId === 'leaderboard') {
        renderLeaderboard();
    } else if (appId === 'syndicate') {
        $.post('https://zh-phone-elite/getSyndicateData');
    }
}

function renderQuestlog() {
    const container = document.getElementById('app-birdy');
    container.innerHTML = `
        <div class="birdy-container">
            <div class="birdy-header">
                <span>RANSOM_OBJECTIVES</span>
            </div>
            <div class="birdy-feed">
                <div class="birdy-tweet">
                    <div class="tweet-user">INDUSTRIAL_INITIATION</div>
                    <div class="tweet-content">Task: Extract 10x Gold Ore from the Quarry.<br>Reward: 500 XP, $5,000</div>
                </div>
                <div class="birdy-tweet">
                    <div class="tweet-user">CYBER_WARFARE_BASICS</div>
                    <div class="tweet-content">Task: Successfully siphon 1x Bitcoin Miner.<br>Reward: 1000 XP, Hacking USB</div>
                </div>
                <div class="birdy-tweet">
                    <div class="tweet-user">SYNDICATE_ENFORCER</div>
                    <div class="tweet-content">Task: Complete 1x Convenience Store Robbery.<br>Reward: 750 XP, Tier 1 Gloves</div>
                </div>
            </div>
        </div>
    `;
}

function renderNexusHub() {
    const container = document.getElementById('app-birdy'); // Using same viewport for now
    container.innerHTML = `
        <div class="birdy-container">
            <div class="birdy-header">
                <span>NEXUS MASTER HUB</span>
            </div>
            <div class="birdy-feed">
                <div class="birdy-tweet" onclick="ExecuteNexus('guide')">
                    <div class="tweet-user"><i class="fas fa-book"></i> GUIDEBOOK</div>
                    <div class="tweet-content">Full Operational Intelligence & City Manuals.</div>
                </div>
                <div class="birdy-tweet" onclick="ExecuteNexus('spawnnpc')">
                    <div class="tweet-user"><i class="fas fa-users"></i> PED_MANAGER</div>
                    <div class="tweet-content">Spawn and save persistent NPCs city-wide.</div>
                </div>
                <div class="birdy-tweet" onclick="ExecuteNexus('clothing')">
                    <div class="tweet-user"><i class="fas fa-shirt"></i> CLOTHING_EDITOR</div>
                    <div class="tweet-content">Manage shop stock and chain accessories.</div>
                </div>
                <div class="birdy-tweet" onclick="ExecuteNexus('pos')">
                    <div class="tweet-user"><i class="fas fa-cash-register"></i> POS_SYSTEMS</div>
                    <div class="tweet-content">Monitor and configure business checkout terminals.</div>
                </div>
                <div class="birdy-tweet" onclick="ExecuteNexus('casino')">
                    <div class="tweet-user"><i class="fas fa-clover"></i> CASINO_CONTROL</div>
                    <div class="tweet-content">Toggle gambling tables and payout rates.</div>
                </div>
                <div class="birdy-tweet" onclick="ExecuteNexus('market')">
                    <div class="tweet-user"><i class="fas fa-city"></i> PROPERTY_MARKET</div>
                    <div class="tweet-content">View and navigate to all available houses and businesses.</div>
                </div>
                <div class="birdy-tweet" onclick="ExecuteNexus('coords')">
                    <div class="tweet-user"><i class="fas fa-location-crosshairs"></i> SPATIAL_ANALYSIS</div>
                    <div class="tweet-content">Extract current coordinates and heading for development.</div>
                </div>
                <div class="birdy-tweet" onclick="ExecuteNexus('props')">
                    <div class="tweet-user"><i class="fas fa-box"></i> PROP_CONSTRUCTION</div>
                    <div class="tweet-content">Spawn and position permanent physical props.</div>
                </div>
            </div>
        </div>
    `;
}

function renderPropertyMarket() {
    const container = document.getElementById('app-birdy');
    container.innerHTML = `
        <div class="birdy-container">
            <div class="birdy-header">
                <span>OASIS MARKET TRACKER</span>
            </div>
            <div class="market-list" id="market-feed">
                <!-- Data will be injected here -->
                <div class="no-item" style="padding: 20px;">Scanning for active listings...</div>
            </div>
            <div class="action-footer" style="padding: 10px;">
                <button class="btn" onclick="ExecuteNexus('add_house')">ADD_HOUSE</button>
                <button class="btn" onclick="ExecuteNexus('add_biz')">ADD_BUSINESS</button>
            </div>
        </div>
    `;
    $.post('https://zh-phone-elite/getPropertyData');
}

function ExecuteNexus(action) {
    if (action === 'guide') {
        $.post('https://zh-phone-elite/closePhone');
        setTimeout(() => { TriggerEvent('zh-nexus:client:openGuide'); }, 500);
    } else if (action === 'spawnnpc') {
        $.post('https://zh-phone-elite/closePhone');
        setTimeout(() => { ExecuteCommand('buildnpc'); }, 500);
    } else if (action === 'market') {
        renderPropertyMarket();
    } else if (action === 'add_house') {
        $.post('https://zh-phone-elite/closePhone');
        setTimeout(() => { ExecuteCommand('createlisting'); }, 500);
    } else if (action === 'add_biz') {
        $.post('https://zh-phone-elite/closePhone');
        setTimeout(() => { ExecuteCommand('createbiz'); }, 500);
    } else if (action === 'coords') {
        $.post('https://zh-phone-elite/closePhone');
        setTimeout(() => { ExecuteCommand('coords'); }, 500);
    } else if (action === 'props') {
        $.post('https://zh-phone-elite/closePhone');
        setTimeout(() => { ExecuteCommand('spawnprop'); }, 500);
    } else {
        fetch('https://zh-phone-elite/nexusAction', {
            method: 'POST',
            body: JSON.stringify({ action: action })
        });
    }
}

function renderBirdy() {
    const container = document.getElementById('app-birdy');
    container.innerHTML = `
        <div class="birdy-container">
            <div class="birdy-header">
                <span>BIRDY</span>
                <i class="fas fa-search"></i>
            </div>
            <div id="birdy-feed" class="birdy-feed">
                <!-- Feed loaded dynamically -->
            </div>
            <div class="birdy-post-btn" onclick="postBirdy()">
                <i class="fas fa-plus"></i>
            </div>
        </div>
    `;

    $.post('https://zh-phone-elite/getBirdyTweets', JSON.stringify({}), function(tweets) {
        const feed = document.getElementById('birdy-feed');
        if (tweets && tweets.length > 0) {
            feed.innerHTML = '';
            tweets.forEach(t => {
                const el = document.createElement('div');
                el.className = 'birdy-tweet';
                el.innerHTML = `
                    <div class="tweet-user">${t.author} ${t.verified ? '<i class="fas fa-check-circle"></i>' : ''}</div>
                    <div class="tweet-content">${t.message}</div>
                `;
                feed.appendChild(el);
            });
        } else {
            feed.innerHTML = '<p style="text-align:center; margin-top:20px; font-size:12px; color:var(--text-dim);">No one is talking right now...</p>';
        }
    });
}

function postBirdy() {
    const msg = prompt("What's happening?");
    if (msg) {
        $.post('https://zh-phone-elite/postBirdy', JSON.stringify({ message: msg }), function() {
            renderBirdy();
        });
    }
}
