const tiers = [
    { level: 1, name: '$5,000 Cash', type: 'currency', icon: 'fas fa-money-bill-wave', track: 'free' },
    { level: 2, name: 'Tactical Balaclava', type: 'clothing', icon: 'fas fa-mask', track: 'free' },
    { level: 3, name: 'Double XP (1h)', type: 'booster', icon: 'fas fa-bolt', track: 'elite' },
    { level: 4, name: '5x Security USB', type: 'item', icon: 'fas fa-microchip', track: 'free' },
    { level: 5, name: 'Suppressed Pistol', type: 'weapon', icon: 'fas fa-gun', track: 'elite' },
    { level: 6, name: '$15,000 Cash', type: 'currency', icon: 'fas fa-money-bill-trend-up', track: 'free' },
    { level: 7, name: 'Armored Vest', type: 'gear', icon: 'fas fa-shield-halved', track: 'free' },
    { level: 8, name: 'Elite Keycard', type: 'access', icon: 'fas fa-id-card', track: 'elite' },
    { level: 9, name: '10x Bitcoin', type: 'crypto', icon: 'fab fa-bitcoin', track: 'free' },
    { level: 10, name: 'S-Tier Contract', type: 'mission', icon: 'fas fa-file-contract', track: 'elite' },
    { level: 11, name: 'Heavy Drill', type: 'item', icon: 'fas fa-screwdriver-wrench', track: 'free' },
    { level: 12, name: '$50,000 Bonus', type: 'currency', icon: 'fas fa-vault', track: 'elite' }
];

let playerLevel = 0;
let playerXP = 0;
let isElite = false;

window.addEventListener('message', (event) => {
    const data = event.data;
    if (data.action === 'openBP') {
        playerLevel = data.level;
        playerXP = data.xp;
        isElite = data.isElite;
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
        
        const card = document.createElement('div');
        card.className = `tier-card ${isLocked || isPremiumLocked ? 'locked' : ''}`;
        
        card.innerHTML = `
            <div class="tier-number">${tier.level}</div>
            <div class="reward-icon"><i class="${tier.icon}"></i></div>
            <div class="reward-name">${tier.name}</div>
            <div class="reward-type">${tier.type}</div>
            <div class="track-label ${tier.track}">${tier.track.toUpperCase()}</div>
        `;
        
        container.appendChild(card);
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
