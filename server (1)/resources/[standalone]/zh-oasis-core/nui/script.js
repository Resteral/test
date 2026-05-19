const PHONE_APPS = [
    { id: 'banking', name: 'BANKING', icon: 'fas fa-university', color: '#ffcc00' },
    { id: 'messages', name: 'MESSAGES', icon: 'fas fa-comments', color: '#4cd964' },
    { id: 'nexus', name: 'SYNDICATE', icon: 'fas fa-network-wired', color: '#ff9500' },
    { id: 'heists', name: 'PLANBOARD', icon: 'fas fa-clipboard-list', color: '#f39c12' },
    { id: 'logistics', name: 'BLACK MARKET', icon: 'fas fa-parachute-box', color: '#ff3b30' },
    { id: 'contracts', name: 'CONTRACTS', icon: 'fas fa-file-contract', color: '#00f5c4' },
    { id: 'hacker', name: 'EXPLOITS', icon: 'fas fa-skull', color: '#ff003c' },
    { id: 'emotes', name: 'DANCES', icon: 'fas fa-walking', color: '#5856d6' },
    { id: 'admin_core', name: 'ADMIN', icon: 'fas fa-microchip', color: '#ffffff' }
];

let isInventoryOpen = false;
let isPhoneOpen = false;

function toggleInventory(state, payload) {
    const el = document.getElementById('ransom-inventory');
    if (!el) return;
    isInventoryOpen = state;
    if (state && payload) {
        el.style.display = 'flex';
        renderInventoryGrid(payload.items || []);
        if (payload.weight !== undefined) document.getElementById('weight-current').innerText = payload.weight.toFixed(1);
        if (payload.maxWeight !== undefined) document.getElementById('weight-max').innerText = payload.maxWeight.toFixed(1);
        if (payload.weight !== undefined && payload.maxWeight) {
            document.getElementById('weight-fill').style.width = (payload.weight / payload.maxWeight * 100) + "%";
        }
        document.getElementById('rc-balance').innerText = (payload.rc || 0) + " RC";
        document.getElementById('inv-player-name').innerText = payload.name || "OPERATIVE_UNKNOWN";
        document.getElementById('inv-group-name').innerText = payload.group || "UNALIGNED_CELL";
        
        // Render Job and Gang
        const jobEl = document.getElementById('inv-player-job');
        const gangEl = document.getElementById('inv-player-gang');
        if (jobEl) {
            const jobStr = payload.job ? (payload.job + (payload.jobGrade ? ` (${payload.jobGrade})` : '')) : 'UNEMPLOYED';
            jobEl.innerText = jobStr.toUpperCase();
        }
        if (gangEl) {
            const gangStr = payload.gang ? (payload.gang + (payload.gangGrade ? ` (${payload.gangGrade})` : '')) : 'NO_GANG';
            gangEl.innerText = gangStr.toUpperCase();
        }

        // Update health/armor bars in inventory sidebar
        if (payload.health !== undefined) {
            const h = Math.max(0, Math.min(100, payload.health));
            const hBar = document.getElementById('inv-health-bar');
            const hVal = document.getElementById('inv-health');
            if (hBar) hBar.style.width = h + '%';
            if (hVal) hVal.innerText = h;
        }
        if (payload.armor !== undefined) {
            const a = Math.max(0, Math.min(100, payload.armor));
            const aBar = document.getElementById('inv-armor-bar');
            const aVal = document.getElementById('inv-armor');
            if (aBar) aBar.style.width = a + '%';
            if (aVal) aVal.innerText = a;
        }

        // Load group info
        fetch(`https://${GetParentResourceName()}/getGroupInfo`, { method: 'POST', body: JSON.stringify({}) })
            .then(r => r.json()).then(data => {
                const cellEl   = document.getElementById('group-cell-name');
                const rankEl   = document.getElementById('group-my-rank');
                const listEl   = document.getElementById('group-members-list');
                if (cellEl) cellEl.innerText = data.name || 'UNALIGNED';
                if (rankEl) rankEl.innerText = data.rank || 'OPERATIVE';
                if (listEl) {
                    listEl.innerHTML = '';
                    const members = data.members || [];
                    if (members.length === 0) {
                        listEl.innerHTML = '<div style="opacity:0.3;text-align:center;padding:8px;">SOLO_OPERATIVE</div>';
                    } else {
                        members.forEach(m => {
                            const div = document.createElement('div');
                            div.style.cssText = 'display:flex;justify-content:space-between;align-items:center;padding:4px 0;border-bottom:1px solid rgba(255,255,255,0.05);';
                            div.innerHTML = `<span style="color:white;">${m.name}</span><span style="color:var(--ransom-amber);font-size:8px;">${m.rank}</span>`;
                            // Kick button (only show if not self)
                            const kick = document.createElement('span');
                            kick.innerHTML = ' <i class="fas fa-xmark" style="color:#ff3b30;cursor:pointer;font-size:8px;" onclick="groupAction(\'kick\',\'' + m.id + '\')"></i>';
                            div.appendChild(kick);
                            listEl.appendChild(div);
                        });
                    }
                }
            }).catch(() => {});
    } else {
        el.style.display = 'none';
    }
}

function groupAction(action, targetId) {
    const body = { action };
    if (action === 'invite') {
        const inp = document.getElementById('group-invite-id');
        body.target = inp ? inp.value : targetId;
        if (!body.target) return;
    } else if (action === 'kick') {
        body.target = targetId;
    } else if (action === 'create') {
        const inp = document.getElementById('group-create-name');
        body.name = inp ? inp.value.trim() : '';
        if (!body.name) return;
    }
    fetch(`https://${GetParentResourceName()}/groupAction`, { method: 'POST', body: JSON.stringify(body) });
}


function togglePhone(state, payload) {
    const el = document.getElementById('ransom-phone');
    if (!el) return;
    isPhoneOpen = state;
    if (state) {
        el.style.display = 'flex';
        renderAppGrid(payload ? payload.isAdmin : false);
        if (payload && payload.time) document.getElementById('phone-time').innerText = payload.time;
    } else {
        el.style.display = 'none';
        closePhoneApp();
    }
}

function toggleNexus(state, payload) {
    const el = document.getElementById('ransom-planboard');
    if (!el) return;
    if (state && payload) {
        el.style.display = 'flex';
        renderPlanboard(payload.data);
    } else {
        el.style.display = 'none';
    }
}

// â”€â”€â”€ Drug Sale UI â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
function toggleDrugSale(state, payload) {
    const el = document.getElementById('ransom-drug-sale');
    if (!el) return;
    if (state && payload) {
        el.style.display = 'flex';
        document.getElementById('customer-name').innerText = payload.customerName || 'LOCAL_CITIZEN';
        document.getElementById('sale-rep-value').innerText = (payload.rep || 0) + ' / 1000';
        
        // Display notoriety bonus in drug sale negotiation UI
        const multEl = document.getElementById('drug-threat-multiplier');
        if (multEl) {
            const mult = payload.multiplier || 1.0;
            if (mult > 1.0) {
                multEl.style.display = 'block';
                multEl.innerText = `NOTORIETY_BONUS: +${Math.floor((mult - 1.0) * 100)}%`;
            } else {
                multEl.style.display = 'none';
            }
        }

        // Display favorite drug
        const favEl = document.getElementById('customer-fav-drug');
        if (favEl && payload.favDrugLabel) {
            favEl.innerText = payload.favDrugLabel.toUpperCase();
        }

        // Populate drug inventory list (defensively handles both .drugs and .inventory)
        const list = document.getElementById('drug-inventory-list');
        const drugs = payload.drugs || payload.inventory;
        if (list && drugs) {
            list.innerHTML = '';
            drugs.forEach(drug => {
                const div = document.createElement('div');
                div.className = 'drug-inv-item';
                div.onclick = () => selectDrug(drug, div);
                div.innerHTML = `
                    <span class="drug-name" style="font-weight:900; font-size:11px;">${drug.label}</span>
                    <span class="drug-count" style="color:var(--ransom-amber); font-size:10px;">x${drug.count}</span>
                `;
                list.appendChild(div);
            });
        }
        // Reset confirm button
        const btn = document.getElementById('confirm-sale-btn');
        if (btn) btn.disabled = true;
        window._selectedDrug = null;
    } else {
        el.style.display = 'none';
    }
}

let _selectedDrug = null;
function selectDrug(drug, el) {
    document.querySelectorAll('.drug-inv-item').forEach(d => d.classList.remove('selected'));
    el.classList.add('selected');
    _selectedDrug = drug;
    const btn = document.getElementById('confirm-sale-btn');
    if (btn) btn.disabled = false;
}

function confirmDrugSale() {
    if (!_selectedDrug) return;
    fetch(`https://${GetParentResourceName()}/confirmDrugSale`, {
        method: 'POST',
        body: JSON.stringify({ drug: _selectedDrug })
    });
    toggleDrugSale(false);
}

function closeDrugUI() {
    fetch(`https://${GetParentResourceName()}/closeDrugUI`, { method: 'POST' });
    toggleDrugSale(false);
}

// â”€â”€â”€ Phone App Navigation â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
function closePhoneApp() {
    const grid    = document.getElementById('phone-app-grid');
    const content = document.getElementById('phone-content');
    const appBody = document.getElementById('app-body');
    if (grid)    grid.style.display = 'grid';
    if (content) content.style.display = 'none';
    if (appBody) appBody.style.display = 'none';
}

function closeApp() {
    closePhoneApp();
}

// â”€â”€â”€ Hospital Screen â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
let _ecgInterval   = null;
let _recoveryTimer = null;
let _recoveryPct   = 0;

function openHospitalScreen(data) {
    const el = document.getElementById('hospital-screen');
    if (!el) return;
    el.classList.add('active');

    // Populate patient manifest
    if (data) {
        const name  = (data.firstname || '') + ' ' + (data.lastname || '');
        document.getElementById('hosp-op-name').innerText  = name.trim().toUpperCase() || 'OPERATIVE_UNKNOWN';
        document.getElementById('hosp-op-cid').innerText   = 'CID: ' + (data.citizenid || '-------');
        document.getElementById('hosp-op-group').innerText = 'CELL: ' + (data.group || 'UNALIGNED').toUpperCase();

        // Injury state
        const limbs = data.limbs || {};
        setBodyPartState('bp-head',  'tag-head-status',  limbs.head);
        setBodyPartState('bp-torso', 'tag-torso-status', limbs.torso);
        setBodyPartState('bp-arms',  'tag-arms-status',  limbs.arms);
        setBodyPartState('bp-legs',  'tag-legs-status',  limbs.legs);

        // Build injury log
        const log = document.getElementById('injury-log-list');
        if (log) {
            log.innerHTML = '';
            let hasInjuries = false;
            Object.entries(limbs).forEach(([part, val]) => {
                if (val < 100) {
                    hasInjuries = true;
                    const color = val < 50 ? '#ff3b30' : '#ff9500';
                    log.innerHTML += `<div class="injury-entry"><i class="fas fa-circle" style="color:${color};"></i><span>${part.toUpperCase()}: ${val}% integrity</span></div>`;
                }
            });
            if (!hasInjuries) log.innerHTML = '<div class="injury-entry"><i class="fas fa-circle" style="color:#2ecc71;"></i><span>No critical injuries detected</span></div>';
        }
    }

    // Clock
    updateHospClock();
    setInterval(updateHospClock, 1000);

    // ECG
    startECG();

    // Recovery animation (8 seconds to full)
    _recoveryPct = 0;
    startRecovery();
}

function updateHospClock() {
    const now = new Date();
    const h   = String(now.getHours()).padStart(2, '0');
    const m   = String(now.getMinutes()).padStart(2, '0');
    const el  = document.getElementById('hosp-clock');
    if (el) el.innerText = h + ':' + m;
}

function setBodyPartState(partId, tagId, val) {
    const part = document.getElementById(partId);
    const tag  = document.getElementById(tagId);
    if (!part || !tag) return;
    part.classList.remove('injured', 'healing');
    if (val === undefined || val === null || val >= 90) {
        tag.querySelector('span').innerText = 'OK';
    } else if (val < 50) {
        part.classList.add('injured');
        tag.querySelector('span').innerText = val + '%';
    } else {
        part.classList.add('healing');
        tag.querySelector('span').innerText = val + '%';
    }
}

function startECG() {
    const line = document.getElementById('ecg-line');
    const bpmEl = document.getElementById('ecg-bpm-val');
    if (!line) return;

    // ECG waveform template (one beat cycle)
    const beatTemplate = [0,0,2,0,0,0,0,80,-50,0,30,0,0,0,0,0,2,0,0,0];
    let points = [];
    let x = 0;
    let beatIdx = 0;

    _ecgInterval = setInterval(() => {
        const bpm = 68 + Math.floor(Math.random() * 10);
        if (bpmEl) bpmEl.innerText = bpm;

        const y = 40 + beatTemplate[beatIdx % beatTemplate.length];
        points.push(`${x},${y}`);
        beatIdx++;
        x += 8;

        if (points.length > 50) points.shift();
        // Re-offset X so points stay in view
        const offset = x > 400 ? x - 400 : 0;
        line.setAttribute('points', points.map((p, i) => {
            const [px, py] = p.split(',');
            return `${parseInt(px) - offset},${py}`;
        }).join(' '));
    }, 80);
}

function startRecovery() {
    const steps = ['tstep-2', 'tstep-3', 'tstep-4'];
    let stepIdx = 0;

    _recoveryTimer = setInterval(() => {
        _recoveryPct = Math.min(100, _recoveryPct + 1);
        const fill = document.getElementById('recovery-fill');
        const pct  = document.getElementById('recovery-pct');
        if (fill) fill.style.width = _recoveryPct + '%';
        if (pct)  pct.innerText   = _recoveryPct + '%';

        // Advance treatment steps at 25%, 55%, 85%
        const thresholds = [25, 55, 85];
        if (stepIdx < thresholds.length && _recoveryPct >= thresholds[stepIdx]) {
            const step = document.getElementById(steps[stepIdx]);
            if (step) {
                // Mark previous active as done
                document.querySelectorAll('.treatment-step.active').forEach(s => {
                    s.classList.remove('active');
                    s.classList.add('done');
                });
                step.classList.add('active');
            }
            stepIdx++;
        }

        if (_recoveryPct >= 100) {
            clearInterval(_recoveryTimer);
            // Enable wake up button
            const btn = document.getElementById('wakeup-btn');
            if (btn) {
                btn.disabled = false;
                btn.classList.add('ready');
            }
            // Mark all steps done
            document.querySelectorAll('.treatment-step').forEach(s => {
                s.classList.remove('active');
                s.classList.add('done');
            });
        }
    }, 80); // ~8 seconds to 100%
}

function wakeUp() {
    clearInterval(_ecgInterval);
    clearInterval(_recoveryTimer);
    const el = document.getElementById('hospital-screen');
    if (el) {
        el.style.opacity = '0';
        el.style.transition = 'opacity 1s ease';
        setTimeout(() => {
            el.classList.remove('active');
            el.style.opacity = '';
        }, 1000);
    }
    fetch(`https://${GetParentResourceName()}/wakeUp`, { method: 'POST' });
}


function renderPlanboard(data) {
    if (data.groupName) document.getElementById('inv-group-name').innerText = data.groupName;
    
    document.getElementById('projected-pay').innerText = "$" + (data.group.revenue || 0).toLocaleString();
    
    const step = data.group.currentStep || 1;
    for (let i = 1; i <= 3; i++) {
        const el = document.getElementById(`step-${i}`);
        if (el) {
            el.className = i === step ? 'step-card active' : (i < step ? 'step-card complete' : 'step-card');
        }
    }
    
    const copyBtn = document.getElementById('planboard-copy-btn');
    if (copyBtn) copyBtn.style.display = data.isAdmin ? 'block' : 'none';
}

function renderAppGrid(isAdmin) {
    const grid = document.getElementById('phone-app-grid');
    grid.style.display = 'grid';
    grid.innerHTML = '';
    
    PHONE_APPS.forEach(app => {
        if (app.id === 'admin_core' && !isAdmin) return;
        const div = document.createElement('div');
        div.className = 'app-icon';
        div.onclick = () => openApp(app.id);
        div.innerHTML = `
            <div class="icon-bg" style="border: 1px solid ${app.color}50;">
                <i class="${app.icon}" style="color:${app.color}"></i>
            </div>
            <div class="app-label">${app.name}</div>
        `;
        grid.appendChild(div);
    });
}

function openApp(id) {
    const grid = document.getElementById('phone-app-grid');
    const appContainer = document.getElementById('app-body');
    const title = document.getElementById('app-title');
    const appBody = document.getElementById('app-content');
    
    if (!grid || !appContainer || !appBody) return;

    if (id === 'nexus' || id === 'heists' || id === 'hacker' || id === 'contracts') {
        fetch(`https://${GetParentResourceName()}/triggerApp`, { method: 'POST', body: JSON.stringify({ app: id }) });
        closePhoneApp();
        fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'phone' }) });
        return;
    }

    grid.style.display = 'none';
    appContainer.style.display = 'block';
    if (title) title.innerText = id.toUpperCase();
    
    if (id === 'messages') {
        appBody.innerHTML = `
            <div class="messages-screen" style="display:flex; flex-direction:column; gap:16px; height:100%; overflow-y:auto; padding-bottom:20px;">
                <div>
                    <label style="font-size:9px; color:var(--ransom-amber); margin-bottom:8px; display:block; letter-spacing:2px;">PEOPLE_ONLINE</label>
                    <div id="online-contacts-list" class="contact-list" style="display:flex; flex-direction:column; gap:6px;">
                        <div style="text-align:center; padding:10px; opacity:0.3; font-size:10px;">LOADING...</div>
                    </div>
                </div>
                <div style="margin-top:4px; padding-top:12px; border-top:1px solid rgba(255,255,255,0.06);">
                    <label style="font-size:9px; color:var(--ransom-amber); margin-bottom:10px; display:block; letter-spacing:2px;">RECENT_CONTACTS</label>
                    <div class="recent-contacts-list" style="display:flex; flex-direction:column; gap:8px;">
                        <div class="glass-panel" style="padding:10px 14px; border-radius:10px; border-left:3px solid var(--ransom-amber); display:flex; align-items:center; gap:10px; cursor:pointer;">
                            <div style="width:28px; height:28px; border-radius:50%; background:rgba(255,149,0,0.1); border:1px solid var(--ransom-amber); display:flex; align-items:center; justify-content:center;"><i class="fas fa-user-secret" style="color:var(--ransom-amber); font-size:11px;"></i></div>
                            <div style="flex:1;">
                                <div style="display:flex; justify-content:space-between; align-items:center;">
                                    <span style="font-size:11px; font-weight:900; color:white;">THE FIXER</span>
                                    <span style="font-size:7px; color:rgba(255,255,255,0.3);">2m ago</span>
                                </div>
                                <div style="font-size:9px; color:rgba(255,255,255,0.5); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:180px;">"EMP package is active and ready."</div>
                            </div>
                        </div>
                        <div class="glass-panel" style="padding:10px 14px; border-radius:10px; border-left:3px solid #007aff; display:flex; align-items:center; gap:10px; cursor:pointer;">
                            <div style="width:28px; height:28px; border-radius:50%; background:rgba(0,122,255,0.1); border:1px solid #007aff; display:flex; align-items:center; justify-content:center;"><i class="fas fa-network-wired" style="color:#007aff; font-size:11px;"></i></div>
                            <div style="flex:1;">
                                <div style="display:flex; justify-content:space-between; align-items:center;">
                                    <span style="font-size:11px; font-weight:900; color:white;">THE BROKER</span>
                                    <span style="font-size:7px; color:rgba(255,255,255,0.3);">1h ago</span>
                                </div>
                                <div style="font-size:9px; color:rgba(255,255,255,0.5); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:180px;">"New blueprints successfully decrypted."</div>
                            </div>
                        </div>
                        <div class="glass-panel" style="padding:10px 14px; border-radius:10px; border-left:3px solid #ff3b30; display:flex; align-items:center; gap:10px; cursor:pointer;">
                            <div style="width:28px; height:28px; border-radius:50%; background:rgba(255,59,48,0.1); border:1px solid #ff3b30; display:flex; align-items:center; justify-content:center;"><i class="fas fa-skull" style="color:#ff3b30; font-size:11px;"></i></div>
                            <div style="flex:1;">
                                <div style="display:flex; justify-content:space-between; align-items:center;">
                                    <span style="font-size:11px; font-weight:900; color:white;">CELL INFORMANT</span>
                                    <span style="font-size:7px; color:rgba(255,255,255,0.3);">4h ago</span>
                                </div>
                                <div style="font-size:9px; color:rgba(255,255,255,0.5); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:180px;">"Cops are scanning sector 4. Off-grid now."</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        `;
        fetch(`https://${GetParentResourceName()}/getOnlineContacts`, { method: 'POST' })
            .then(res => res.json())
            .then(data => {
                const list = document.getElementById('online-contacts-list');
                if (!list) return;
                list.innerHTML = '';
                if (!data.contacts || data.contacts.length === 0) {
                    list.innerHTML = '<div style="text-align:center; padding:10px; opacity:0.3; font-size:10px;">NO_OTHER_OPERATIVES_DETECTED</div>';
                } else {
                    data.contacts.forEach(c => {
                        const div = document.createElement('div');
                        div.className = 'nav-item active';
                        div.style.margin = '0';
                        div.innerHTML = `<i class="fas fa-circle" style="color:#2ecc71; font-size:6px; margin-right:10px;"></i> ${c.name} [ID: ${c.id}]`;
                        list.appendChild(div);
                    });
                }
            });
    } else if (id === 'emotes') {
        appBody.innerHTML = `
            <div class="emotes-screen">
                <label style="font-size:9px; color:var(--ransom-amber); margin-bottom:15px; display:block;">CELEBRATION_MANIFESTS</label>
                <div class="nav-item active" onclick="playEmote('dance1')">ELITE_SHUFFLE</div>
                <div class="nav-item active" onclick="playEmote('dance2')">SYNDICATE_BOUNCE</div>
                <div class="nav-item active" onclick="playEmote('handshake')">OPERATIVE_HANDSHAKE</div>
                <div class="nav-item active" onclick="playEmote('stop')" style="margin-top:20px; color:#ff3b30;">CANCEL_SIGNALS</div>
            </div>
        `;
    } else if (id === 'banking') {
        appBody.innerHTML = `
            <div class="banking-screen">
                <div class="balance-card glass-panel" style="margin-bottom:20px; padding:15px; border-radius:12px; display:flex; justify-content:space-between; align-items:center;">
                    <div>
                        <label style="font-size:9px; color:var(--ransom-amber);">CRYPTO_WALLET</label>
                        <div class="big-amount" id="phone-rc-balance" style="font-size:24px; font-weight:900; margin-top:5px; color:var(--ransom-amber);">0 RC</div>
                    </div>
                    <div>
                        <label style="font-size:9px; color:#2ecc71;">CLEAN_CASH</label>
                        <div class="big-amount" id="phone-cash-balance" style="font-size:24px; font-weight:900; margin-top:5px; color:#2ecc71;">$0</div>
                    </div>
                </div>
                <div class="transfer-box glass-panel" style="padding:15px; border-radius:12px;">
                    <label style="font-size:9px; color:var(--ransom-amber);">RECIPIENT_ID</label>
                    <input type="number" id="bank-target" class="phone-input" placeholder="ID_000">
                    <label style="font-size:9px; color:var(--ransom-amber); margin-top:10px;">AMOUNT_TO_SEND</label>
                    <input type="number" id="bank-amount" class="phone-input" placeholder="0.00">
                    <button class="phone-btn" style="margin-top:15px; width:100%;" onclick="initiateTransfer()">SEND_MONEY</button>
                </div>
            </div>
        `;
        fetch(`https://${GetParentResourceName()}/getBalance`, { method: 'POST', body: '{}' })
            .then(res => res.json())
            .then(data => {
                const elRc = document.getElementById('phone-rc-balance');
                const elCash = document.getElementById('phone-cash-balance');
                if (elRc) elRc.innerText = (data.rc || 0) + " RC";
                if (elCash) elCash.innerText = "$" + (data.cash || 0).toLocaleString();
            });
    } else if (id === 'admin_core') {
        appBody.innerHTML = `
            <div class="admin-screen">
                <div class="mdt-card glass-panel" style="padding:15px; border-radius:12px; margin-bottom:15px;">
                    <label style="font-size:9px; color:var(--ransom-amber);">CURRENT_TELEMETRY</label>
                    <div id="admin-coords" style="font-family:monospace; font-size:10px; margin-top:5px; word-break:break-all;">FETCHING...</div>
                    <button class="phone-btn" style="margin-top:10px; width:100%;" onclick="copyAdminCoords()">COPY_V4</button>
                </div>
                <div class="nav-item active" onclick="teleportTo('fixer')">GOTO: THE_FIXER</div>
                <div class="nav-item active" onclick="teleportTo('broker')">GOTO: THE_BROKER</div>
            </div>
        `;
        fetch(`https://${GetParentResourceName()}/getAdminData`, { method: 'POST' })
            .then(res => res.json())
            .then(data => { 
                const el = document.getElementById('admin-coords');
                if (el) el.innerText = data.coords; 
            });
    } else if (id === 'logistics') {
        appBody.innerHTML = `
            <div class="logistics-screen" style="display:flex; flex-direction:column; gap:14px;">
                <div style="font-size:9px; color:var(--ransom-amber); letter-spacing:3px; margin-bottom:4px;">DRONE_LOGISTICS // AERIAL_DISPATCH</div>

                <div class="glass-panel" style="padding:14px; border-radius:12px; border:1px solid rgba(255,149,0,0.2);">
                    <div style="font-size:10px; color:rgba(255,255,255,0.5); margin-bottom:10px;">Each delivery costs <span style="color:var(--ransom-amber);">1,500 RC</span>. Drone arrives at your location within seconds.</div>
                </div>

                <div class="drone-order-card" onclick="requestDrone('supplies')" style="cursor:pointer; background:rgba(0,122,255,0.08); border:1px solid rgba(0,122,255,0.25); border-radius:12px; padding:16px; transition:all 0.2s;">
                    <div style="display:flex; align-items:center; gap:12px;">
                        <div style="width:40px; height:40px; border-radius:10px; background:rgba(0,122,255,0.15); display:flex; align-items:center; justify-content:center;"><i class="fas fa-box" style="color:#007aff;"></i></div>
                        <div>
                            <div style="font-size:12px; font-weight:900; color:white; letter-spacing:1px;">SUPPLY_CRATE</div>
                            <div style="font-size:9px; color:rgba(255,255,255,0.4);">Heist kit Â· Backpack Â· Sidearm</div>
                        </div>
                        <div style="margin-left:auto; font-size:11px; font-weight:900; color:var(--ransom-amber);">1,500 RC</div>
                    </div>
                </div>

                <div class="drone-order-card" onclick="requestDrone('medical')" style="cursor:pointer; background:rgba(46,204,113,0.08); border:1px solid rgba(46,204,113,0.25); border-radius:12px; padding:16px; transition:all 0.2s;">
                    <div style="display:flex; align-items:center; gap:12px;">
                        <div style="width:40px; height:40px; border-radius:10px; background:rgba(46,204,113,0.15); display:flex; align-items:center; justify-content:center;"><i class="fas fa-kit-medical" style="color:#2ecc71;"></i></div>
                        <div>
                            <div style="font-size:12px; font-weight:900; color:white; letter-spacing:1px;">MEDICAL_DROP</div>
                            <div style="font-size:9px; color:rgba(255,255,255,0.4);">Trauma kit Â· Armor repair Â· Adderall</div>
                        </div>
                        <div style="margin-left:auto; font-size:11px; font-weight:900; color:var(--ransom-amber);">1,500 RC</div>
                    </div>
                </div>

                <div class="drone-order-card" onclick="requestDrone('tactical')" style="cursor:pointer; background:rgba(255,59,48,0.08); border:1px solid rgba(255,59,48,0.25); border-radius:12px; padding:16px; transition:all 0.2s;">
                    <div style="display:flex; align-items:center; gap:12px;">
                        <div style="width:40px; height:40px; border-radius:10px; background:rgba(255,59,48,0.15); display:flex; align-items:center; justify-content:center;"><i class="fas fa-shield-halved" style="color:#ff3b30;"></i></div>
                        <div>
                            <div style="font-size:12px; font-weight:900; color:white; letter-spacing:1px;">TACTICAL_PACKAGE</div>
                            <div style="font-size:9px; color:rgba(255,255,255,0.4);">Ceramic plate Â· EMP Â· Suppressor</div>
                        </div>
                        <div style="margin-left:auto; font-size:11px; font-weight:900; color:var(--ransom-amber);">1,500 RC</div>
                    </div>
                </div>

                <div id="drone-status" style="text-align:center; font-size:9px; color:rgba(255,255,255,0.2); letter-spacing:2px; margin-top:4px;">AERIAL_FLEET_STANDBY</div>
            </div>
        `;
        // Hover effects
        document.querySelectorAll('.drone-order-card').forEach(card => {
            card.addEventListener('mouseenter', () => card.style.transform = 'translateY(-2px)');
            card.addEventListener('mouseleave', () => card.style.transform = '');
        });
    } else if (id === 'nexus') {
        appBody.innerHTML = `<div style="text-align:center; padding:40px;"><i class="fas fa-network-wired" style="font-size:32px; color:var(--ransom-amber); margin-bottom:15px; display:block;"></i><div style="font-size:11px; color:rgba(255,255,255,0.5);">Open the NEXUS panel via the<br>planboard button on the HUD.</div></div>`;
    } else {
        appBody.innerHTML = `<div style="text-align:center; padding:50px; opacity:0.3;">APP_UNDER_CONSTRUCTION<br>SIGNAL_LOST</div>`;
    }
}

function closeApp() {
    const grid = document.getElementById('phone-app-grid');
    const content = document.getElementById('phone-content');
    if (grid) grid.style.display = 'grid';
    if (content) content.style.display = 'none';
}

function renderInventoryGrid(items) {
    const grid = document.getElementById('inventory-grid');
    grid.innerHTML = '';
    
    // Clear the weapon slot initially
    const weaponSlot = document.getElementById('slot-weapon');
    if (weaponSlot) {
        weaponSlot.innerHTML = `<i class="fas fa-gun" style="color:rgba(255,255,255,0.3);"></i><div class="equip-label">WEAPON</div>`;
        weaponSlot.classList.remove('has-item');
    }

    let activeWeapon = null;
    let filteredItems = [];

    // Filter items
    for (let i = 0; i < items.length; i++) {
        const item = items[i];
        if (!item) continue;
        
        // Exclude clothing items from being treated as regular inventory items (assuming they start with 'clothing_' or similar, or specific names)
        if (item.name.includes('clothing') || item.name.includes('mask') || item.name.includes('hat') || item.name.includes('glasses')) {
            // Populate character slots instead
            const type = item.name.replace('clothing_', '');
            const slotEl = document.getElementById(`slot-${type}`);
            if (slotEl) {
                slotEl.innerHTML = `<img src="nui://ox_inventory/html/images/${item.name}.png" style="width:100%; height:100%; object-fit:contain; border-radius:8px;">`;
                slotEl.classList.add('has-item');
            }
            continue;
        }

        if (item.name.startsWith('WEAPON_') && !activeWeapon) {
            activeWeapon = item;
            continue; // Extract the first weapon to the character slot
        }

        filteredItems.push(item);
    }

    if (activeWeapon && weaponSlot) {
        weaponSlot.innerHTML = `
            <img src="nui://ox_inventory/html/images/${activeWeapon.name}.png" style="width:100%; height:100%; object-fit:contain; border-radius:8px;">
            <div class="equip-label" style="background:var(--ransom-amber); color:black;">${activeWeapon.label}</div>
        `;
        weaponSlot.classList.add('has-item');
    }

    // Render remaining items into the 15 slot grid (since we wanted 15 slots in previous prompts)
    for (let i = 0; i < 15; i++) {
        const item = filteredItems[i];
        const slot = document.createElement('div');
        slot.className = 'inventory-slot';
        slot.onclick = () => {
            fetch(`https://${GetParentResourceName()}/openOxInventory`, { method: 'POST', body: '{}' });
        };
        if (item) {
            slot.classList.add('filled');
            slot.innerHTML = `
                <img src="nui://ox_inventory/html/images/${item.name}.png" class="item-img">
                <div class="item-count">${item.count}</div>
                <div class="item-label">${item.label}</div>
            `;
        }
        grid.appendChild(slot);
    }
}

function openPhoneFromInv() {
    isInventoryOpen = false;
    document.getElementById('ransom-inventory').style.display = 'none';
    fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'inventory' }) });
    setTimeout(() => { fetch(`https://${GetParentResourceName()}/triggerPhoneFromInv`, { method: 'POST' }); }, 100);
}

function playEmote(type) {
    fetch(`https://${GetParentResourceName()}/playEmote`, { method: 'POST', body: JSON.stringify({ type: type }) });
}

function initiateTransfer() {
    const target = document.getElementById('bank-target').value;
    const amount = document.getElementById('bank-amount').value;
    
    if (!target || !amount) return;

    fetch(`https://${GetParentResourceName()}/transferRC`, {
        method: 'POST',
        body: JSON.stringify({ target: target, amount: amount })
    }).then(res => res.json()).then(data => {
        if (data.success) {
            openApp('banking'); // Refresh app view
        }
    });
}

function requestDrone(type) {
    fetch(`https://${GetParentResourceName()}/requestDrone`, { method: 'POST', body: JSON.stringify({ type: type }) });
}

function copyAdminCoords() {
    const coords = document.getElementById('admin-coords').innerText;
    const el = document.createElement('textarea');
    el.value = coords;
    document.body.appendChild(el);
    el.select();
    document.execCommand('copy');
    document.body.removeChild(el);
}

function spawnOperativeBundle() {
    fetch(`https://${GetParentResourceName()}/spawnOperativeBundle`, { method: 'POST' });
}

function openWallet(data) {
    document.getElementById('wallet-manifest').style.display = 'block';
    if(data) {
        // Debit card details
        const cardNameEl = document.getElementById('wallet-card-name');
        const cardCidEl = document.getElementById('wallet-cid');
        if (cardNameEl) cardNameEl.innerText = data.name ? data.name.toUpperCase() : 'UNKNOWN';
        if (cardCidEl) cardCidEl.innerText = data.cid || '-------';
        
        // ID card details
        const idNameEl = document.getElementById('id-card-fullname');
        const idDobEl = document.getElementById('id-card-dob');
        const idCidEl = document.getElementById('id-card-cid');
        const idAddressEl = document.getElementById('id-card-address');
        if (idNameEl) idNameEl.innerText = data.name ? data.name.toUpperCase() : 'UNKNOWN';
        if (idDobEl) idDobEl.innerText = (data.gender || 'M') + " // " + (data.dob || '--/--/----');
        if (idCidEl) idCidEl.innerText = data.cid || '-------';
        if (idAddressEl) idAddressEl.innerText = data.address || 'APARTMENTS // UNKNOWN';
        
        // Dynamic physical item stolen overlay toggles
        const debitOverlay = document.getElementById('debit-card-stolen-overlay');
        const idOverlay = document.getElementById('id-card-stolen-overlay');
        if (debitOverlay) debitOverlay.style.display = data.hasDebit ? 'none' : 'flex';
        if (idOverlay) idOverlay.style.display = data.hasID ? 'none' : 'flex';
        
        // Default to debit tab
        switchWalletTab('debit');
    }
    fetch(`https://${GetParentResourceName()}/getBalance`, { method: 'POST', body: '{}' })
        .then(res => res.json()).then(bal => {
            const elCash = document.getElementById('wallet-cash');
            const elRc = document.getElementById('wallet-rc');
            if (elCash) elCash.innerText = "$" + (bal.cash || 0).toLocaleString();
            if (elRc) elRc.innerText = (bal.rc || 0) + " RC";
        });
}

function switchWalletTab(tab) {
    const debitView = document.getElementById('wallet-debit-card-view');
    const idView = document.getElementById('wallet-id-card-view');
    const btnDebit = document.getElementById('tab-btn-debit');
    const btnId = document.getElementById('tab-btn-id');
    
    if (tab === 'debit') {
        if (debitView) debitView.style.display = 'block';
        if (idView) idView.style.display = 'none';
        
        if (btnDebit) {
            btnDebit.style.background = 'rgba(0,122,255,0.15)';
            btnDebit.style.border = '1px solid rgba(0,122,255,0.3)';
            btnDebit.style.color = '#007aff';
        }
        if (btnId) {
            btnId.style.background = 'rgba(255,255,255,0.05)';
            btnId.style.border = '1px solid rgba(255,255,255,0.1)';
            btnId.style.color = 'rgba(255,255,255,0.6)';
        }
    } else {
        if (debitView) debitView.style.display = 'none';
        if (idView) idView.style.display = 'block';
        
        if (btnDebit) {
            btnDebit.style.background = 'rgba(255,255,255,0.05)';
            btnDebit.style.border = '1px solid rgba(255,255,255,0.1)';
            btnDebit.style.color = 'rgba(255,255,255,0.6)';
        }
        if (btnId) {
            btnId.style.background = 'rgba(0,122,255,0.15)';
            btnId.style.border = '1px solid rgba(0,122,255,0.3)';
            btnId.style.color = '#007aff';
        }
    }
}

function closeWallet() {
    document.getElementById('wallet-manifest').style.display = 'none';
    fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'wallet' }) });
}

function handleWalletCash(action) {
    const amountInp = document.getElementById('wallet-cash-amount');
    if (!amountInp) return;
    const amount = parseInt(amountInp.value);
    if (isNaN(amount) || amount <= 0) return;
    
    const callback = action === 'deposit' ? 'depositCashWallet' : 'withdrawCashWallet';
    fetch(`https://${GetParentResourceName()}/${callback}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ amount: amount })
    });
    
    amountInp.value = '';
}

function toggleCardSecurity(isHidden) {
    const statusEl = document.getElementById('wallet-security-status');
    if (isHidden) {
        statusEl.innerText = "CARD IS HIDDEN & SECURE";
        statusEl.style.color = "#2ecc71";
    } else {
        statusEl.innerText = "WARNING: CARD IS PULLED OUT & VULNERABLE TO THEFT";
        statusEl.style.color = "#ff003c";
    }
    fetch(`https://${GetParentResourceName()}/toggleCardSecurity`, { method: 'POST', body: JSON.stringify({ hidden: isHidden }) });
}

function openSIM(data) {
    document.getElementById('sim-directory').style.display = 'block';
    const list = document.getElementById('sim-contact-list');
    list.innerHTML = '';
    data.contacts.forEach(c => {
        const div = document.createElement('div');
        div.className = 'nav-item active';
        div.innerHTML = `<i class="fas fa-signal" style="color:var(--ransom-amber); font-size:8px; margin-right:10px;"></i> ${c.name}`;
        list.appendChild(div);
    });
}

function closeSIM() {
    document.getElementById('sim-directory').style.display = 'none';
    fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'sim' }) });
}

function teleportTo(sector) {
    fetch(`https://${GetParentResourceName()}/teleportTo`, { method: 'POST', body: JSON.stringify({ target: sector }) });
}

window.addEventListener('message', (event) => {
    const action = event.data.action;
    const data = event.data.payload || event.data;

    if (action === 'openInventory')  toggleInventory(true, data);
    if (action === 'openPhone')      togglePhone(true, data);
    if (action === 'openNexus')      toggleNexus(true, data);
    if (action === 'updateMedical')  updateMedicalHUD(data.limbs);
    if (action === 'openDrugSale')   toggleDrugSale(true, data);
    if (action === 'updateHUD')      updateTacticalHUD(data);
    if (action === 'toggleHUD') {
        const hud = document.getElementById('oasis-hud');
        if (hud) hud.style.display = data.visible ? 'block' : 'none';
        const surv = document.getElementById('survival-bars');
        // surv.style.display is hidden by default per user request, but if they want it toggled we keep it hidden:
        if (surv) surv.style.display = 'none'; 
    }
    if (action === 'openCreator')    toggleCreator(true);
    if (action === 'openGrimoire')   toggleGrimoire(true, data);
    if (action === 'openClothing')   toggleApparel(true, data);
    if (action === 'showZoneAlert')  showZoneAlert(data);
    if (action === 'hideZoneAlert')  hideZoneAlert();
    if (action === 'openHospital')   openHospitalScreen(data);
    if (action === 'updateWalletBalance') {
        const elCash = document.getElementById('wallet-cash');
        const elRc = document.getElementById('wallet-rc');
        if (elCash) elCash.innerText = "$" + (data.cash || 0).toLocaleString();
        if (elRc) elRc.innerText = (data.rc || 0) + " RC";
        
        const phoneCash = document.getElementById('phone-cash-balance');
        const phoneRc = document.getElementById('phone-rc-balance');
        const invRc = document.getElementById('rc-balance');
        if (phoneCash) phoneCash.innerText = "$" + (data.cash || 0).toLocaleString();
        if (phoneRc) phoneRc.innerText = (data.rc || 0) + " RC";
        if (invRc) invRc.innerText = (data.rc || 0) + " RC";
    }
    if (action === 'closeUI') {
        toggleInventory(false);
        togglePhone(false);
        toggleNexus(false);
        toggleDrugSale(false);
        toggleCreator(false);
        toggleGrimoire(false);
        toggleApparel(false);
        const wallet = document.getElementById('wallet-manifest');
        const sim    = document.getElementById('sim-directory');
        if (wallet) wallet.style.display = 'none';
        if (sim)    sim.style.display    = 'none';
    }
});

// ============================================================
// ZONE ALERT POPUP
// ============================================================
let zoneAlertTimer = null;

function showZoneAlert(data) {
    const el    = document.getElementById('zone-alert');
    const inner = document.getElementById('zone-alert-inner');
    if (!el || !inner) return;

    const isStealthMode = data.status === 'STEALTH';

    document.getElementById('zone-alert-name').innerText   = data.zone   || 'OBJECTIVE_ZONE';
    document.getElementById('zone-alert-status').innerText = isStealthMode ? 'STEALTH_ACTIVE' : 'SIGNAL_EXPOSED';
    document.getElementById('zone-alert-msg').innerText    = data.message || '';
    document.getElementById('zone-alert-label').innerText  = isStealthMode ? 'ZONE_ENTERED // OFF-GRID' : 'ENTERING_REDZONE';

    inner.className = isStealthMode ? 'stealth' : '';

    el.style.display = 'block';
    // Force reflow so transition fires
    void el.offsetWidth;
    el.classList.add('visible');

    // Auto-hide after 5s
    if (zoneAlertTimer) clearTimeout(zoneAlertTimer);
    zoneAlertTimer = setTimeout(() => hideZoneAlert(), 5000);
}

function hideZoneAlert() {
    const el = document.getElementById('zone-alert');
    if (!el) return;
    el.classList.remove('visible');
    setTimeout(() => { el.style.display = 'none'; }, 500);
}

// 1. Character Creator
function toggleCreator(state) {
    const el = document.getElementById('biometric-creator');
    if (el) el.style.display = state ? 'flex' : 'none';
}

function finalizeCharacter() {
    const data = {
        firstname: document.getElementById('creator-firstname').value,
        lastname: document.getElementById('creator-lastname').value,
        birthdate: document.getElementById('creator-dob').value,
        specialty: document.getElementById('creator-specialty').value
    };

    if (data.firstname && data.lastname && data.birthdate) {
        fetch(`https://${GetParentResourceName()}/setupCharacter`, {
            method: 'POST',
            body: JSON.stringify(data)
        });
        toggleCreator(false);
    } else {
        alert('BIOMETRIC_DATA_INCOMPLETE');
    }
}

// 2. Neural Grimoire
function toggleGrimoire(state, data) {
    const el = document.getElementById('neural-grimoire');
    if (!el) return;
    el.style.display = state ? 'flex' : 'none';
    if (state && data.abilities) {
        renderAbilityList(data.abilities, data.level);
    }
}

function renderAbilityList(abilities, level) {
    const list = document.getElementById('ability-list');
    list.innerHTML = '';
    Object.keys(abilities).forEach(id => {
        const a = abilities[id];
        const div = document.createElement('div');
        div.className = level >= a.level ? 'ability-item active' : 'ability-item locked';
        div.onclick = () => previewAbility(a);
        div.innerHTML = `
            <i class="${a.icon}"></i>
            <div class="ability-name">${a.label}</div>
            <div class="ability-level">LVL_${a.level}</div>
        `;
        list.appendChild(div);
    });
}

function previewAbility(a) {
    const details = document.getElementById('ability-details');
    details.innerHTML = `
        <h3 style="color:var(--ransom-amber);">${a.label}</h3>
        <p style="font-size:12px; margin-top:10px;">${a.instruction}</p>
        <div style="font-size:10px; opacity:0.5; margin-top:20px;">MANIFEST_DESCRIPTION:</div>
        <p style="font-size:12px;">${a.description}</p>
        <div style="font-size:10px; opacity:0.5; margin-top:20px;">COOLDOWN: ${a.cooldown/1000}s</div>
    `;
}

function closeGrimoire() {
    toggleGrimoire(false);
    fetch(`https://${GetParentResourceName()}/closeGrimoire`, { method: 'POST' });
}

// 3. Clothing Store
let currentApparelSelection = {};
function toggleApparel(state, data) {
    const el = document.getElementById('apparel-manifest');
    if (!el) return;
    el.style.display = state ? 'flex' : 'none';
    if (state && data.items) {
        renderApparelGrid(data.items);
    }
}

function renderApparelGrid(items) {
    const grid = document.getElementById('apparel-grid');
    grid.innerHTML = '';
    items.forEach(item => {
        const div = document.createElement('div');
        div.className = `apparel-item rarity-${item.rarity}`;
        div.onclick = () => previewApparel(item);
        div.innerHTML = `
            <i class="fas fa-shirt"></i>
            <div class="item-name">${item.label}</div>
            <div class="item-price">${item.price} RC</div>
        `;
        grid.appendChild(div);
    });
}

function previewApparel(item) {
    currentApparelSelection = item;
    document.getElementById('apparel-total-price').innerText = item.price + " RC";
    fetch(`https://${GetParentResourceName()}/previewClothing`, {
        method: 'POST',
        body: JSON.stringify({ item: item })
    });
}

function buyApparel() {
    if (!currentApparelSelection.price) return;
    fetch(`https://${GetParentResourceName()}/buyClothing`, {
        method: 'POST',
        body: JSON.stringify({ item: currentApparelSelection })
    });
}

function closeApparel() {
    toggleApparel(false);
    fetch(`https://${GetParentResourceName()}/closeClothing`, { method: 'POST' });
}

function updateTacticalHUD(data) {
    const bars = ['health', 'armor', 'stamina', 'hunger', 'thirst', 'adrenaline'];
    bars.forEach(stat => {
        const val = data[stat] || 0;
        const el = document.getElementById(`${stat}-bar`);
        const module = document.getElementById(stat);
        if (el) el.style.width = val + "%";
        
        if (module) {
            if (data.isBuffed && (stat === 'health' || stat === 'stamina')) {
                module.classList.add('buffed');
            } else {
                module.classList.remove('buffed');
            }
        }
    });

    if (data.street) document.getElementById('street-name').innerText = data.street.toUpperCase();
    if (data.zone) document.getElementById('zone-name').innerText = data.zone.toUpperCase();

    // Wanted stars update
    const wContainer = document.getElementById('hud-wanted-stars');
    if (wContainer) {
        const threat = data.threatLevel || 0.0;
        if (threat > 0.0) {
            wContainer.style.display = 'flex';
            // Each star represents 20% threat
            for (let i = 1; i <= 5; i++) {
                const star = document.getElementById(`wstar-${i}`);
                if (star) {
                    if (threat >= i * 20.0) {
                        star.classList.add('active');
                    } else {
                        star.classList.remove('active');
                    }
                }
            }
        } else {
            wContainer.style.display = 'none';
        }
    }
}

window.addEventListener('keydown', (event) => {
    const key = event.key.toLowerCase();
    if (key === 'escape' || key === 'tab' || key === 'm') {
        const drugSale = document.getElementById('ransom-drug-sale');
        const creator = document.getElementById('biometric-creator');
        const grimoire = document.getElementById('neural-grimoire');
        const apparel = document.getElementById('apparel-manifest');
        const dialogue = document.getElementById('npc-dialogue-ui');

        const isDrugSaleOpen = drugSale && drugSale.style.display === 'flex';
        const isGrimoireOpen = grimoire && grimoire.style.display === 'flex';
        const isApparelOpen = apparel && apparel.style.display === 'flex';
        const isDialogueOpen = dialogue && dialogue.style.display === 'block';

        if (isInventoryOpen || isPhoneOpen || isDrugSaleOpen || isGrimoireOpen || isApparelOpen || isDialogueOpen) {
            if (creator && creator.style.display === 'flex') return; // Can't escape creator

            toggleInventory(false);
            togglePhone(false);
            toggleNexus(false);
            toggleDrugSale(false);
            toggleGrimoire(false);
            toggleApparel(false);
            
            if (isDialogueOpen) closeNPCDialogue();
            
            const wallet = document.getElementById('wallet-manifest');
            const sim = document.getElementById('sim-directory');
            if (wallet) wallet.style.display = 'none';
            if (sim) sim.style.display = 'none';
            
            fetch(`https://${GetParentResourceName()}/closeUI`, { 
                method: 'POST', 
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ ui: 'all' }) 
            });
        }
    }
});

function combineHardware() {
    fetch(`https://${GetParentResourceName()}/combineHardware`, { method: 'POST', body: '{}' });
}


// =========================================
// FACILITY UI LOGIC (MINER & LAUNDRY)
// =========================================

function toggleMinerUI(state, data) {
    const el = document.getElementById('miner-ui');
    if (!el) return;
    if (state) {
        el.style.display = 'flex';
        document.getElementById('miner-balance').innerText = (data && data.balance ? data.balance : "0.00") + " BTC";
    } else {
        el.style.display = 'none';
    }
}

function collectBitcoin() {
    fetch(`https://${GetParentResourceName()}/collectBitcoin`, { method: 'POST', body: '{}' });
    closeMinerUI();
}

function closeMinerUI() {
    toggleMinerUI(false);
    fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'miner' }) });
}

function toggleLaundryUI(state) {
    const el = document.getElementById('laundry-ui');
    if (!el) return;
    el.style.display = state ? 'flex' : 'none';
    if (state) {
        const input = document.getElementById('laundry-amount');
        if (input) input.value = '';
    }
}

function startLaundry() {
    const input = document.getElementById('laundry-amount');
    const amt = input ? parseInt(input.value) : 0;
    if (!amt || amt <= 0) return;
    
    fetch(`https://${GetParentResourceName()}/startLaundry`, { 
        method: 'POST', 
        body: JSON.stringify({ amount: amt }) 
    });
    closeLaundryUI();
}

function closeLaundryUI() {
    toggleLaundryUI(false);
    fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'laundry' }) });
}

window.addEventListener('message', (event) => {
    const action = event.data.action;
    const data = event.data.payload || event.data;

    if (action === 'openMinerUI') toggleMinerUI(true, data);
    if (action === 'openLaundryUI') toggleLaundryUI(true);
    if (action === 'closeUI') {
        toggleMinerUI(false);
        toggleLaundryUI(false);
    }
});

// =========================================
// SPAWN SELECTOR LOGIC
// =========================================

let selectedSpawn = null;
let availableSpawns = [];

function toggleSpawnSelector(state, data) {
    const el = document.getElementById('spawn-selector');
    if (!el) return;
    
    if (state && data) {
        el.style.display = 'block';
        availableSpawns = data;
        
        const list = document.getElementById('spawn-locations');
        list.innerHTML = '';
        
        data.forEach((spawn, idx) => {
            const btn = document.createElement('div');
            btn.className = 'spawn-location-btn';
            if (idx === 0) {
                btn.classList.add('active');
                selectedSpawn = spawn.id;
            }
            
            btn.onclick = () => {
                document.querySelectorAll('.spawn-location-btn').forEach(b => b.classList.remove('active'));
                btn.classList.add('active');
                selectedSpawn = spawn.id;
                // Tell client to move camera to preview location
                fetch(`https://${GetParentResourceName()}/previewSpawn`, { method: 'POST', body: JSON.stringify({ id: spawn.id }) });
            };
            
            btn.innerHTML = `
                <i class="${spawn.icon} spawn-icon"></i>
                <div>
                    <div class="spawn-title">${spawn.label}</div>
                    <div class="spawn-subtitle">${spawn.sublabel}</div>
                </div>
            `;
            list.appendChild(btn);
        });
        
        // Preview first spawn
        if (data.length > 0) {
            fetch(`https://${GetParentResourceName()}/previewSpawn`, { method: 'POST', body: JSON.stringify({ id: data[0].id }) });
        }
    } else {
        el.style.display = 'none';
    }
}

function confirmSpawn() {
    if (!selectedSpawn) return;
    fetch(`https://${GetParentResourceName()}/confirmSpawn`, { method: 'POST', body: JSON.stringify({ id: selectedSpawn }) });
    toggleSpawnSelector(false);
}

// Add event listener binding
window.addEventListener('message', (event) => {
    const action = event.data.action;
    const data = event.data.payload || event.data;

    if (action === 'openSpawnSelector') toggleSpawnSelector(true, data);
});

// =========================================
// CLOTHING MENU LOGIC
// =========================================

let currentClothingCategory = 'Head';
let clothingData = {
    drawableId: 0,
    maxDrawable: 0,
    textureId: 0,
    maxTexture: 0
};

// Maps UI categories to FiveM Component IDs
const categoryMap = {
    'Head': 0,
    'Mask': 1,
    'Torso': 11,
    'Legs': 4,
    'Bags': 5,
    'Shoes': 6,
    'Accessories': 7,
    'Undershirt': 8,
    'Body Armor': 9,
    'Decals': 10,
    'Jackets': 11
};

function toggleClothingMenu(state) {
    const el = document.getElementById('clothing-menu');
    if (!el) return;
    
    if (state) {
        el.style.display = 'block';
        selectClothingCategory('Torso'); // Default
    } else {
        el.style.display = 'none';
        fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST' });
    }
}

function selectClothingCategory(cat) {
    currentClothingCategory = cat;
    
    // Update active button
    document.querySelectorAll('.clothing-cat-btn').forEach(btn => {
        btn.classList.remove('active');
        if (btn.innerText === cat) btn.classList.add('active');
    });
    
    // Fetch limits from client
    fetch(`https://${GetParentResourceName()}/getClothingData`, {
        method: 'POST',
        body: JSON.stringify({ componentId: categoryMap[cat] })
    }).then(resp => resp.json()).then(data => {
        clothingData = data;
        updateClothingUI();
    });
}

function updateClothingUI() {
    // Update the DOM to show current drawable and texture
    const spans = document.querySelectorAll('#clothing-menu .slider-btn ~ span');
    if (spans.length >= 2) {
        spans[0].innerText = `${clothingData.drawableId} / ${clothingData.maxDrawable}`;
        spans[1].innerText = `${clothingData.textureId} / ${clothingData.maxTexture}`;
    }
    
    // Send to client to update physical ped
    fetch(`https://${GetParentResourceName()}/updatePedClothing`, {
        method: 'POST',
        body: JSON.stringify({
            componentId: categoryMap[currentClothingCategory],
            drawableId: clothingData.drawableId,
            textureId: clothingData.textureId
        })
    });
}

// Adjust item IDs
function changeDrawable(dir) {
    clothingData.drawableId += dir;
    if (clothingData.drawableId < 0) clothingData.drawableId = clothingData.maxDrawable;
    if (clothingData.drawableId > clothingData.maxDrawable) clothingData.drawableId = 0;
    clothingData.textureId = 0; // Reset texture when changing item
    
    // We need to fetch new max textures for the new drawable
    fetch(`https://${GetParentResourceName()}/getMaxTextures`, {
        method: 'POST',
        body: JSON.stringify({ componentId: categoryMap[currentClothingCategory], drawableId: clothingData.drawableId })
    }).then(resp => resp.json()).then(data => {
        clothingData.maxTexture = data.maxTexture;
        updateClothingUI();
    });
}

// Adjust textures
function changeTexture(dir) {
    clothingData.textureId += dir;
    if (clothingData.textureId < 0) clothingData.textureId = clothingData.maxTexture;
    if (clothingData.textureId > clothingData.maxTexture) clothingData.textureId = 0;
    updateClothingUI();
}

function confirmClothing() {
    fetch(`https://${GetParentResourceName()}/saveClothing`, { method: 'POST' });
    toggleClothingMenu(false);
}

function cancelClothing() {
    fetch(`https://${GetParentResourceName()}/cancelClothing`, { method: 'POST' });
    toggleClothingMenu(false);
}

// Attach listeners to slider buttons
document.addEventListener('DOMContentLoaded', () => {
    const btns = document.querySelectorAll('.clothing-cat-btn');
    btns.forEach(btn => {
        btn.onclick = () => selectClothingCategory(btn.innerText);
    });
    
    const sliders = document.querySelectorAll('#clothing-menu .slider-btn');
    if (sliders.length >= 4) {
        sliders[0].onclick = () => changeDrawable(-1);
        sliders[1].onclick = () => changeDrawable(1);
        sliders[2].onclick = () => changeTexture(-1);
        sliders[3].onclick = () => changeTexture(1);
    }
});

// Add event listener binding for clothing
window.addEventListener('message', (event) => {
    const action = event.data.action;
    if (action === 'openClothingMenu') toggleClothingMenu(true);
});

// =========================================
// WEAPON WORKBENCH LOGIC
// =========================================

const blueprints = [
    { id: 'weapon_pistol', name: 'Vintage Pistol', cost: 'Iron x10, Springs x2' },
    { id: 'weapon_smg', name: 'Tactical SMG', cost: 'Steel x15, Gears x5' },
    { id: 'weapon_assaultrifle', name: 'Assault Rifle', cost: 'Aluminum x20, Electronics x3' }
];

const attachments = [
    { id: 'suppressor', name: 'Suppressor', icon: 'fas fa-volume-mute' },
    { id: 'flashlight', name: 'Flashlight', icon: 'fas fa-lightbulb' },
    { id: 'extendedclip', name: 'Extended Mag', icon: 'fas fa-bars' },
    { id: 'scope', name: 'Optic Scope', icon: 'fas fa-crosshairs' }
];

function toggleWorkbench(state, currentWeapon) {
    const el = document.getElementById('weapon-workbench');
    if (!el) return;
    
    if (state) {
        el.style.display = 'block';
        switchWeaponTab('craft');
        
        // Populate Blueprints
        const bpList = document.getElementById('blueprint-list');
        bpList.innerHTML = '';
        blueprints.forEach(bp => {
            bpList.innerHTML += `
                <div class="bp-card">
                    <div class="bp-info">
                        <h4>${bp.name}</h4>
                        <span>Requires: ${bp.cost}</span>
                    </div>
                    <button class="bp-btn" onclick="craftWeapon('${bp.id}')">CRAFT</button>
                </div>
            `;
        });
        
        // Populate Mods
        const eqName = document.getElementById('mod-equipped-name');
        if (currentWeapon && currentWeapon !== 'WEAPON_UNARMED') {
            eqName.innerText = 'Equipped: ' + currentWeapon;
            
            const attList = document.getElementById('attachment-list');
            attList.innerHTML = '';
            attachments.forEach(att => {
                attList.innerHTML += `
                    <div class="att-card" onclick="toggleAttachment('${att.id}')">
                        <i class="${att.icon}"></i>
                        <h4>${att.name}</h4>
                    </div>
                `;
            });
        } else {
            eqName.innerText = 'No Weapon Equipped';
            document.getElementById('attachment-list').innerHTML = '';
        }
        
    } else {
        el.style.display = 'none';
        fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST' });
    }
}

function switchWeaponTab(tab) {
    const craftBtn = document.getElementById('tab-craft-btn');
    const modBtn = document.getElementById('tab-mod-btn');
    
    if (craftBtn) craftBtn.classList.remove('active', 'active-tab');
    if (modBtn) modBtn.classList.remove('active', 'active-tab');
    
    document.getElementById('weapon-craft-section').style.display = 'none';
    document.getElementById('weapon-mod-section').style.display = 'none';
    
    if (tab === 'craft') {
        if (craftBtn) craftBtn.classList.add('active', 'active-tab');
        document.getElementById('weapon-craft-section').style.display = 'block';
    } else {
        if (modBtn) modBtn.classList.add('active', 'active-tab');
        document.getElementById('weapon-mod-section').style.display = 'block';
    }
}

let currentStats = { damage: 72, recoil: 45, accuracy: 60 };

function updateWorkbenchStats(dmg, rec, acc) {
    currentStats = { damage: dmg, recoil: rec, accuracy: acc };
    
    const dmgFill = document.getElementById('stat-bar-damage');
    const recFill = document.getElementById('stat-bar-recoil');
    const accFill = document.getElementById('stat-bar-accuracy');
    
    const dmgVal = document.getElementById('stat-val-damage');
    const recVal = document.getElementById('stat-val-recoil');
    const accVal = document.getElementById('stat-val-accuracy');
    
    if (dmgFill) dmgFill.style.width = dmg + '%';
    if (recFill) recFill.style.width = rec + '%';
    if (accFill) accFill.style.width = acc + '%';
    
    if (dmgVal) dmgVal.innerText = dmg + '%';
    if (recVal) recVal.innerText = rec + '%';
    if (accVal) accVal.innerText = acc + '%';
}

function craftWeapon(id) {
    const overlay = document.getElementById('calibration-overlay');
    const calText = document.getElementById('calibration-text');
    const calBar = document.getElementById('calibration-bar');
    
    if (overlay && calText && calBar) {
        overlay.style.display = 'flex';
        calText.innerText = 'MACHINING WEAPON RECEIVER...';
        calBar.style.width = '0%';
        
        let progress = 0;
        const interval = setInterval(() => {
            progress += 5;
            calBar.style.width = progress + '%';
            
            if (progress === 30) {
                calText.innerText = 'RIFLING BARREL SHROUD...';
            } else if (progress === 65) {
                calText.innerText = 'STABILIZING FIRING PIN PINCH...';
            } else if (progress === 90) {
                calText.innerText = 'FINALIZING RECEIVER DIAGNOSTICS...';
            }
            
            if (progress >= 100) {
                clearInterval(interval);
                setTimeout(() => {
                    overlay.style.display = 'none';
                    fetch(`https://${GetParentResourceName()}/craftWeapon`, { method: 'POST', body: JSON.stringify({ id: id }) });
                    closeWorkbench();
                }, 400);
            }
        }, 120);
    } else {
        fetch(`https://${GetParentResourceName()}/craftWeapon`, { method: 'POST', body: JSON.stringify({ id: id }) });
        closeWorkbench();
    }
}

function toggleAttachment(id) {
    const overlay = document.getElementById('calibration-overlay');
    const calText = document.getElementById('calibration-text');
    const calBar = document.getElementById('calibration-bar');
    const weaponIcon = document.getElementById('blueprint-weapon-icon');
    
    let boostText = 'INSTALLING COMPONENT...';
    let newDmg = currentStats.damage;
    let newRec = currentStats.recoil;
    let newAcc = currentStats.accuracy;
    
    if (id === 'suppressor') {
        boostText = 'CALIBRATING COLLAR SUPPRESSOR...';
        newRec += 15;
        newDmg -= 5;
    } else if (id === 'flashlight') {
        boostText = 'WIRING BRACKET FLASHLIGHT...';
        newAcc += 10;
    } else if (id === 'extendedclip') {
        boostText = 'EXTENDING ROTARY MAGAZINE SPRINGS...';
        newDmg += 5;
        newRec -= 8;
    } else if (id === 'scope') {
        boostText = 'SYNCHRONIZING ZERO OPTIC RETICLE...';
        newAcc += 20;
    }
    
    newDmg = Math.max(10, Math.min(100, newDmg));
    newRec = Math.max(10, Math.min(100, newRec));
    newAcc = Math.max(10, Math.min(100, newAcc));
    
    if (overlay && calText && calBar) {
        overlay.style.display = 'flex';
        calText.innerText = boostText;
        calBar.style.width = '0%';
        
        let progress = 0;
        const interval = setInterval(() => {
            progress += 5;
            calBar.style.width = progress + '%';
            if (progress >= 100) {
                clearInterval(interval);
                setTimeout(() => {
                    overlay.style.display = 'none';
                    if (weaponIcon) {
                        weaponIcon.style.color = '#00f5c4';
                        setTimeout(() => weaponIcon.style.color = 'rgba(255,149,0,0.15)', 500);
                    }
                    updateWorkbenchStats(newDmg, newRec, newAcc);
                    fetch(`https://${GetParentResourceName()}/toggleAttachment`, { method: 'POST', body: JSON.stringify({ id: id }) });
                }, 400);
            }
        }, 80);
    } else {
        fetch(`https://${GetParentResourceName()}/toggleAttachment`, { method: 'POST', body: JSON.stringify({ id: id }) });
    }
}

function closeWorkbench() {
    toggleWorkbench(false);
}

// NPC Dossier System
let activeNPCEntity = null;
let activeNPCQuest = null;
let activeNPCDrug = null;

function openNPCDossier(data) {
    activeNPCEntity = data.entity;
    activeNPCDrug = data.drug;
    activeNPCQuest = data.quest;

    document.getElementById('npc-name').innerText = data.name;
    document.getElementById('npc-drug').innerText = data.drugLabel || data.drug;

    const questTitle = document.getElementById('npc-quest-title');
    const questDesc = document.getElementById('npc-quest-desc');
    const promptQuest = document.getElementById('prompt-quest');

    if (data.quest) {
        questTitle.innerText = data.quest.title;
        questTitle.style.color = '#ff9500';
        questDesc.innerText = data.quest.desc;
        promptQuest.style.display = 'flex';
    } else {
        questTitle.innerText = "NO ACTIVE CONTRACTS";
        questTitle.style.color = '#00f5c4';
        questDesc.innerText = "Secure network connection established.";
        promptQuest.style.display = 'none';
    }

    const promptSell = document.getElementById('prompt-sell');
    if (data.hasDrug) {
        promptSell.style.display = 'flex';
    } else {
        promptSell.style.display = 'none';
    }

    document.getElementById('npc-dossier-ui').style.display = 'block';
}

function closeNPCDossier() {
    document.getElementById('npc-dossier-ui').style.display = 'none';
}

let activeInitialNode = null;

// Interactive Dialogue System
function openNPCDialogue(data) {
    document.getElementById('dialogue-npc-name').innerText = data.name || "THE FIXER";
    document.getElementById('npc-dialogue-ui').style.display = 'block';
    activeInitialNode = data.initialNode;
    loadDialogueNode(data.initialNode);
}

function closeNPCDialogue() {
    document.getElementById('npc-dialogue-ui').style.display = 'none';
    fetch(`https://${GetParentResourceName()}/closeDialogue`, { method: 'POST', body: JSON.stringify({}) });
}

function loadDialogueNode(node) {
    if (!node) {
        closeNPCDialogue();
        return;
    }

    document.getElementById('dialogue-npc-text').innerText = node.text;

    const choicesEl = document.getElementById('dialogue-choices');
    choicesEl.innerHTML = '';

    node.choices.forEach((choice, index) => {
        const btn = document.createElement('button');
        btn.className = 'phone-btn';
        btn.style.cssText = 'width: 100%; text-align: left; padding: 12px 15px; background: rgba(255,149,0,0.06); border: 1px solid rgba(255,149,0,0.25); color: white; border-radius: 8px; transition: all 0.2s; font-size: 10px; font-weight: 500; font-family: "JetBrains Mono", monospace; cursor: pointer;';
        
        btn.onmouseover = () => {
            btn.style.background = 'rgba(255,149,0,0.15)';
            btn.style.borderColor = 'rgba(255,149,0,0.5)';
        };
        btn.onmouseout = () => {
            btn.style.background = 'rgba(255,149,0,0.06)';
            btn.style.borderColor = 'rgba(255,149,0,0.25)';
        };

        btn.innerHTML = `<span style="color:var(--ransom-amber); font-weight:900; margin-right:8px;">[${index + 1}]</span> ${choice.label}`;
        btn.onclick = () => {
            if (choice.action === 'close') {
                closeNPCDialogue();
            } else if (choice.action === 'trigger') {
                closeNPCDialogue();
                fetch(`https://${GetParentResourceName()}/selectDialogueAction`, {
                    method: 'POST',
                    body: JSON.stringify({ actionId: choice.actionId })
                });
            } else if (choice.nextNode) {
                if (choice.nextNode === 'initial') {
                    loadDialogueNode(activeInitialNode);
                } else {
                    loadDialogueNode(choice.nextNode);
                }
            }
        };
        choicesEl.appendChild(btn);
    });
}

window.addEventListener('message', (event) => {
    const action = event.data.action;
    if (action === 'openWorkbench') toggleWorkbench(true, event.data.weapon);
    if (action === 'openNPCDossier') openNPCDossier(event.data);
    if (action === 'closeNPCDossier') closeNPCDossier();
    if (action === 'openNPCDialogue') openNPCDialogue(event.data);
    if (action === 'updateDossierPosition') {
        const el = document.getElementById('npc-dossier-ui');
        if (el) {
            if (event.data.visible) {
                el.style.display = 'block';
                el.style.position = 'absolute';
                el.style.left = (event.data.x * 100) + '%';
                el.style.top = (event.data.y * 100) + '%';
                el.style.transform = 'translate(-50%, -50%)'; // perfectly center the projected panel over the NPC
            } else {
                el.style.display = 'none';
            }
        }
    }
});

// Tri-Tab Inventory Right Panel Switcher
function switchInvRightTab(tab) {
    const groupContent = document.getElementById('inv-right-group-content');
    const contractsContent = document.getElementById('inv-right-contracts-content');
    const callersContent = document.getElementById('inv-right-callers-content');
    const groupBtn = document.getElementById('inv-tab-group-btn');
    const contractsBtn = document.getElementById('inv-tab-contracts-btn');
    const callersBtn = document.getElementById('inv-tab-callers-btn');

    if (!groupContent || !contractsContent || !callersContent || !groupBtn || !contractsBtn || !callersBtn) return;

    // Reset display
    groupContent.style.display = 'none';
    contractsContent.style.display = 'none';
    callersContent.style.display = 'none';

    // Reset active button class
    groupBtn.classList.remove('active-tab');
    contractsBtn.classList.remove('active-tab');
    callersBtn.classList.remove('active-tab');

    if (tab === 'group') {
        groupContent.style.display = 'flex';
        groupBtn.classList.add('active-tab');
    } else if (tab === 'contracts') {
        contractsContent.style.display = 'block';
        contractsBtn.classList.add('active-tab');
    } else if (tab === 'callers') {
        callersContent.style.display = 'flex';
        callersBtn.classList.add('active-tab');
        updateRecentCallersList();
    }
}

function updateRecentCallersList() {
    const list = document.getElementById('inv-callers-list');
    if (!list) return;

    const defaultCallers = [
        { name: "THE FIXER", id: "fixer", type: "incoming", msg: "EMP package is active and ready.", time: "2m ago", icon: "fa-user-secret", color: "var(--ransom-amber)" },
        { name: "THE BROKER", id: "broker", type: "outgoing", msg: "New blueprints successfully decrypted.", time: "1h ago", icon: "fa-network-wired", color: "#007aff" },
        { name: "CELL INFORMANT", id: "informant", type: "missed", msg: "Cops are scanning sector 4. Off-grid now.", time: "4h ago", icon: "fa-skull", color: "#ff3b30" }
    ];

    fetch(`https://${GetParentResourceName()}/getOnlineContacts`, { method: 'POST' })
        .then(res => res.json())
        .then(data => {
            list.innerHTML = '';
            const allCallers = [...defaultCallers];
            if (data && data.contacts && data.contacts.length > 0) {
                data.contacts.forEach(c => {
                    allCallers.unshift({
                        name: c.name,
                        id: c.id,
                        type: "online",
                        msg: "Operative active on secure network link.",
                        time: "Active Now",
                        icon: "fa-signal",
                        color: "#2ecc71"
                    });
                });
            }

            allCallers.forEach(caller => {
                const card = document.createElement('div');
                card.className = 'glass-panel';
                card.style.cssText = 'padding:10px 14px; border-radius:10px; border-left:3px solid ' + caller.color + '; display:flex; align-items:center; gap:10px; cursor:pointer; margin-bottom: 2px;';
                
                let typeIcon = '';
                if (caller.type === 'incoming') {
                    typeIcon = '<i class="fas fa-phone-arrow-down-left" style="color:#2ecc71; margin-right:4px;"></i>Incoming';
                } else if (caller.type === 'outgoing') {
                    typeIcon = '<i class="fas fa-phone-arrow-up-right" style="color:#007aff; margin-right:4px;"></i>Outgoing';
                } else if (caller.type === 'missed') {
                    typeIcon = '<i class="fas fa-phone-slash" style="color:#ff3b30; margin-right:4px;"></i>Missed';
                } else {
                    typeIcon = '<i class="fas fa-circle-dot" style="color:#2ecc71; margin-right:4px;"></i>Secure Signal';
                }

                card.innerHTML = `
                    <div style="width:28px; height:28px; border-radius:50%; background:rgba(255,255,255,0.03); border:1px solid ${caller.color}; display:flex; align-items:center; justify-content:center;">
                        <i class="fas ${caller.icon}" style="color:${caller.color}; font-size:11px;"></i>
                    </div>
                    <div style="flex:1;">
                        <div style="display:flex; justify-content:space-between; align-items:center;">
                            <span style="font-size:11px; font-weight:900; color:white;">${caller.name}</span>
                            <span style="font-size:7px; color:rgba(255,255,255,0.3); font-weight: 700;">${caller.time}</span>
                        </div>
                        <div style="font-size:9px; color:rgba(255,255,255,0.5); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:140px; margin-top:2px;">"${caller.msg}"</div>
                        <div style="font-size:7px; color:rgba(255,255,255,0.3); margin-top:3px;">${typeIcon}</div>
                    </div>
                    <button id="dial-btn-${caller.id}" style="background:rgba(46,204,113,0.15); border:1px solid rgba(46,204,113,0.3); border-radius:6px; width:26px; height:26px; display:flex; align-items:center; justify-content:center; color:#2ecc71; cursor:pointer; outline:none; transition:all 0.2s;">
                        <i class="fas fa-phone" style="font-size:10px;"></i>
                    </button>
                `;
                
                const dialBtn = card.querySelector('button');
                dialBtn.onclick = (e) => {
                    e.stopPropagation();
                    dialContact(caller.id, caller.name);
                };
                dialBtn.addEventListener('mouseenter', () => {
                    dialBtn.style.background = 'rgba(46,204,113,0.3)';
                    dialBtn.style.transform = 'scale(1.05)';
                });
                dialBtn.addEventListener('mouseleave', () => {
                    dialBtn.style.background = 'rgba(46,204,113,0.15)';
                    dialBtn.style.transform = '';
                });

                list.appendChild(card);
            });
        }).catch(() => {
            list.innerHTML = '';
            defaultCallers.forEach(caller => {
                const card = document.createElement('div');
                card.className = 'glass-panel';
                card.style.cssText = 'padding:10px 14px; border-radius:10px; border-left:3px solid ' + caller.color + '; display:flex; align-items:center; gap:10px; cursor:pointer; margin-bottom: 2px;';
                
                let typeIcon = '';
                if (caller.type === 'incoming') {
                    typeIcon = '<i class="fas fa-phone-arrow-down-left" style="color:#2ecc71; margin-right:4px;"></i>Incoming';
                } else if (caller.type === 'outgoing') {
                    typeIcon = '<i class="fas fa-phone-arrow-up-right" style="color:#007aff; margin-right:4px;"></i>Outgoing';
                } else {
                    typeIcon = '<i class="fas fa-phone-slash" style="color:#ff3b30; margin-right:4px;"></i>Missed';
                }

                card.innerHTML = `
                    <div style="width:28px; height:28px; border-radius:50%; background:rgba(255,255,255,0.03); border:1px solid ${caller.color}; display:flex; align-items:center; justify-content:center;">
                        <i class="fas ${caller.icon}" style="color:${caller.color}; font-size:11px;"></i>
                    </div>
                    <div style="flex:1;">
                        <div style="display:flex; justify-content:space-between; align-items:center;">
                            <span style="font-size:11px; font-weight:900; color:white;">${caller.name}</span>
                            <span style="font-size:7px; color:rgba(255,255,255,0.3); font-weight: 700;">${caller.time}</span>
                        </div>
                        <div style="font-size:9px; color:rgba(255,255,255,0.5); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:140px; margin-top:2px;">"${caller.msg}"</div>
                        <div style="font-size:7px; color:rgba(255,255,255,0.3); margin-top:3px;">${typeIcon}</div>
                    </div>
                    <button id="dial-btn-${caller.id}" style="background:rgba(46,204,113,0.15); border:1px solid rgba(46,204,113,0.3); border-radius:6px; width:26px; height:26px; display:flex; align-items:center; justify-content:center; color:#2ecc71; cursor:pointer; outline:none; transition:all 0.2s;">
                        <i class="fas fa-phone" style="font-size:10px;"></i>
                    </button>
                `;
                
                const dialBtn = card.querySelector('button');
                dialBtn.onclick = (e) => {
                    e.stopPropagation();
                    dialContact(caller.id, caller.name);
                };
                dialBtn.addEventListener('mouseenter', () => {
                    dialBtn.style.background = 'rgba(46,204,113,0.3)';
                    dialBtn.style.transform = 'scale(1.05)';
                });
                dialBtn.addEventListener('mouseleave', () => {
                    dialBtn.style.background = 'rgba(46,204,113,0.15)';
                    dialBtn.style.transform = '';
                });

                list.appendChild(card);
            });
        });
}

function dialContact(id, name) {
    const audio = new Audio('https://assets.mixkit.co/active_storage/sfx/1657/1657-84.wav');
    audio.volume = 0.25;
    audio.play().catch(() => {});

    fetch(`https://${GetParentResourceName()}/dialContact`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: id, name: name })
    });
}

// GPS Waypoint Mark Post Back
function setInvGPS(x, y, label) {
    fetch(`https://${GetParentResourceName()}/setWaypoint`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ x: x, y: y, label: label })
    }).catch(err => console.error("GPS post failed:", err));
}
