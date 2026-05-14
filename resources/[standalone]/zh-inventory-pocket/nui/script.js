window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === 'openInventory') {
        document.getElementById('inventory-app').style.display = 'flex';
        renderInventory(data.items, data.maxSlots, data.weight, data.maxWeight);
        updateVitals(data.vitals);
        updateWallet(data.money);
        updateRadar(data.location);
        
        if (data.playerName) document.getElementById('player-name').innerText = data.playerName.toUpperCase();
        if (data.playerID) document.getElementById('player-id').innerText = `ID: ${data.playerID}`;
    } else if (data.action === 'close') {
        document.getElementById('inventory-app').style.display = 'none';
    }
});

function updateVitals(vitals) {
    if (!vitals) return;
    document.getElementById('status-health').style.width = vitals.health + '%';
    document.getElementById('val-health').innerText = Math.round(vitals.health) + '%';
    
    document.getElementById('status-armor').style.width = vitals.armor + '%';
    document.getElementById('val-armor').innerText = Math.round(vitals.armor) + '%';
    
    document.getElementById('status-hunger').style.width = vitals.hunger + '%';
    document.getElementById('val-hunger').innerText = Math.round(vitals.hunger) + '%';
    
    document.getElementById('status-thirst').style.width = vitals.thirst + '%';
    document.getElementById('val-thirst').innerText = Math.round(vitals.thirst) + '%';
}

function updateWallet(money) {
    if (!money) return;
    document.getElementById('wallet-cash').innerText = `$${money.cash.toLocaleString()}`;
    document.getElementById('wallet-crypto').innerText = `${(money.crypto || 0).toFixed(1)} RC`;
}

function updateRadar(loc) {
    if (!loc) return;
    document.getElementById('radar-pos').innerText = `${loc.x.toFixed(1)}, ${loc.y.toFixed(1)}`;
    document.getElementById('radar-zone').innerText = (loc.zone || 'UNKNOWN_SECTOR').toUpperCase();
    
    // Map Movement Logic
    const map = document.getElementById('gps-map');
    if (map) {
        // Map is 2000x2000 in GTA coordinates roughly. 800% background size.
        // We calculate percentage based on GTA map bounds
        const mapX = 50 + (loc.x / 100); 
        const mapY = 50 - (loc.y / 100);
        map.style.backgroundPosition = `${mapX}% ${mapY}%`;
    }

    const dot = document.querySelector('.minimap-player-dot');
    if (dot) {
        dot.style.boxShadow = `0 0 ${10 + Math.random() * 5}px var(--accent)`;
    }
}

let selectedItem = null;
let backpackOpen = false;

document.getElementById('backpack-toggle').onclick = () => {
    backpackOpen = !backpackOpen;
    const grid = document.getElementById('backpack-grid');
    grid.style.display = backpackOpen ? 'block' : 'none';
    document.getElementById('backpack-toggle').querySelector('span').innerText = backpackOpen ? 'CLOSE_BACKPACK' : 'OPEN_BACKPACK';
};

function renderInventory(items, maxSlots, currentWeight, maxWeight) {
    document.getElementById('pocket-slots').innerHTML = '';
    document.getElementById('backpack-slots').innerHTML = '';
    
    // Reset equip slots
    document.querySelectorAll('.equip-item').forEach(slot => {
        const type = slot.getAttribute('data-type');
        slot.innerHTML = `<div class="slot-bg">${type.toUpperCase()}</div>`;
        slot.classList.remove('has-item');
    });

    // Weight
    document.getElementById('current-weight').innerText = (currentWeight / 1000).toFixed(1);
    document.getElementById('max-weight').innerText = (maxWeight / 1000).toFixed(1);
    document.getElementById('weight-fill').style.width = `${(currentWeight / maxWeight) * 100}%`;

    const itemMap = {};
    items.forEach(item => { itemMap[item.slot] = item; });

    // Render Pockets (1-10)
    for (let i = 1; i <= 10; i++) {
        createSlot(i, itemMap[i], 'pocket-slots');
    }

    // Render Equipment (Mapping specific metadata or names to slots)
    items.forEach(item => {
        const type = getEquipType(item);
        if (type) {
            const slot = document.querySelector(`.equip-item[data-type="${type}"]`);
            if (slot && !slot.classList.contains('has-item')) {
                populateEquipSlot(slot, item);
            }
        }
    });

    // Render Backpack (11-25)
    const hasBackpack = items.some(item => item.name === 'backpack') || maxSlots > 10;
    const bpBtn = document.getElementById('backpack-toggle');
    
    if (hasBackpack) {
        bpBtn.style.display = 'flex';
        bpBtn.style.opacity = '1';
        bpBtn.style.pointerEvents = 'auto';
        const slotsToRender = Math.max(25, maxSlots);
        for (let i = 11; i <= slotsToRender; i++) {
            createSlot(i, itemMap[i], 'backpack-slots');
        }
    } else {
        bpBtn.style.display = 'none';
        document.getElementById('backpack-grid').style.display = 'none';
        backpackOpen = false;
    }

    // Weapon Stats logic
    const waistWeapon = items.find(item => item.slot === 26 || (getEquipType(item) === 'waist'));
    updateWeaponStats(waistWeapon);
}

function getEquipType(item) {
    const name = item.name.toLowerCase();
    if (name.includes('hat') || name.includes('helmet') || name.includes('cap')) return 'hat';
    if (name.includes('mask') || name.includes('balaclava')) return 'mask';
    if (name.includes('shirt') || name.includes('jacket') || name.includes('top')) return 'top';
    if (name.includes('pants') || name.includes('trousers') || name.includes('jeans')) return 'pants';
    if (name.includes('shoes') || name.includes('boots') || name.includes('sneakers')) return 'shoes';
    if (name.includes('chain') || name.includes('necklace')) return 'chain';
    if (name.includes('weapon_') || item.type == 'weapon') return 'waist';
    if (name.includes('backpack') || name.includes('bag')) return null; // Backpack is a separate grid trigger
    if (name.includes('sling') || name.includes('holster')) return 'holster';
    if (item.slot === 41) return 'lhand';
    if (item.slot === 42) return 'rhand';
    return null;
}

function updateWeaponStats(weapon) {
    const overlay = document.querySelector('.no-weapon-overlay');
    if (!weapon || !weapon.name.includes('weapon_')) {
        overlay.style.opacity = '1';
        return;
    }
    
    overlay.style.opacity = '0';
    
    // Mock stats based on weapon name hash or simple mapping
    const stats = {
        damage: 60 + Math.random() * 30,
        rate: 40 + Math.random() * 50,
        accuracy: 70 + Math.random() * 20
    };

    document.getElementById('stat-damage').style.width = stats.damage + '%';
    document.getElementById('stat-rate').style.width = stats.rate + '%';
    document.getElementById('stat-accuracy').style.width = stats.accuracy + '%';
}

function populateEquipSlot(slot, item) {
    slot.classList.add('has-item');
    slot.innerHTML = `
        <img src="nui://ox_inventory/web/images/${item.name}.png" class="item-img" onerror="this.src='nui://ox_inventory/web/images/default.png'">
    `;
    slot.onclick = () => selectItem(item);
}

function createSlot(slotNum, item, containerId) {
    const container = document.getElementById(containerId);
    if (!container) return;
    
    const div = document.createElement('div');
    div.className = 'inventory-slot' + (item ? ' has-item' : '');
    div.setAttribute('data-slot', slotNum);
    div.draggable = !!item;
    
    if (item) {
        div.innerHTML = `
            <img src="nui://ox_inventory/web/images/${item.name}.png" class="item-img" onerror="this.src='nui://ox_inventory/web/images/default.png'">
            <div class="item-count">${item.count}</div>
        `;
        div.onclick = () => selectItem(item);
        
        div.ondragstart = (e) => {
            e.dataTransfer.setData('fromSlot', slotNum);
            div.classList.add('dragging');
        };
        
        div.ondragend = () => {
            div.classList.remove('dragging');
        };
    } else {
        div.innerHTML = `<div class="slot-bg">${slotNum}</div>`;
    }

    div.ondragover = (e) => {
        e.preventDefault();
        div.classList.add('drag-over');
    };

    div.ondragleave = () => {
        div.classList.remove('drag-over');
    };

    div.ondrop = (e) => {
        e.preventDefault();
        div.classList.remove('drag-over');
        const fromSlot = e.dataTransfer.getData('fromSlot');
        const toSlot = slotNum;

        if (fromSlot && fromSlot != toSlot) {
            fetch(`https://${GetParentResourceName()}/moveItem`, {
                method: 'POST',
                body: JSON.stringify({ from: parseInt(fromSlot), to: parseInt(toSlot) })
            });
        }
    };

    container.appendChild(div);
}

function selectItem(item) {
    selectedItem = item;
    const info = document.getElementById('item-info');
    if (!info) return;
    
    info.innerHTML = `
        <h3>${item.label.toUpperCase()}</h3>
        <p>${item.description || 'TECHNICAL_DATA_UNAVAILABLE'}</p>
        <div class="intel-meta">
            <span>MASS</span>
            <span>${(item.weight / 1000).toFixed(2)} KG</span>
        </div>
    `;
}

// Action Handlers
document.querySelector('.btn-use').onclick = () => {
    if (selectedItem) fetch(`https://${GetParentResourceName()}/useItem`, { method: 'POST', body: JSON.stringify({ slot: selectedItem.slot }) });
};

document.querySelector('.btn-give').onclick = () => {
    if (selectedItem) fetch(`https://${GetParentResourceName()}/giveItem`, { method: 'POST', body: JSON.stringify({ slot: selectedItem.slot }) });
};

document.querySelector('.btn-drop').onclick = () => {
    if (selectedItem) {
        fetch(`https://${GetParentResourceName()}/dropItem`, { method: 'POST', body: JSON.stringify({ slot: selectedItem.slot }) });
        selectedItem = null;
        document.getElementById('item-info').innerHTML = '<p style="opacity: 0.5;">SELECT_ASSET_FOR_INTEL</p>';
    }
};

document.onkeydown = function(data) {
    if (data.which == 27 || data.which == 9) { // Esc or Tab
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
        document.getElementById('inventory-app').style.display = 'none';
    }
};
