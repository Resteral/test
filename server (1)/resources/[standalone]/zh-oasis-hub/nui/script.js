let activePayload = null;

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'openHub') {
        document.getElementById('oasis-app').style.display = 'flex';
        updateStats(data.payload);
    }
});

function showTab(tabId) {
    // Switch Navigation
    document.querySelectorAll('.nav-item').forEach(item => {
        item.classList.remove('active');
        if (item.innerText.toLowerCase().includes(tabId)) {
            item.classList.add('active');
        }
    });

    // Switch Content
    document.querySelectorAll('.tab-content').forEach(tab => {
        tab.classList.remove('active');
    });
    
    const tabEl = document.getElementById(`tab-${tabId}`);
    if (tabEl) {
        tabEl.classList.add('active');
    }
}

function updateStats(payload) {
    if (!payload) return;
    activePayload = payload;

    document.getElementById('player-name').innerText = payload.name.toUpperCase();
    document.getElementById('player-rep').innerText = payload.rep.toLocaleString();
    document.getElementById('stat-money').innerText = `$${payload.money.toLocaleString()}`;
    document.getElementById('stat-turfs').innerText = payload.turfs;

    // Battlepass Update
    if (payload.level) {
        document.getElementById('bp-lvl').innerText = payload.level;
        document.getElementById('bp-xp').innerText = `${payload.rep} / 1000 XP`;
        document.getElementById('bp-bar').style.width = `${(payload.rep / 1000) * 100}%`;

        // Rewards Rendering
        const rewardContainer = document.querySelector('.bp-rewards');
        const rewards = [
            { lvl: 1, label: 'Starter Scrap', icon: 'fa-box' },
            { lvl: 5, label: '$5,000 Cash', icon: 'fa-money-bill-wave' },
            { lvl: 10, label: 'Lockpick Set', icon: 'fa-tools' },
            { lvl: 14, label: 'Elite Skimmer', icon: 'fa-microchip' },
            { lvl: 20, label: 'Golden Asset', icon: 'fa-gem' }
        ];

        if (rewardContainer) {
            rewardContainer.innerHTML = rewards.map(r => {
                let status = 'locked';
                if (payload.level >= r.lvl) status = 'unlocked';
                if (payload.claimed && payload.claimed[r.lvl.toString()]) status = 'claimed';

                return `
                    <div class="reward-item ${status}" onclick="claimReward(${r.lvl}, '${status}')">
                        <div class="lvl">${r.lvl}</div>
                        <div class="reward-icon"><i class="fas ${r.icon}"></i></div>
                        <span>${r.label}</span>
                        ${status === 'unlocked' ? '<div class="claim-badge">CLAIM</div>' : ''}
                    </div>
                `;
            }).join('');
        }
    }

    // Turfs Rendering
    const turfContainer = document.getElementById('turf-container');
    if (turfContainer && payload.turfList) {
        turfContainer.innerHTML = payload.turfList.map(t => `
            <div class="card">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px;">
                    <span class="tag">ACTIVE_ZONE</span>
                    <span style="font-size: 10px; color: var(--text-dim);">${t.id}</span>
                </div>
                <h3 style="color: white; font-size: 18px; margin-bottom: 5px;">${t.label}</h3>
                <div class="stat-num" style="font-size: 24px;">$${t.revenue.toLocaleString()}</div>
                <p style="font-size: 11px; margin-top: 10px; color: var(--text-dim);">Current yield from localized operations.</p>
            </div>
        `).join('');
    }
}

function claimReward(level, status) {
    if (status === 'unlocked') {
        fetch(`https://${GetParentResourceName()}/claimReward`, {
            method: 'POST',
            body: JSON.stringify({ level: level })
        });
    }
}

document.onkeyup = (e) => {
    if (e.key === "Escape") {
        document.getElementById('oasis-app').style.display = 'none';
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
    }
};
