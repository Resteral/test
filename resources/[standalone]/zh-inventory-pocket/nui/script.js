window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === 'openInventory') {
        document.getElementById('inventory-app').style.display = 'flex';
        renderInventory(data.items, data.maxSlots, data.weight, data.maxWeight);
        updateVitals(data.vitals);
    } else if (data.action === 'close') {
        document.getElementById('inventory-app').style.display = 'none';
    }
});

function updateVitals(vitals) {
    if (!vitals) return;
    document.getElementById('stat-health').style.width = vitals.health + '%';
    document.getElementById('stat-armor').style.width = vitals.armor + '%';
    document.getElementById('stat-hunger').style.width = vitals.hunger + '%';
    document.getElementById('stat-thirst').style.width = vitals.thirst + '%';

    // Advanced Stats
    document.getElementById('stat-strength').innerText = (vitals.strength || 10.0).toFixed(1);
    document.getElementById('stat-stamina').innerText = (vitals.stamina || 25.0).toFixed(1);
    document.getElementById('stat-luck').innerText = (vitals.luck || 5.0).toFixed(1);
    document.getElementById('stat-metabolism').innerText = vitals.boostActive ? 'BOOSTED' : 'NORMAL';
}

let selectedItem = null;

function renderInventory(items, maxSlots, currentWeight, maxWeight) {
    // Clear slots
    document.getElementById('pocket-slots').innerHTML = '';
    document.getElementById('backpack-slots').innerHTML = '';
    
    // Weight
    document.getElementById('current-weight').innerText = (currentWeight / 1000).toFixed(1);
    document.getElementById('max-weight').innerText = (maxWeight / 1000).toFixed(1);
    document.getElementById('weight-fill').style.width = `${(currentWeight / maxWeight) * 100}%`;

    // Map items to slots
    const itemMap = {};
    items.forEach(item => {
        itemMap[item.slot] = item;
    });

    // Render Pockets (1-5 by default, up to maxSlots)
    for (let i = 1; i <= Math.min(5, maxSlots); i++) {
        createSlot(i, itemMap[i], 'pocket-slots');
    }

    // Render Waist (6-7)
    [6, 7].forEach(s => {
        updateSpecificSlot(s, itemMap[s]);
    });

    // Render Backpack (8-22)
    const hasBackpack = maxSlots >= 15;
    const bpSection = document.getElementById('backpack-section');
    if (hasBackpack) {
        bpSection.style.opacity = '1';
        bpSection.style.pointerEvents = 'auto';
        for (let i = 8; i <= maxSlots; i++) {
            createSlot(i, itemMap[i], 'backpack-slots');
        }
    } else {
        bpSection.style.opacity = '0.2';
        bpSection.style.pointerEvents = 'none';
    }

    // Render Hands (1-2 - Note: These usually overlap with pockets in ox_inventory but we'll show them as mirrors)
    [1, 2].forEach(s => {
        updateSpecificSlot(s, itemMap[s], 'hand');
    });
}

function createSlot(slotNum, item, containerId) {
    const container = document.getElementById(containerId);
    const div = document.createElement('div');
    div.className = 'inventory-slot' + (item ? ' has-item' : '');
    div.setAttribute('data-slot', slotNum);
    
    if (item) {
        const tier = getItemTier(item);
        div.classList.add(tier);
        div.innerHTML = `
            <img src="nui://ox_inventory/web/images/${item.name}.png" class="item-img">
            <div class="item-count">${item.count}</div>
        `;
        div.onclick = () => selectItem(item);
    } else {
        div.innerHTML = `<div class="slot-bg">${slotNum}</div>`;
    }
    
    container.appendChild(div);
}

function updateSpecificSlot(slotNum, item, type = 'waist') {
    const slot = document.querySelector(`.inventory-slot.${type}[data-slot="${slotNum}"]`);
    if (!slot) return;
    
    if (item) {
        const tier = getItemTier(item);
        slot.classList.add(tier);
        slot.innerHTML = `
            <img src="nui://ox_inventory/web/images/${item.name}.png" class="item-img">
            <div class="item-count">${item.count}</div>
        `;
        slot.onclick = () => selectItem(item);
    } else {
        slot.innerHTML = `<div class="slot-bg">${slotNum}</div>`;
    }
}

function getItemTier(item) {
    if (!item) return '';
    const name = item.name;
    // Elite Tier
    if (name.includes('black_site') || name.includes('executive') || name.includes('pure_gold') || name.includes('elixir')) return 'tier-elite';
    // Rare Tier (Ransom Signature)
    if (name.includes('tactical') || name.includes('military') || name.includes('kevlar') || name.includes('black_money')) return 'tier-rare';
    // Uncommon Tier
    if (name.includes('mining') || name.includes('mystic') || name.includes('bitcoin') || name.includes('dirty_money')) return 'tier-uncommon';
    // Common
    return 'tier-common';
}

function selectItem(item) {
    selectedItem = item;
    const info = document.getElementById('item-info');
    const tier = getItemTier(item);
    info.innerHTML = `
        <h3 class="${tier}" style="padding: 10px; border-radius: 5px; margin-bottom: 10px;">${item.label.toUpperCase()}</h3>
        <p style="font-size: 11px; opacity: 0.7; margin-bottom: 20px;">${item.description || 'No description available.'}</p>
        <div style="font-size: 12px; font-weight: 800; border-top: 1px solid var(--border); padding-top: 15px;">
            WEIGHT: ${(item.weight / 1000).toFixed(2)}KG
        </div>
    `;
}

// Action Handlers
document.querySelector('.btn-use').onclick = () => {
    if (selectedItem) {
        fetch(`https://${GetParentResourceName()}/useItem`, {
            method: 'POST',
            body: JSON.stringify({ slot: selectedItem.slot })
        });
    }
};

document.querySelector('.btn-drop').onclick = () => {
    if (selectedItem) {
        fetch(`https://${GetParentResourceName()}/dropItem`, {
            method: 'POST',
            body: JSON.stringify({ slot: selectedItem.slot })
        });
    }
};

document.onkeydown = function(data) {
    if (data.which == 27 || data.which == 9) { // Esc or Tab
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
        document.getElementById('inventory-app').style.display = 'none';
    }
};
