// ============================================
// CUSTOM INVENTORY - NUI JavaScript
// Drag & drop, tooltips, context menus
// ============================================

const MAX_SLOTS = 30;
const HOTBAR_SLOTS = 5;

let inventoryData = null;
let dragSlot = null;
let contextSlot = null;

// Item emoji icons (fallback since we don't have images)
const ITEM_ICONS = {
    // Weapons
    pistol: '🔫', knife: '🔪',
    // Food
    bread: '🍞', water: '💧', canfood: '🥫', burger: '🍔',
    // Medical
    bandage: '🩹', medkit: '🏥', painkillers: '💊',
    // Misc
    phone: '📱', radio: '📻', lockpick: '🔧', repairkit: '🔩',
    // Drugs
    weed_seed: '🌱', weed_bud: '🌿', weed_bag: '🥬', joint: '🚬',
    cocaine: '❄️', meth: '💎', coca_leaf: '🍃', pseudoephedrine: '💊',
    // Supplies
    watering_can: '🚿', space_heater: '🔥', fan: '💨',
    rolling_paper: '📜', chemical_soda: '🧪', red_phosphorus: '⚗️', lye: '🧴',
    // Tools
    // Valuables
    cash: '💵', gold_bar: '🏆', diamond: '💎',
    // Gloves
    latex_gloves: '🧤', sales_gloves: '🤝', hacking_gloves: '⌨️',
    graverobbing_gloves: '💀', black_market_gloves: '🖤', ghost_gloves: '👻',
    // Gadgets
    usb_hack_tool: '💾', advanced_hack_tool: '🔓', signal_jammer: '📡',
    thermal_scanner: '🔍', digital_scale: '⚖️', burner_phone: '📵',
    gps_tracker: '📍', emp_device: '⚡', night_vision: '🌙',
    // Lockpicks
    advanced_lockpick: '🔑', electronic_lockpick: '🔐',
    // Bags
    duffel_bag: '👜', military_backpack: '🎒',
    // Graverobbing
    shovel: '⛏️', ancient_ring: '💍', cursed_amulet: '🔮',
    bone_fragment: '🦴', burial_jewelry: '👑', grave_dirt: '🪦',
    // Clothing
    ski_mask: '🎭', bandana: '🏴', tactical_helmet: '⛑️',
    kevlar_vest: '🦺', heavy_armor: '🛡️', hoodie: '🧥',
    running_shoes: '👟', tactical_boots: '🥾',
    // Crafting materials
    scrap_metal: '⚙️', electronics: '🔌', fabric: '🧵',
    kevlar_plate: '🪖', leather: '🟤', adhesive: '🧪',
    usb: '💾', adapter: '🔗',
};

// ============================================
// NUI MESSAGE HANDLER
// ============================================
window.addEventListener('message', (event) => {
    const { action, data } = event.data;

    switch (action) {
        case 'open':
            openInventory(data);
            break;
        case 'close':
            closeInventory();
            break;
        case 'refresh':
            refreshInventory(data);
            break;
    }
});

// ============================================
// OPEN / CLOSE
// ============================================
function openInventory(data) {
    inventoryData = data;
    document.getElementById('inventory-container').classList.remove('hidden');
    renderGrid();
    updateWeightBar();
}

function closeInventory() {
    document.getElementById('inventory-container').classList.add('hidden');
    hideTooltip();
    hideContextMenu();
    hideSplitDialog();
}

// ============================================
// REFRESH
// ============================================
function refreshInventory(data) {
    inventoryData = data;
    renderGrid();
    updateWeightBar();
}

// ============================================
// RENDER GRID
// ============================================
function renderGrid() {
    const grid = document.getElementById('inv-grid');
    grid.innerHTML = '';

    const totalSlots = inventoryData ? inventoryData.maxSlots : MAX_SLOTS;

    for (let i = 1; i <= totalSlots; i++) {
        const slot = document.createElement('div');
        slot.className = 'inv-slot';
        slot.dataset.slot = i;

        if (i <= HOTBAR_SLOTS) {
            slot.classList.add('hotbar');
        }

        const slotData = inventoryData?.slots?.[i];

        if (slotData) {
            slot.classList.add('has-item');
            if (slotData.category) {
                slot.classList.add('cat-' + slotData.category);
            }

            // Icon (Image or Emoji fallback)
            const icon = document.createElement('div');
            icon.className = 'slot-icon';
            const img = document.createElement('img');
            img.src = `images/${slotData.item}.png`;
            img.onerror = () => { 
                // Fallback to emoji if image is missing
                img.style.display = 'none';
                icon.textContent = ITEM_ICONS[slotData.item] || '📦';
            };
            icon.appendChild(img);
            slot.appendChild(icon);

            // Label
            const label = document.createElement('div');
            label.className = 'slot-label';
            label.textContent = slotData.label || slotData.item;
            slot.appendChild(label);

            // Count
            if (slotData.count > 1) {
                const count = document.createElement('div');
                count.className = 'slot-count';
                count.textContent = 'x' + slotData.count;
                slot.appendChild(count);
            }

            // Weight
            const weight = document.createElement('div');
            weight.className = 'slot-weight';
            weight.textContent = (slotData.weight * slotData.count).toFixed(1);
            slot.appendChild(weight);

            // Drag & drop
            slot.draggable = true;
            slot.addEventListener('dragstart', onDragStart);
            slot.addEventListener('mouseenter', (e) => showTooltip(e, slotData));
            slot.addEventListener('mouseleave', hideTooltip);
            slot.addEventListener('contextmenu', (e) => onRightClick(e, i, slotData));
            slot.addEventListener('dblclick', () => onDoubleClick(i, slotData));
        }

        // Slot number
        const num = document.createElement('div');
        num.className = 'slot-number';
        num.textContent = i <= HOTBAR_SLOTS ? i : '';
        slot.appendChild(num);

        // Drop target
        slot.addEventListener('dragover', onDragOver);
        slot.addEventListener('dragleave', onDragLeave);
        slot.addEventListener('drop', onDrop);

        grid.appendChild(slot);
    }
}

// ============================================
// WEIGHT BAR
// ============================================
function updateWeightBar() {
    if (!inventoryData) return;

    const current = inventoryData.weight || 0;
    const max = inventoryData.maxWeight || 120;
    const percent = Math.min((current / max) * 100, 100);

    document.getElementById('current-weight').textContent = current.toFixed(1);
    document.getElementById('max-weight').textContent = max.toFixed(1);

    const bar = document.getElementById('weight-bar');
    bar.style.width = percent + '%';
    bar.classList.remove('warning', 'danger');
    if (percent > 85) bar.classList.add('danger');
    else if (percent > 65) bar.classList.add('warning');
}

// ============================================
// DRAG & DROP
// ============================================
function onDragStart(e) {
    dragSlot = parseInt(e.currentTarget.dataset.slot);
    e.currentTarget.classList.add('dragging');
    e.dataTransfer.effectAllowed = 'move';
    e.dataTransfer.setData('text/plain', dragSlot);
}

function onDragOver(e) {
    e.preventDefault();
    e.currentTarget.classList.add('drag-over');
}

function onDragLeave(e) {
    e.currentTarget.classList.remove('drag-over');
}

function onDrop(e) {
    e.preventDefault();
    e.currentTarget.classList.remove('drag-over');

    const toSlot = parseInt(e.currentTarget.dataset.slot);
    if (dragSlot && dragSlot !== toSlot) {
        sendNUI('moveSlot', { from: dragSlot, to: toSlot });
    }

    // Clear dragging states
    document.querySelectorAll('.dragging').forEach(el => el.classList.remove('dragging'));
    dragSlot = null;
}

// ============================================
// TOOLTIP
// ============================================
function showTooltip(e, slotData) {
    if (!slotData) return;

    const tooltip = document.getElementById('tooltip');
    tooltip.classList.remove('hidden');

    document.getElementById('tooltip-name').textContent = slotData.label;
    document.getElementById('tooltip-desc').textContent = slotData.description || '';
    document.getElementById('tooltip-weight').textContent = slotData.weight.toFixed(1) + ' kg each';
    document.getElementById('tooltip-category').textContent = slotData.category || 'misc';

    // Position near mouse
    const rect = tooltip.getBoundingClientRect();
    const x = Math.min(e.clientX + 15, window.innerWidth - rect.width - 10);
    const y = Math.min(e.clientY + 15, window.innerHeight - rect.height - 10);
    tooltip.style.left = x + 'px';
    tooltip.style.top = y + 'px';
}

function hideTooltip() {
    document.getElementById('tooltip').classList.add('hidden');
}

// Track mouse for tooltip positioning
document.addEventListener('mousemove', (e) => {
    const tooltip = document.getElementById('tooltip');
    if (!tooltip.classList.contains('hidden')) {
        const rect = tooltip.getBoundingClientRect();
        const x = Math.min(e.clientX + 15, window.innerWidth - rect.width - 10);
        const y = Math.min(e.clientY + 15, window.innerHeight - rect.height - 10);
        tooltip.style.left = x + 'px';
        tooltip.style.top = y + 'px';
    }
});

// ============================================
// RIGHT-CLICK CONTEXT MENU
// ============================================
// Known backpack item names
const BACKPACK_ITEMS = ['duffel_bag', 'military_backpack'];

function onRightClick(e, slotIdx, slotData) {
    e.preventDefault();
    contextSlot = { index: slotIdx, data: slotData };

    const menu = document.getElementById('context-menu');
    menu.classList.remove('hidden');
    menu.style.left = e.clientX + 'px';
    menu.style.top = e.clientY + 'px';

    // Enable/disable options
    const useItem = menu.querySelector('[data-action="use"]');
    const splitItem = menu.querySelector('[data-action="split"]');
    const openBP = menu.querySelector('[data-action="openBackpack"]');
    const equipBP = menu.querySelector('[data-action="equipBackpack"]');

    if (slotData.usable) {
        useItem.classList.remove('disabled');
    } else {
        useItem.classList.add('disabled');
    }

    if (slotData.count > 1) {
        splitItem.classList.remove('disabled');
    } else {
        splitItem.classList.add('disabled');
    }

    // Backpack options
    const isBackpack = slotData.isBackpack || BACKPACK_ITEMS.includes(slotData.item);
    if (isBackpack) {
        openBP.classList.remove('hidden');
        equipBP.classList.remove('hidden');
    } else {
        openBP.classList.add('hidden');
        equipBP.classList.add('hidden');
    }
}

function hideContextMenu() {
    document.getElementById('context-menu').classList.add('hidden');
    contextSlot = null;
}

// Context menu actions
document.querySelectorAll('.ctx-item').forEach(item => {
    item.addEventListener('click', () => {
        if (!contextSlot) return;
        const action = item.dataset.action;

        switch (action) {
            case 'use':
                if (!item.classList.contains('disabled')) {
                    sendNUI('useItem', { slot: contextSlot.index });
                }
                break;
            case 'split':
                if (!item.classList.contains('disabled')) {
                    showSplitDialog(contextSlot.index, contextSlot.data);
                }
                break;
            case 'drop':
                sendNUI('dropItem', { slot: contextSlot.index, amount: contextSlot.data.count });
                break;
            case 'openBackpack':
                sendNUI('openBackpack', { slot: contextSlot.index });
                break;
            case 'equipBackpack':
                sendNUI('equipBackpack', { slot: contextSlot.index });
                break;
            case 'close':
                break;
        }

        hideContextMenu();
    });
});

// Close context menu on click elsewhere
document.addEventListener('click', (e) => {
    if (!e.target.closest('.context-menu')) {
        hideContextMenu();
    }
});

// ============================================
// DOUBLE CLICK = USE
// ============================================
function onDoubleClick(slotIdx, slotData) {
    if (slotData.usable) {
        sendNUI('useItem', { slot: slotIdx });
    }
}

// ============================================
// SPLIT DIALOG
// ============================================
function showSplitDialog(slotIdx, slotData) {
    const dialog = document.getElementById('split-dialog');
    dialog.classList.remove('hidden');

    const slider = document.getElementById('split-slider');
    slider.min = 1;
    slider.max = slotData.count - 1;
    slider.value = Math.floor(slotData.count / 2);

    document.getElementById('split-value').textContent = slider.value;

    slider.oninput = () => {
        document.getElementById('split-value').textContent = slider.value;
    };

    document.getElementById('split-confirm').onclick = () => {
        sendNUI('splitStack', { slot: slotIdx, amount: parseInt(slider.value) });
        hideSplitDialog();
    };

    document.getElementById('split-cancel').onclick = hideSplitDialog;
}

function hideSplitDialog() {
    document.getElementById('split-dialog').classList.add('hidden');
}

// ============================================
// ESCAPE TO CLOSE
// ============================================
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        sendNUI('close', {});
    }
});

// ============================================
// NUI HELPER
// ============================================
function sendNUI(action, data) {
    fetch(`https://${GetParentResourceName()}/${action}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data),
    });
}

function GetParentResourceName() {
    return window.GetParentResourceName
        ? window.GetParentResourceName()
        : 'custom-inventory';
}
