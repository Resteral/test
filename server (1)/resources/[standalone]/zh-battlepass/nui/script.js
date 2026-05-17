const tiers = [
    { level: 1, name: '$5,000 Cash', type: 'currency', icon: 'fas fa-money-bill-wave', track: 'free' },
    { level: 2, name: 'Tactical Balaclava', type: 'clothing', icon: 'fas fa-mask', track: 'free' },
    { level: 3, name: 'Stim Pills (2x)', type: 'item', icon: 'fas fa-pills', track: 'elite' },
    { level: 4, name: '5x Security USB', type: 'item', icon: 'fas fa-microchip', track: 'free' },
    { level: 5, name: 'Suppressed Pistol', type: 'weapon', icon: 'fas fa-gun', track: 'elite' },
    { level: 6, name: '$15,000 Cash', type: 'currency', icon: 'fas fa-money-bill-trend-up', track: 'free' },
    { level: 7, name: 'Armored Vest', type: 'gear', icon: 'fas fa-shield-halved', track: 'free' },
    { level: 8, name: 'Elite USB Mk.II', type: 'item', icon: 'fas fa-usb', track: 'elite' },
    { level: 9, name: '10x Ransom Credits', type: 'crypto', icon: 'fab fa-bitcoin', track: 'free' },
    { level: 10, name: 'Syndicate USB Mk.III', type: 'item', icon: 'fas fa-circle-nodes', track: 'elite' },
    { level: 11, name: '5x Lockpicks', type: 'item', icon: 'fas fa-screwdriver-wrench', track: 'free' },
    { level: 12, name: '$50,000 Bonus', type: 'currency', icon: 'fas fa-vault', track: 'elite' }
];

let playerLevel = 0;
let playerXP = 0;
let isElite = false;
let claimed = {};

window.addEventListener('message', (event) => {
    const data = event.data;
    if (data.action === 'openBP') {
        playerLevel = data.level;
        playerXP = data.xp;
        isElite = data.isElite;
        claimed = data.claimed || {};
        renderTiers();
        updateStats();
        document.getElementById('bp-app').style.display = 'flex';
    }
});

function renderTiers() {
    const container = document.getElementById('tiers-list');
    container.innerHTML = '';

    tiers.forEach(tier => {
        const isLocked = tier.level > playerLevel;
        const isPremiumLocked = tier.track === 'elite' && !isElite;
        const isClaimed = claimed[tier.level] || claimed[String(tier.level)];
        
        const card = document.createElement('div');
        let cardClass = 'tier-card';
        if (isClaimed) cardClass += ' claimed';
        else if (isLocked || isPremiumLocked) cardClass += ' locked';
        else cardClass += ' claimable';
        
        card.className = cardClass;
        
        let actionHTML = '';
        if (isClaimed) {
            actionHTML = `<div class="claim-badge claimed"><i class="fas fa-check-circle"></i> CLAIMED</div>`;
        } else if (isLocked) {
            actionHTML = `<div class="claim-badge locked"><i class="fas fa-lock"></i> LOCKED</div>`;
        } else if (isPremiumLocked) {
            actionHTML = `<div class="claim-badge premium-locked"><i class="fas fa-crown"></i> ELITE ONLY</div>`;
        } else {
            actionHTML = `<button class="claim-btn" onclick="claimReward(${tier.level}, this)">CLAIM REWARD</button>`;
        }
        
        card.innerHTML = `
            <div class="tier-number">${tier.level}</div>
            <div class="reward-icon"><i class="${tier.icon}"></i></div>
            <div class="reward-name">${tier.name}</div>
            <div class="reward-type">${tier.type}</div>
            <div class="track-label ${tier.track}">${tier.track.toUpperCase()}</div>
            ${actionHTML}
        `;
        
        container.appendChild(card);
    });
}

function claimReward(level, btn) {
    btn.disabled = true;
    btn.innerText = "CLAIMING...";
    
    fetch(`https://${window.GetParentResourceName()}/claimReward`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ level: level })
    })
    .then(resp => resp.json())
    .then(data => {
        if (data.success) {
            claimed[level] = true;
            renderTiers();
        } else {
            btn.disabled = false;
            btn.innerText = "CLAIM REWARD";
        }
    })
    .catch(() => {
        btn.disabled = false;
        btn.innerText = "CLAIM REWARD";
    });
}

function updateStats() {
    document.getElementById('current-level').innerText = playerLevel;
    document.getElementById('current-xp').innerText = `${playerXP} / 1000`;
    document.getElementById('xp-fill').style.width = `${(playerXP / 1000) * 100}%`;
}

function closeBP() {
    document.getElementById('bp-app').style.display = 'none';
    fetch(`https://${window.GetParentResourceName()}/close`, { method: 'POST' });
}

document.onkeyup = function(data) {
    if (data.which == 27) closeBP();
};
