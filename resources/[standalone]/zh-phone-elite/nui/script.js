let isPhoneOpen = false;
let isLocked = true;
let currentApp = null;
let isEditMode = false;

// State management
let installedApps = ['phone', 'messages', 'banking', 'settings', 'appstore'];
let availableApps = [
    { id: 'syndicate', label: 'Syndicate', icon: 'fas fa-users-viewfinder', color: '#e74c3c' },
    { id: 'darkweb', label: 'Darkweb', icon: 'fas fa-spider', color: '#1a1a1a' },
    { id: 'housing', label: 'Housing', icon: 'fas fa-house-chimney-window', color: '#5856d6' },
    { id: 'instapixel', label: 'InstaPixel', icon: 'fab fa-instagram', color: '#e4405f' },
    { id: 'birdy', label: 'Birdy', icon: 'fab fa-twitter', color: '#1da1f2' },
    { id: 'contracts', label: 'Contracts', icon: 'fas fa-file-contract', color: '#8e44ad' },
];

let coreApps = [
    { id: 'boot', label: 'Boot Menu', icon: 'fas fa-terminal', color: '#333' },
    { id: 'phone', label: 'Calls', icon: 'fas fa-phone-flip', color: '#4cd964', dock: true },
    { id: 'messages', label: 'Messages', icon: 'fas fa-message', color: '#007aff', dock: true },
    { id: 'banking', label: 'Banking', icon: 'fas fa-building-columns', color: '#22c55e' },
    { id: 'appstore', label: 'App Store', icon: 'fas fa-store', color: '#f59e0b' },
    { id: 'settings', label: 'Settings', icon: 'fas fa-gear', color: '#8e8e93', dock: true },
];

window.addEventListener('message', (event) => {
    const data = event.data;
    if (data.action === 'openPhone') {
        if (data.installedApps) installedApps = data.installedApps;
        document.getElementById('phone-wrapper').classList.add('active');
        isPhoneOpen = true;
        updateTime();
        renderApps();
    } else if (data.action === 'closePhone') {
        closePhone();
    }
});

function renderApps() {
    const grid = document.getElementById('main-app-grid');
    const dock = document.getElementById('dock-app-grid');
    grid.innerHTML = '';
    dock.innerHTML = '';

    const allDisplayApps = [...coreApps, ...availableApps.filter(a => installedApps.includes(a.id))];

    allDisplayApps.forEach((app, index) => {
        const appHtml = `
            <div class="app-icon ${isEditMode ? 'wobble' : ''}" 
                 onclick="${isEditMode ? `moveAppPrompt(${index})` : `openApp('${app.id}', '${app.label}')`}">
                <div class="icon-inner" style="background: ${app.color}">
                    <i class="${app.icon}"></i>
                </div>
                ${app.dock ? '' : `<div class="app-label">${app.label}</div>`}
            </div>
        `;

        if (app.dock) {
            dock.innerHTML += appHtml;
        } else {
            grid.innerHTML += appHtml;
        }
    });

    if (isEditMode) {
        grid.innerHTML += `
            <div class="app-icon" onclick="toggleEditMode()" style="grid-column: span 4; margin-top: 20px;">
                <div class="phone-btn accent" style="width: 100%; border-radius: 10px;">FINISH EDITING</div>
            </div>
        `;
    }
}

function openApp(id, label) {
    currentApp = id;
    document.getElementById('current-app-name').innerText = label.toUpperCase();
    document.getElementById('app-container').classList.add('active');
    const content = document.getElementById('app-content-area');
    
    if (id === 'banking') {
        content.innerHTML = `
            <div class="banking-app">
                <div class="bank-card">
                    <span class="label">SECURE_CREDITS (RC)</span>
                    <span class="value" id="bank-balance">LOADING...</span>
                </div>
                <div class="bank-actions">
                    <button class="phone-btn accent" onclick="depositBitcoin()">DEPOSIT_BITCOIN (ITEM)</button>
                </div>
                <div class="transaction-list" id="trans-list">
                    <div class="transaction"><span>SYSTEM_SYNC</span><span class="pos">ONLINE</span></div>
                </div>
            </div>
        `;
        refreshBanking();
    } else if (id === 'appstore') {
        content.innerHTML = `
            <div class="app-store">
                <div class="store-featured">
                    <span class="label">FEATURED_PROTOCOL</span>
                    <h2>Syndicate Tactical</h2>
                    <p>Advanced group management and heist tracking.</p>
                </div>
                <div class="store-section-label">AVAILABLE_UTILITIES</div>
                <div class="store-list">
                    ${availableApps.map(app => `
                        <div class="store-card">
                            <div class="card-icon" style="background: ${app.color}"><i class="${app.icon}"></i></div>
                            <div class="card-info">
                                <div class="card-title">${app.label}</div>
                                <div class="card-meta">Tactical Suite v1.4 • Secure</div>
                            </div>
                            <div class="card-action">
                                ${installedApps.includes(app.id) ? 
                                    '<button class="phone-btn" disabled><i class="fas fa-check"></i></button>' : 
                                    `<button class="phone-btn accent" onclick="installApp('${app.id}')">GET</button>`
                                }
                            </div>
                        </div>
                    `).join('')}
                </div>
            </div>
        `;
    }
 else if (id === 'darkweb') {
        content.innerHTML = `
            <div class="darkweb-app">
                <div class="dw-banner">ONYX_ANONYMOUS_MARKET</div>
                <div class="dw-item"><span>THERMITE_CHARGE</span><span>5.0 RC</span><button class="phone-btn" onclick="buyItem('thermite', 5)">BUY</button></div>
                <div class="dw-item"><span>HACKING_LAPTOP</span><span>25.0 RC</span><button class="phone-btn" onclick="buyItem('hacking_laptop', 25)">BUY</button></div>
                <div class="dw-item"><span>BLACK_SITE_KEY</span><span>50.0 RC</span><button class="phone-btn" onclick="buyItem('black_site_keycard', 50)">BUY</button></div>
            </div>
        `;
    } else if (id === 'messages') {
        content.innerHTML = `
            <div class="messages-app">
                <div class="message-thread" onclick="openChat('The Ghost')">
                    <div class="thread-info"><b>The Ghost</b><span>Intel on the jewelry store?</span></div>
                    <i class="fas fa-chevron-right"></i>
                </div>
                <div class="message-thread" onclick="openChat('System')">
                    <div class="thread-info"><b>System</b><span>New app available: Syndicate Tactical</span></div>
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        `;
    } else if (id === 'phone') {
        content.innerHTML = `
            <div class="phone-app">
                <div class="dialpad">
                    <input type="text" id="dial-number" placeholder="ENTER_CODE" readonly>
                    <div class="dial-grid">
                        ${[1,2,3,4,5,6,7,8,9,'*',0,'#'].map(n => `<div class="dial-btn" onclick="dial('${n}')">${n}</div>`).join('')}
                    </div>
                    <button class="call-btn" onclick="initiateCall()"><i class="fas fa-phone"></i></button>
                </div>
            </div>
        `;
    } else if (id === 'business') {
        content.innerHTML = `
            <div class="business-app">
                <div class="store-section-label">COMMERCIAL_ASSETS</div>
                <div class="store-list" id="business-list"></div>
            </div>
        `;
        fetchBusiness();
    } else if (id === 'birdy') {
        content.innerHTML = `
            <div class="birdy-app">
                <div class="birdy-post-box">
                    <textarea id="birdy-tweet-input" placeholder="What's happening in the grid?"></textarea>
                    <button class="phone-btn accent" onclick="postTweet()">BROADCAST</button>
                </div>
                <div class="birdy-feed" id="birdy-feed">
                    <div class="msg received">Syncing global feed...</div>
                </div>
            </div>
        `;
        fetchTweets();
    } else if (id === 'housing') {
        content.innerHTML = `
            <div class="housing-app">
                <div class="store-section-label">OASIS_REAL_ESTATE</div>
                <div class="store-list" id="housing-list">
                    <div class="msg received">Locating available sectors...</div>
                </div>
            </div>
        `;
        fetchHousing();
    } else if (id === 'contracts') {
        content.innerHTML = `
            <div class="contracts-app">
                <div class="app-banner">ACTIVE_CONTRACTS: <span id="contract-count">0</span></div>
                <div id="contract-list" class="contract-container">
                    <div class="msg received">Awaiting transmission from The Architect...</div>
                </div>
            </div>
        `;
        fetchContracts();
    } else if (id === 'syndicate') {
        content.innerHTML = `
            <div class="syndicate-app">
                <div class="faction-info-topleft" id="faction-intel">
                    <span class="label">FACTION_INTEL</span>
                    <h2 id="faction-name">SYNCING...</h2>
                    <div class="faction-meta-row">
                        <span id="faction-xp">0 XP</span> • <span id="faction-members">0 OPS</span>
                    </div>
                </div>
                <div id="group-list" class="group-container"></div>
                <button class="phone-btn accent" onclick="createGroup()">FORM_SYNDICATE</button>
            </div>
        `;
        fetchGroups();
    } else {
        content.innerHTML = `<div style="text-align: center; padding-top: 100px; opacity: 0.5;"><h2>${label}</h2><p>Establishing Secure Link...</p></div>`;
    }
}

function installApp(id) {
    if (installedApps.includes(id)) return;
    installedApps.push(id);
    fetch(`https://${GetParentResourceName()}/installApp`, {
        method: 'POST',
        body: JSON.stringify({ id: id })
    });
    openApp('appstore', 'App Store');
    renderApps();
}

function depositBitcoin() {
    fetch(`https://${GetParentResourceName()}/depositBitcoin`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => {
            if (data.success) {
                refreshBanking();
                const list = document.getElementById('trans-list');
                list.innerHTML += `<div class="transaction"><span>BTC_DEPOSIT</span><span class="pos">+${data.amount} RC</span></div>`;
            }
        });
}

function buyItem(item, price) {
    fetch(`https://${GetParentResourceName()}/darkwebBuy`, { 
        method: 'POST', 
        body: JSON.stringify({ item: item, price: price }) 
    }).then(resp => resp.json()).then(data => {
        if (data.success) refreshBanking();
    });
}

function refreshBanking() {
    fetch(`https://${GetParentResourceName()}/getBankData`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => { 
            if (data.balance) document.getElementById('bank-balance').innerText = `${data.balance.toFixed(2)} RC`; 
        });
}

function fetchBusiness() {
    fetch(`https://${GetParentResourceName()}/getBusinessData`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => {
            const list = document.getElementById('business-list');
            if (!list) return;
            list.innerHTML = data.map(biz => `
                <div class="store-card">
                    <div class="card-icon" style="background: #4cd964"><i class="fas fa-building"></i></div>
                    <div class="card-info">
                        <div class="card-title">${biz.name}</div>
                        <div class="card-meta">Type: ${biz.type} • Income: $${biz.income}/hr</div>
                    </div>
                    <div class="card-action">
                        <button class="phone-btn accent" onclick="buyBusiness(${biz.id})">$${biz.price.toLocaleString()}</button>
                    </div>
                </div>
            `).join('');
        });
}

function buyBusiness(id) {
    fetch(`https://${GetParentResourceName()}/buyBusiness`, {
        method: 'POST',
        body: JSON.stringify({ id: id })
    }).then(() => fetchBusiness());
}

function fetchHousing() {
    fetch(`https://${GetParentResourceName()}/getHousingData`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => {
            const list = document.getElementById('housing-list');
            if (!list) return;
            list.innerHTML = data.map(house => `
                <div class="store-card">
                    <div class="card-icon" style="background: #2979ff"><i class="fas fa-home"></i></div>
                    <div class="card-info">
                        <div class="card-title">${house.label}</div>
                        <div class="card-meta">Interior: ${house.type}</div>
                    </div>
                    <div class="card-action">
                        <button class="phone-btn accent" onclick="buyHousing(${house.id})">$${house.price.toLocaleString()}</button>
                    </div>
                </div>
            `).join('');
        });
}

function buyHousing(id) {
    fetch(`https://${GetParentResourceName()}/buyHousing`, {
        method: 'POST',
        body: JSON.stringify({ id: id })
    }).then(() => fetchHousing());
}

function fetchGroups() {
    fetch(`https://${GetParentResourceName()}/getMyGroupData`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => {
            const list = document.getElementById('group-list');
            if (!list) return;

            if (data.group) {
                document.getElementById('faction-name').innerText = data.group.name.toUpperCase();
                document.getElementById('faction-xp').innerText = data.group.xp + " XP";
                document.getElementById('faction-members').innerText = data.group.members + " OPS";
                
                list.innerHTML = `
                    <div class="my-group-card">
                        <div class="group-header">
                            <div class="group-icon-large" style="color: var(--accent)"><i class="${data.group.icon || 'fas fa-users-viewfinder'}"></i></div>
                            <div class="group-meta">
                                <h3>OPERATIVE_RECORDS</h3>
                                <span>RANK: ${data.group.rank == 2 ? 'COMMANDER' : 'OPERATIVE'}</span>
                            </div>
                        </div>
                        <div class="group-stats">
                            <div class="stat"><span>FACTION_STANDING</span><b>LEVEL ${Math.floor(data.group.xp / 1000)}</b></div>
                            <div class="stat"><span>CELL_STRENGTH</span><b>${data.group.members}</b></div>
                        </div>
                        <div class="group-actions">
                            <button class="phone-btn accent" onclick="openApp('appstore', 'Manage Group')">RECORDS</button>
                            <button class="phone-btn" onclick="showLeaderboard()">RANKINGS</button>
                            <button class="phone-btn" style="border-color: #ff3b30; color: #ff3b30;">DISCONNECT</button>
                        </div>
                    </div>
                `;
            } else {
                document.getElementById('faction-name').innerText = "NO_CELL_FOUND";
                list.innerHTML = `
                    <div style="text-align: center; padding: 40px 0;">
                        <i class="fas fa-satellite-dish" style="font-size: 40px; opacity: 0.2; margin-bottom: 20px;"></i>
                        <p style="opacity: 0.5; font-size: 12px;">NO_ACTIVE_SYNDICATE_FOUND</p>
                        <button class="phone-btn accent" onclick="createGroup()" style="margin-top: 20px;">REGISTER_NEW_CELL</button>
                    </div>
                `;
            }
        });
}

function showLeaderboard() {
    const content = document.getElementById('app-content-area');
    content.innerHTML = `
        <div class="leaderboard-app">
            <div class="lb-header">TOP_DOMINANCE_UNITS</div>
            <div class="lb-list" id="lb-list">
                <div class="msg received">Fetching global records...</div>
            </div>
        </div>
    `;
    
    fetch(`https://${GetParentResourceName()}/getLeaderboard`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => {
            const list = document.getElementById('lb-list');
            list.innerHTML = data.map((g, i) => `
                <div class="lb-item ${i < 3 ? 'top-rank' : ''}">
                    <div class="rank">#${i+1}</div>
                    <div class="lb-icon"><i class="${g.icon || 'fas fa-users'}"></i></div>
                    <div class="lb-info">
                        <b>${g.name}</b>
                        <span>XP: ${g.xp}</span>
                    </div>
                    ${i == 0 ? '<i class="fas fa-crown" style="color: #ffd700;"></i>' : ''}
                </div>
            `).join('');
        });
}

function createGroup() {
    const name = prompt("Enter Syndicate Name:");
    if (name) {
        fetch(`https://${GetParentResourceName()}/createGroup`, {
            method: 'POST',
            body: JSON.stringify({ name: name })
        }).then(() => fetchGroups());
    }
}

function openChat(name) {
    const content = document.getElementById('app-content-area');
    content.innerHTML = `
        <div class="chat-container">
            <div class="chat-history" id="chat-hist">
                <div class="msg received">Establishing secure line with ${name}...</div>
                <div class="msg received">Operative status: ACTIVE</div>
            </div>
            <div class="chat-input-area">
                <input type="text" id="chat-input" placeholder="ENCRYPT_MESSAGE">
                <button class="phone-btn accent" onclick="sendMessage()"><i class="fas fa-paper-plane"></i></button>
            </div>
        </div>
    `;
    document.getElementById('current-app-name').innerText = name.toUpperCase();
}

function sendMessage() {
    const input = document.getElementById('chat-input');
    if (!input.value) return;
    const hist = document.getElementById('chat-hist');
    hist.innerHTML += `<div class="msg sent">${input.value}</div>`;
    
    fetch(`https://${GetParentResourceName()}/sendMessage`, {
        method: 'POST',
        body: JSON.stringify({ message: input.value })
    });
    
    input.value = '';
    hist.scrollTop = hist.scrollHeight;
}

function dial(n) {
    const el = document.getElementById('dial-number');
    if (el.value.length < 10) el.value += n;
}

function initiateCall() {
    const num = document.getElementById('dial-number').value;
    if (!num) return;
    const content = document.getElementById('app-content-area');
    content.innerHTML = `
        <div class="active-call">
            <div class="call-avatar"><i class="fas fa-user-ninja"></i></div>
            <div class="call-info">
                <h2>${num}</h2>
                <span>ENCRYPTED_LINK_ESTABLISHED</span>
            </div>
            <div class="call-actions">
                <button class="phone-btn danger" onclick="openApp('phone', 'Calls')" style="background: #ff3b30;"><i class="fas fa-phone-slash"></i></button>
            </div>
        </div>
    `;
}

function closePhone() {
    document.getElementById('phone-wrapper').classList.remove('active');
    isPhoneOpen = false;
    isLocked = true;
    document.getElementById('lock-screen').classList.remove('unlocked');
    fetch(`https://${GetParentResourceName()}/closePhone`, { method: 'POST' });
}

function closeApp() { currentApp = null; document.getElementById('app-container').classList.remove('active'); }
function handleHomePress() { if (currentApp) closeApp(); else closePhone(); }
function unlockPhone() {
    isLocked = false;
    document.getElementById('lock-screen').classList.add('unlocked');
    // Visual feedback for biometric
    const hint = document.querySelector('.lock-hint i');
    hint.style.color = '#4cd964';
    hint.style.transform = 'scale(1.5)';
    setTimeout(() => {
        hint.style.color = 'white';
        hint.style.transform = 'scale(1)';
    }, 500);
}

function updateTime() {
    const now = new Date();
    const hours = now.getHours().toString().padStart(2, '0');
    const minutes = now.getMinutes().toString().padStart(2, '0');
    const timeStr = `${hours}:${minutes}`;
    
    const smallTime = document.getElementById('phone-time-small');
    const bgClock = document.getElementById('bg-clock');
    const lockTime = document.getElementById('lock-time');
    
    if (smallTime) smallTime.innerText = timeStr;
    if (bgClock) bgClock.innerText = timeStr;
    if (lockTime) lockTime.innerText = timeStr;

    // Date Update
    const options = { weekday: 'long', month: 'long', day: 'numeric' };
    const dateStr = now.toLocaleDateString('en-US', options);
    const dateEl = document.getElementById('lock-date');
    if (dateEl) dateEl.innerText = dateStr;
}
function fetchTweets() {
    fetch(`https://${GetParentResourceName()}/getBirdyTweets`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => {
            const feed = document.getElementById('birdy-feed');
            if (!feed) return;
            feed.innerHTML = data.map(tweet => `
                <div class="birdy-tweet">
                    <div class="tweet-header">
                        <span class="author">${tweet.author}</span>
                        <span class="time">${new Date(tweet.time * 1000).toLocaleTimeString()}</span>
                    </div>
                    <div class="tweet-content">${tweet.message}</div>
                </div>
            `).join('');
        });
}

function postTweet() {
    const input = document.getElementById('birdy-tweet-input');
    if (!input.value) return;
    fetch(`https://${GetParentResourceName()}/postBirdy`, {
        method: 'POST', 
        body: JSON.stringify({ message: input.value }) 
    }).then(() => {
        input.value = '';
        fetchTweets();
    });
}

function showNotification(title, msg) {
    const island = document.querySelector('.dynamic-island');
    island.innerHTML = `<div style="font-size: 8px; font-weight: 900; color: var(--accent); padding: 0 10px; width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">${title.toUpperCase()}: ${msg}</div>`;
    island.style.width = '260px';
    island.style.height = '40px';
    island.style.background = 'rgba(0,0,0,0.9)';
    
    setTimeout(() => {
        island.style.width = '80px';
        island.style.height = '22px';
        island.style.background = '#000';
        island.innerHTML = '';
    }, 5000);
}

setInterval(updateTime, 1000);
updateTime();

document.onkeydown = function(data) {
    if (data.which == 27) { if (currentApp) closeApp(); else closePhone(); }
};

function fetchContracts() {
    fetch(`https://${GetParentResourceName()}/getContracts`, { method: 'POST' })
        .then(resp => resp.json())
        .then(data => {
            const list = document.getElementById('contract-list');
            if (!list) return;
            if (data.length === 0) {
                list.innerHTML = '<div style="text-align:center; padding-top:40px; opacity:0.5;">NO_ACTIVE_CONTRACTS</div>';
                return;
            }
            list.innerHTML = data.map(contract => `
                <div class="contract-card ${contract.status}">
                    <div class="contract-header">
                        <b>${contract.title}</b>
                        <span class="status-tag">${contract.status.toUpperCase()}</span>
                    </div>
                    <p>${contract.description}</p>
                    <div class="contract-reward">REWARD: ${contract.reward} RC</div>
                    ${contract.status === 'pending' ? `<button class="phone-btn accent" onclick="acceptContract('${contract.id}')">ACCEPT</button>` : ''}
                </div>
            `).join('');
        });
}

function acceptContract(id) {
    fetch(`https://${GetParentResourceName()}/acceptContract`, {
        method: 'POST',
        body: JSON.stringify({ id: id })
    }).then(() => fetchContracts());
}
