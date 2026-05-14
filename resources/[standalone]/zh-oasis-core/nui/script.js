let isInventoryOpen = false;
let isPhoneOpen = false;
let currentPhoneApp = null;

// Global Event Listener
window.addEventListener('message', (event) => {
    const data = event.data;

    // OASIS_HUD_SYNC
    if (data.action === "updateHUD") {
        updateHUDStatus(data.payload);
    }

    // RANSOM_INVENTORY_SYNC
    if (data.action === "openInventory") {
        toggleInventory(true, data.payload);
    } else if (data.action === "closeInventory") {
        toggleInventory(false);
    }

    // RANSOM_PHONE_SYNC
    if (data.action === "openPhone") {
        togglePhone(true, data.payload);
    } else if (data.action === "closePhone") {
        togglePhone(false);
    }

    // OASIS_BANK_SYNC
    if (data.action === "openBank") {
        toggleBank(true, data.payload);
    }
});

// HUD LOGIC
function updateHUDStatus(payload) {
    if (payload.health !== undefined) updateBar("health", payload.health);
    if (payload.armor !== undefined) updateBar("armor", payload.armor);
    if (payload.stamina !== undefined) updateBar("stamina", payload.stamina);
    if (payload.hunger !== undefined) updateBar("hunger", payload.hunger);
    if (payload.thirst !== undefined) updateBar("thirst", payload.thirst);

    if (payload.location) {
        document.getElementById('postal-badge').innerText = payload.location.postal || "8000";
        document.getElementById('street-name').innerText = payload.location.street || "UNKNOWN";
        document.getElementById('zone-name').innerText = payload.location.zone || "LOCKED_SECTOR";
    }
}

function updateBar(id, percent) {
    const fill = document.querySelector(`#${id} .bar-fill`);
    const text = document.getElementById(`${id}-text`);
    if (fill) fill.style.width = Math.max(0, Math.min(100, percent)) + "%";
    if (text) text.innerText = Math.ceil(percent);
}

// INVENTORY LOGIC
function toggleInventory(state, payload) {
    isInventoryOpen = state;
    const el = document.getElementById('ransom-inventory');
    if (state) {
        el.classList.add('active');
        renderInventoryGrid(payload.items);
        document.getElementById('weight-current').innerText = payload.weight.toFixed(1);
        document.getElementById('weight-max').innerText = payload.maxWeight.toFixed(1);
        document.getElementById('weight-fill').style.width = (payload.weight / payload.maxWeight * 100) + "%";
        document.getElementById('rc-balance').innerText = (payload.rc || 0) + " RC";
    } else {
        el.classList.remove('active');
    }
}

function renderInventoryGrid(items) {
    const grid = document.getElementById('inventory-grid');
    grid.innerHTML = '';
    for (let i = 1; i <= 16; i++) {
        const item = items[i];
        const slot = document.createElement('div');
        slot.className = 'slot';
        slot.innerHTML = item ? `<img src="nui://ox_inventory/web/images/${item.name}.png" style="width:100%; height:100%;">` : '';
        grid.appendChild(slot);
    }
}

// PHONE LOGIC
function togglePhone(state, payload) {
    isPhoneOpen = state;
    const el = document.getElementById('ransom-phone');
    if (state) {
        el.classList.add('active');
        // Initial setup...
    } else {
        el.classList.remove('active');
    }
}

function closePhoneApp() {
    currentPhoneApp = null;
    document.getElementById('phone-app-container').classList.remove('active');
}

// MDT LOGIC
function searchVehicle() {
    const plate = document.getElementById('mdt-plate-input').value;
    if (!plate) return;

    fetch(`https://${GetParentResourceName()}/mdtSearchPlate`, {
        method: 'POST',
        body: JSON.stringify({ plate: plate })
    }).then(res => res.json()).then(data => {
        const results = document.getElementById('mdt-vehicle-results');
        if (data.found) {
            results.style.display = "block";
            document.getElementById('res-plate').innerText = data.plate;
            document.getElementById('res-owner').innerText = data.owner;
            document.getElementById('res-model').innerText = data.model;
            document.getElementById('res-status').innerText = "REGISTRATION_VALID";
            document.getElementById('res-status').style.color = "var(--oasis-blue)";
        } else {
            results.style.display = "block";
            document.getElementById('res-plate').innerText = plate.toUpperCase();
            document.getElementById('res-owner').innerText = "DATA_NOT_FOUND";
            document.getElementById('res-model').innerText = "UNKNOWN_MANIFEST";
            document.getElementById('res-status').innerText = "NO_REGISTRATION_FILE";
            document.getElementById('res-status').style.color = "var(--ransom-red)";
        }
    });
}

// Sidebar Navigation
document.getElementById('nav-veh-search').onclick = () => {
    document.getElementById('mdt-dash-view').style.display = "none";
    document.getElementById('mdt-vehicle-view').style.display = "block";
};

// Banking Logic
function toggleBank(state, payload) {
    const el = document.getElementById('oasis-banking');
    if (state) {
        el.classList.add('active');
        document.getElementById('bank-usd').innerText = '$' + payload.bank.toLocaleString();
        document.getElementById('bank-cash').innerText = '$' + payload.cash.toLocaleString();
    } else {
        el.classList.remove('active');
    }
}

// Global Key Handler
document.onkeydown = (e) => {
    if (e.which === 27) { // ESC
        if (isInventoryOpen) {
            toggleInventory(false);
            fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'inventory' }) });
        } else if (isPhoneOpen) {
            if (currentPhoneApp) closePhoneApp();
            else {
                togglePhone(false);
                fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'phone' }) });
            }
        } else {
            const bank = document.getElementById('oasis-banking');
            if (bank.classList.contains('active')) {
                bank.classList.remove('active');
                fetch(`https://${GetParentResourceName()}/closeUI`, { method: 'POST', body: JSON.stringify({ ui: 'bank' }) });
            }
        }
    }
};
