// ============================================
// PROGRESSION / STATS UI
// Skill cards, XP bars, level display
// ============================================

const skillConfig = {
    crafting:     { label: 'Crafting',       icon: '\u{1F528}', color: '#f59e0b', bonus: 'Yield +{v}%' },
    cooking:      { label: 'Cooking',        icon: '\u{1F9EA}', color: '#a855f7', bonus: 'Speed +{v}%' },
    hacking:      { label: 'Hacking',        icon: '\u{1F4BB}', color: '#06b6d4', bonus: 'Window +{v}ms' },
    graverobbing: { label: 'Grave Robbing',  icon: '\u{1F480}', color: '#6b7280', bonus: 'Luck +{v}%' },
    combat:       { label: 'Combat',         icon: '\u2694\uFE0F', color: '#ef4444', bonus: 'Damage +{v}%' },
    stealth:      { label: 'Stealth',        icon: '\u{1F441}\uFE0F', color: '#22c55e', bonus: 'Detection -{v}%' },
};

const bonusPerLevel = {
    crafting: 2,
    cooking: 1,
    hacking: 5,
    graverobbing: 1,
    combat: 1,
    stealth: 1,
};

const XP_PER_LEVEL = 100;
const MAX_LEVEL = 50;

let currentStats = null;

// ============================================
// SYNC STATS FROM SERVER
// ============================================
window.syncStats = function(stats) {
    currentStats = stats;
    renderSkills();
    renderGear();
};

// ============================================
// RENDER SKILL CARDS
// ============================================
function renderSkills() {
    const grid = document.getElementById('skills-grid');
    if (!grid || !currentStats) return;

    grid.innerHTML = '';

    // Total XP
    const totalEl = document.getElementById('stats-total-xp');
    if (totalEl) totalEl.textContent = (currentStats.totalXP || 0).toLocaleString() + ' Total XP';

    const skills = currentStats.skills || {};

    for (const [key, cfg] of Object.entries(skillConfig)) {
        const skill = skills[key] || { xp: 0, level: 1 };
        const level = Math.min(skill.level || 1, MAX_LEVEL);
        const xp = skill.xp || 0;

        const currentLevelXP = (level - 1) * XP_PER_LEVEL;
        const nextLevelXP = level * XP_PER_LEVEL;
        const progressXP = xp - currentLevelXP;
        const neededXP = XP_PER_LEVEL;
        const pct = level >= MAX_LEVEL ? 100 : Math.min((progressXP / neededXP) * 100, 100);

        const bonusTotal = (level - 1) * bonusPerLevel[key];
        const bonusText = cfg.bonus.replace('{v}', bonusTotal);

        const card = document.createElement('div');
        card.className = 'skill-card';
        card.innerHTML = `
            <div class="skill-top">
                <div class="skill-name-row">
                    <span class="skill-icon">${cfg.icon}</span>
                    <span class="skill-name">${cfg.label}</span>
                </div>
                <span class="skill-level" style="color:${cfg.color}">LVL ${level}</span>
            </div>
            <div class="skill-xp-bar">
                <div class="skill-xp-fill" style="width:${pct}%;background:${cfg.color}"></div>
            </div>
            <div class="skill-xp-text">
                <span>${level >= MAX_LEVEL ? 'MAX' : progressXP + ' / ' + neededXP + ' XP'}</span>
                <span>${xp.toLocaleString()} total</span>
            </div>
            ${bonusTotal > 0 ? `<div class="skill-bonus">${cfg.label}: <span class="skill-bonus-value">${bonusText}</span></div>` : ''}
        `;

        grid.appendChild(card);
    }
}

// ============================================
// RENDER GEAR SLOTS
// ============================================
function renderGear() {
    if (!currentStats) return;
    const equipped = currentStats.equipped || {};
    const slots = ['head', 'body', 'hands', 'feet'];
    const bonusList = document.getElementById('bonuses-list');
    let bonuses = [];

    slots.forEach(slot => {
        const el = document.getElementById('gear-' + slot);
        const slotDiv = el ? el.closest('.gear-slot') : null;
        const itemName = equipped[slot];

        if (el) {
            if (itemName) {
                const label = itemName.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
                el.textContent = label;
                if (slotDiv) slotDiv.classList.add('equipped');
            } else {
                el.textContent = 'Empty';
                if (slotDiv) slotDiv.classList.remove('equipped');
            }
        }
    });

    // Build bonuses list from known item properties
    const itemBonuses = {
        'ski_mask':          [{ name: 'Witness Reduction', value: '-50%', negative: false }],
        'bandana':           [{ name: 'Identity Conceal', value: 'Slight', negative: false }],
        'tactical_helmet':   [{ name: 'Headshot Reduction', value: '+20%', negative: false }],
        'hoodie':            [{ name: 'NPC Detection', value: '-15%', negative: false }],
        'kevlar_vest':       [{ name: 'Body Armor', value: '50 HP', negative: false }],
        'heavy_armor':       [{ name: 'Body Armor', value: '100 HP', negative: false },
                              { name: 'Move Speed', value: '-10%', negative: true }],
        'latex_gloves':      [{ name: 'Fingerprints', value: 'None', negative: false }],
        'sales_gloves':      [{ name: 'Sell Price', value: '+15%', negative: false }],
        'hacking_gloves':    [{ name: 'Hack Window', value: '+25%', negative: false }],
        'graverobbing_gloves':[{ name: 'Grave Luck', value: '+30%', negative: false }],
        'black_market_gloves':[{ name: 'Sell Price', value: '+25%', negative: false },
                               { name: 'Process Speed', value: '+30%', negative: false }],
        'ghost_gloves':      [{ name: 'Police Alerts', value: 'None', negative: false },
                              { name: 'Grave Luck', value: '+20%', negative: false }],
        'running_shoes':     [{ name: 'Sprint Speed', value: '+10%', negative: false }],
        'tactical_boots':    [{ name: 'Sprint Speed', value: '+5%', negative: false },
                              { name: 'Footstep Noise', value: '-10%', negative: false }],
    };

    slots.forEach(slot => {
        const itemName = equipped[slot];
        if (itemName && itemBonuses[itemName]) {
            bonuses = bonuses.concat(itemBonuses[itemName]);
        }
    });

    if (bonusList) {
        if (bonuses.length === 0) {
            bonusList.innerHTML = '<span class="no-bonuses">No gear equipped</span>';
        } else {
            bonusList.innerHTML = bonuses.map(b => `
                <div class="bonus-row">
                    <span class="bonus-name">${b.name}</span>
                    <span class="bonus-value ${b.negative ? 'negative' : ''}">${b.value}</span>
                </div>
            `).join('');
        }
    }

    // Unequip on click
    document.querySelectorAll('.gear-slot').forEach(slotEl => {
        slotEl.onclick = () => {
            const slot = slotEl.dataset.slot;
            if (equipped[slot]) {
                nuiPost('unequip', { slot: slot });
            }
        };
    });
}

// ============================================
// LEVEL UP TOAST
// ============================================
window.showLevelUp = function(skill, level, label) {
    const toast = document.getElementById('levelup-toast');
    const labelEl = document.getElementById('levelup-label');
    const detailEl = document.getElementById('levelup-detail');

    if (!toast) return;

    labelEl.textContent = 'LEVEL UP!';
    detailEl.textContent = label + ' Level ' + level;
    toast.classList.remove('hidden');

    setTimeout(() => {
        toast.classList.add('hidden');
    }, 4000);
};
