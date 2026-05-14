let inventoryData = [];
let selectedSlot = null;

window.addEventListener('message', (event) => {
    const data = event.data;
    if (data.action === "open") {
        document.getElementById('inventory-app').style.display = "flex";
        renderInventory(data.items, data.weight, data.maxWeight);
        updateVitals(data.vitals);
        if (data.vitals.rc) document.getElementById('rc-balance').innerText = data.vitals.rc + " RC";
    } else if (data.action === "close") {
        closeInventory();
    } else if (data.action === "updateVitals") {
        updateVitals(data.vitals);
        if (data.vitals.rc) document.getElementById('rc-balance').innerText = data.vitals.rc + " RC";
    }
});

function renderInventory(items, currentWeight, maxWeight) {
    const grid = document.getElementById('inventory-slots');
    grid.innerHTML = '';
    
    // Update Weight UI
    const weightPercent = (currentWeight / maxWeight) * 100;
    document.getElementById('weight-value').innerText = currentWeight.toFixed(1) + " / " + maxWeight.toFixed(1);
    document.querySelector('#weight .bar-fill').style.width = weightPercent + "%";

    // Create 16 Slots (4x4)
    for (let i = 1; i <= 16; i++) {
        const item = items.find(it => it.slot === i);
        const slot = document.createElement('div');
        slot.className = 'pocket-slot';
        slot.dataset.slot = i;

        if (item) {
            slot.innerHTML = `
                <img src="nui://ox_inventory/web/images/${item.name}.png" class="item-img" onerror="this.src='nui://zh-inventory-pocket/nui/images/placeholder.png'">
                <div class="item-count">x${item.count}</div>
                <div class="item-label">${item.label}</div>
            `;
            slot.oncontextmenu = (e) => openActions(e, item);
        } else {
            slot.innerHTML = `<div style="font-size: 20px; opacity: 0.1;"><i class="fas fa-microchip"></i></div>`;
        }
        grid.appendChild(slot);
    }
}

function updateVitals(vitals) {
    document.getElementById('health-value').innerText = vitals.health + "%";
    document.querySelector('#health .bar-fill').style.width = vitals.health + "%";
    
    document.getElementById('armor-value').innerText = vitals.armor + "%";
    document.querySelector('#armor .bar-fill').style.width = vitals.armor + "%";
    
    document.getElementById('stamina-value').innerText = vitals.stamina + "%";
    document.querySelector('#stamina .bar-fill').style.width = vitals.stamina + "%";
}

function openActions(e, item) {
    e.preventDefault();
    selectedSlot = item.slot;
    const menu = document.getElementById('item-actions');
    menu.style.display = 'flex';
    menu.style.left = e.pageX + 'px';
    menu.style.top = e.pageY + 'px';

    document.getElementById('use-btn').onclick = () => {
        fetch(`https://${GetParentResourceName()}/useItem`, {
            method: 'POST',
            body: JSON.stringify({ item: item.name, slot: item.slot })
        });
        closeInventory();
    };

    document.getElementById('drop-btn').onclick = () => {
        fetch(`https://${GetParentResourceName()}/dropItem`, {
            method: 'POST',
            body: JSON.stringify({ slot: item.slot })
        });
        closeInventory();
    };
}

function closeInventory() {
    document.getElementById('inventory-app').style.display = "none";
    document.getElementById('item-actions').style.display = "none";
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

document.addEventListener('click', (e) => {
    if (!e.target.closest('.pocket-slot') && !e.target.closest('#item-actions')) {
        document.getElementById('item-actions').style.display = 'none';
    }
});

document.onkeydown = (e) => {
    if (e.which === 27 || e.which === 9) { // ESC or TAB
        closeInventory();
    }
};
