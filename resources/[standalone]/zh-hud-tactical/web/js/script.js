const elements = {
    container: document.getElementById('hud-container'),
    health: document.getElementById('health-progress'),
    armor: document.getElementById('armor-progress'),
    ammo: document.getElementById('ammo-progress'),
    stamina: document.getElementById('stamina-progress'),
    clipText: document.getElementById('clip'),
    totalText: document.getElementById('total')
};

// Initialize Dash Arrays
const arcLength = 62.83; // Approx 1/4 of circle circumference for r=40
[elements.health, elements.armor, elements.ammo, elements.stamina].forEach(el => {
    el.style.strokeDasharray = arcLength;
    el.style.strokeDashoffset = arcLength;
});

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.type === 'updateHUD') {
        updateBar(elements.health, data.health);
        updateBar(elements.armor, data.armor);
        updateBar(elements.stamina, data.stamina);
        
        if (data.inWeapon) {
            updateBar(elements.ammo, (data.ammo / data.maxAmmo) * 100);
            elements.clipText.innerText = data.ammo.toString().padStart(2, '0');
            elements.totalText.innerText = data.totalAmmo.toString().padStart(2, '0');
            document.getElementById('ammo-text').style.opacity = 1;
        } else {
            updateBar(elements.ammo, 0);
            document.getElementById('ammo-text').style.opacity = 0;
        }

        if (data.visible) elements.container.classList.add('visible');
        
        if (data.isAiming) {
            elements.container.classList.add('aiming');
        } else {
            elements.container.classList.remove('aiming');
        }
    }

    if (data.type === 'setFiring') {
        if (data.active) elements.container.classList.add('firing');
        else elements.container.classList.remove('firing');
    }

    if (data.type === 'toggleSettings') {
        toggleSettings();
    }
});

function updateBar(element, percentage) {
    const offset = arcLength - (percentage / 100) * arcLength;
    element.style.strokeDashoffset = offset;
}

function toggleSettings() {
    const menu = document.getElementById('settings-menu');
    const isActive = menu.classList.toggle('active');
    
    if (!isActive) {
        fetch(`https://${window.GetParentResourceName()}/closeSettings`, { method: 'POST' });
    }
}

function updateSettings() {
    const isShooter = document.getElementById('toggle-shooter').checked;
    const scale = document.getElementById('ui-scale').value;

    if (isShooter) document.body.classList.add('shooter-mode');
    else document.body.classList.remove('shooter-mode');

    elements.container.style.transform = `translate(-50%, -50%) scale(${scale})`;
    
    // Save to local storage
    localStorage.setItem('zh_hud_shooter', isShooter);
    localStorage.setItem('zh_hud_scale', scale);
}

// Load Settings
window.onload = () => {
    const isShooter = localStorage.getItem('zh_hud_shooter') === 'true';
    const scale = localStorage.getItem('zh_hud_scale') || 1.0;
    
    document.getElementById('toggle-shooter').checked = isShooter;
    document.getElementById('ui-scale').value = scale;
    updateSettings();
};
