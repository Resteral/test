let currentTab = 'dashboard';

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'show') {
        document.getElementById('app').classList.add('visible');
        updateUI(data.payload);
    } else if (data.action === 'hide') {
        document.getElementById('app').classList.remove('visible');
    }
});

function updateUI(payload) {
    if (payload.player) {
        document.getElementById('player-name').innerText = payload.player.name;
    }

    if (payload.stats) {
        document.getElementById('stat-turfs').innerText = payload.stats.turfCount || 0;
        document.getElementById('stat-influence').innerText = (payload.stats.influence || 0) + '%';
        document.getElementById('stat-profit').innerText = '$' + (payload.stats.profit || 0).toLocaleString();
    }

    // Update Group Tab
    if (payload.group) {
        document.getElementById('no-group').style.display = 'none';
        document.getElementById('group-content').style.display = 'block';
        document.getElementById('group-name').innerText = payload.group.name;
        document.getElementById('group-member-count').innerText = payload.group.members.length;
        document.getElementById('group-role').innerText = payload.group.role;

        const memberList = document.getElementById('member-list');
        memberList.innerHTML = '';
        payload.group.members.forEach(member => {
            const tr = document.createElement('tr');
            tr.innerHTML = `
                <td>${member.name}</td>
                <td>${member.rank}</td>
                <td>${member.joined}</td>
                <td>
                    ${payload.group.role === 'Leader' && member.rank !== 'Leader' ? 
                        `<button class="btn btn-ghost" onclick="kickMember('${member.id}')" style="padding: 5px 10px;"><i class="fas fa-user-minus" style="color: var(--danger);"></i></button>` : 
                        '--'}
                </td>
            `;
            memberList.appendChild(tr);
        });
    } else {
        document.getElementById('no-group').style.display = 'block';
        document.getElementById('group-content').style.display = 'none';
    }

    // Update Turfs Tab
    const turfList = document.getElementById('turf-list');
    turfList.innerHTML = '';
    if (payload.turfs) {
        payload.turfs.forEach(turf => {
            const tr = document.createElement('tr');
            tr.innerHTML = `
                <td>${turf.name}</td>
                <td><span class="status-pill ${turf.controlledBy === 'Yours' ? 'owner' : 'contested'}">${turf.controlledBy}</span></td>
                <td>${turf.bonus}</td>
                <td>${turf.distance}m</td>
                <td><button class="btn btn-ghost" onclick="setGps('${turf.id}')">GPS</button></td>
            `;
            turfList.appendChild(tr);
        });
    }

    // Update Businesses Tab
    const businessList = document.getElementById('business-list');
    businessList.innerHTML = '';
    if (payload.businesses) {
        payload.businesses.forEach(biz => {
            const div = document.createElement('div');
            div.className = 'stat-card';
            div.innerHTML = `
                <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 15px;">
                    <div>
                        <h3 style="margin-bottom: 5px;">${biz.name}</h3>
                        <div style="font-size: 12px; color: var(--text-dim);">Turf: ${biz.turfId.toUpperCase()} | Level ${biz.level}</div>
                    </div>
                    <div style="background: rgba(59, 130, 246, 0.1); padding: 5px 10px; border-radius: 8px; color: var(--accent); font-size: 14px; font-weight: 600;">
                        $${biz.accumulated.toLocaleString()}
                    </div>
                </div>
                <div style="display: flex; gap: 10px;">
                    <button class="btn btn-primary" onclick="collectCash('${biz.id}')" style="flex: 1; padding: 10px; font-size: 13px;">
                        <i class="fas fa-hand-holding-dollar"></i> Collect
                    </button>
                    <button class="btn btn-ghost" onclick="setGpsToBiz('${biz.id}')" style="padding: 10px;">
                        <i class="fas fa-location-arrow"></i>
                    </button>
                </div>
            `;
            businessList.appendChild(div);
        });
    }

    // Update Store Tab
    const navStore = document.getElementById('nav-store');
    if (payload.atBusiness) {
        navStore.style.display = 'flex';
    } else {
        navStore.style.display = 'none';
        if (currentTab === 'store') {
            document.querySelector('.nav-item[data-tab="dashboard"]').click();
        }
    }

    const upgradeList = document.getElementById('upgrade-list');
    upgradeList.innerHTML = '';
    if (payload.upgrades) {
        payload.upgrades.forEach(upg => {
            const div = document.createElement('div');
            div.className = 'stat-card';
            div.innerHTML = `
                <h3>${upg.name}</h3>
                <div class="value">$${upg.price.toLocaleString()}</div>
                <p style="font-size: 12px; color: var(--text-dim); margin-bottom: 15px;">${upg.description}</p>
                <button class="btn btn-primary" onclick="buyUpgrade('${upg.id}')" style="width: 100%;">Purchase</button>
            `;
            upgradeList.appendChild(div);
        });
    }

    const storeItems = document.getElementById('store-items');
    storeItems.innerHTML = '';
    if (payload.storeItems) {
        payload.storeItems.forEach(item => {
            const div = document.createElement('div');
            div.className = 'stat-card';
            div.innerHTML = `
                <h3>${item.label}</h3>
                <div class="value">$${item.price.toLocaleString()}</div>
                <p style="font-size: 12px; color: var(--text-dim); margin-bottom: 15px;">${item.description}</p>
                <button class="btn btn-ghost" onclick="buyItem('${item.name}')" style="width: 100%;">Order</button>
            `;
            storeItems.appendChild(div);
        });
    }
}

// Navigation
document.querySelectorAll('.nav-item[data-tab]').forEach(item => {
    item.addEventListener('click', () => {
        const tab = item.getAttribute('data-tab');
        document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
        item.classList.add('active');

        document.querySelectorAll('main').forEach(m => m.classList.remove('active'));
        document.getElementById(tab).classList.add('active');
        currentTab = tab;
    });
});

function closeUI() {
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
    document.getElementById('app').classList.remove('visible');
}

document.onkeydown = function(evt) {
    if (evt.key === 'Escape') {
        closeUI();
    }
};

// Actions
function kickMember(id) {
    fetch(`https://${GetParentResourceName()}/kickMember`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id })
    });
}

function leaveGroup() {
    fetch(`https://${GetParentResourceName()}/leaveGroup`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

function setGps(id) {
    fetch(`https://${GetParentResourceName()}/setGps`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id })
    });
}

function collectCash(id) {
    fetch(`https://${GetParentResourceName()}/collectCash`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id })
    });
}

function setGpsToBiz(id) {
    fetch(`https://${GetParentResourceName()}/setGpsToBiz`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id })
    });
}

function buyUpgrade(id) {
    fetch(`https://${GetParentResourceName()}/buyUpgrade`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id })
    });
}

function buyItem(name) {
    fetch(`https://${GetParentResourceName()}/buyItem`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name })
    });
}

function showInviteModal() {
    const modal = document.getElementById('modal-container');
    modal.style.display = 'flex';
    modal.innerHTML = `
        <div class="animate-fade" style="background: var(--bg-main); padding: 40px; border-radius: 20px; border: 1px solid var(--glass-border); width: 400px;">
            <h3 style="margin-bottom: 10px;">Invite Associate</h3>
            <p style="color: var(--text-dim); margin-bottom: 20px;">Enter the associate's ID to invite them to your group.</p>
            <input type="number" id="invite-id" placeholder="ID (e.g. 1)" style="width: 100%; padding: 12px; border-radius: 10px; background: rgba(255,255,255,0.05); border: 1px solid var(--glass-border); color: white; margin-bottom: 20px; outline: none;">
            <div style="display: flex; gap: 10px;">
                <button class="btn btn-primary" style="flex: 1;" onclick="sendInvite()">Send Invite</button>
                <button class="btn btn-ghost" onclick="closeModal()">Cancel</button>
            </div>
        </div>
    `;
}

function showCreateGroup() {
    const modal = document.getElementById('modal-container');
    modal.style.display = 'flex';
    modal.innerHTML = `
        <div class="animate-fade" style="background: var(--bg-main); padding: 40px; border-radius: 20px; border: 1px solid var(--glass-border); width: 400px;">
            <h3 style="margin-bottom: 10px;">Create Drug Group</h3>
            <p style="color: var(--text-dim); margin-bottom: 20px;">Choose a name for your criminal organization.</p>
            <input type="text" id="group-name-input" placeholder="Group Name" style="width: 100%; padding: 12px; border-radius: 10px; background: rgba(255,255,255,0.05); border: 1px solid var(--glass-border); color: white; margin-bottom: 20px; outline: none;">
            <div style="display: flex; gap: 10px;">
                <button class="btn btn-primary" style="flex: 1;" onclick="createGroup()">Establish Group</button>
                <button class="btn btn-ghost" onclick="closeModal()">Cancel</button>
            </div>
        </div>
    `;
}

function closeModal() {
    document.getElementById('modal-container').style.display = 'none';
}

function sendInvite() {
    const id = document.getElementById('invite-id').value;
    if (!id) return;
    fetch(`https://${GetParentResourceName()}/sendInvite`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id })
    });
    closeModal();
}

function createGroup() {
    const name = document.getElementById('group-name-input').value;
    if (!name) return;
    fetch(`https://${GetParentResourceName()}/createGroup`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name })
    });
    closeModal();
}
