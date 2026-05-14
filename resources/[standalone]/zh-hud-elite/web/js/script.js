let currentSettings = {
    mode: 'linear', -- 'linear' or 'circular'
    position: 'bottom-left', -- 'bottom-left', 'bottom-right'
    opacity: 0.9
};

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'update') {
        updateStats(data.stats);
    } else if (data.action === 'updateBuffs') {
        updateBuffs(data.buffs);
    } else if (data.action === 'customize') {
        applySettings(data.settings);
    }
});

function updateBuffs(buffs) {
    const grid = document.getElementById('buff-grid');
    grid.innerHTML = '';
    
    buffs.forEach(buff => {
        const el = document.createElement('div');
        el.className = `buff-icon ${buff.type}`;
        el.innerHTML = `<i class="fas fa-${buff.icon}"></i>`;
        grid.appendChild(el);
    });
}

function updateStats(stats) {
    -- Linear Update
    if (stats.health > 100) {
        document.getElementById('hp-bar').style.width = '100%';
        document.getElementById('hp-extra-bar').style.width = (stats.health - 100) + '%';
        document.getElementById('hp-upgrade-label').classList.remove('hidden');
    } else {
        document.getElementById('hp-bar').style.width = stats.health + '%';
        document.getElementById('hp-extra-bar').style.width = '0%';
        document.getElementById('hp-upgrade-label').classList.add('hidden');
    }

    document.getElementById('armour-bar').style.width = stats.armor + '%';
    document.getElementById('stamina-bar').style.width = stats.stamina + '%';
    document.getElementById('ammo-bar').style.width = stats.ammoPercent + '%';
    document.getElementById('ammo-text').innerText = `${stats.ammo} / ${stats.maxAmmo}`;

    -- Circular Update (SVG stroke-dashoffset)
    const circumference = 283;
    setCircle(document.getElementById('hp-circle'), stats.health, circumference);
    setCircle(document.getElementById('armour-circle'), stats.armor, circumference);
    setCircle(document.getElementById('stamina-circle'), stats.stamina, circumference);
    setCircle(document.getElementById('ammo-circle'), stats.ammoPercent, circumference);
}

function setCircle(el, percent, circumference) {
    const offset = circumference - (percent / 100) * circumference;
    el.style.strokeDashoffset = offset;
}

function applySettings(settings) {
    currentSettings = { ...currentSettings, ...settings };
    
    -- Mode Toggle
    const linear = document.getElementById('linear-hud');
    const circular = document.getElementById('circular-hud');
    
    if (currentSettings.mode === 'linear') {
        linear.classList.remove('hidden');
        circular.classList.add('hidden');
    } else {
        linear.classList.add('hidden');
        circular.classList.remove('hidden');
    }

    -- Position Apply
    linear.className = 'hud-mode ' + currentSettings.position;
    
    -- Opacity Apply
    document.body.style.opacity = currentSettings.opacity;
}
