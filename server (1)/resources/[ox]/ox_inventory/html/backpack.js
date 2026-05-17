// ============================================
// BACKPACK UI
// Sub-inventory that opens alongside main inventory
// Supports drag/drop between main inv and backpack
// ============================================

let backpackData = null;
let backpackId = null;
let bpDragSlot = null;
let bpDragSource = null; // 'backpack' or 'inventory'

// ============================================
// NUI MESSAGE HANDLER (backpack-specific)
// ============================================
window.addEventListener('message', (event) => {
    const msg = event.data;
    if (!msg || !msg.action) return;

    switch (msg.action) {
        case 'openBackpack':
            openBackpack(msg.data);
            break;
        case 'closeBackpack':
            closeBackpackPanel();
            break;
        case 'refreshBackpack':
            refreshBackpack(msg.data);
            break;
    }
});

// ============================================
// OPEN / CLOSE BACKPACK
// ============================================
function openBackpack(data) {
    backpackData = data;
    backpackId = data.backpackId;

    const panel = document.getElementById('backpack-panel');
    panel.classList.remove('hidden');

    document.getElementById('bp-title').textContent = data.label || 'BACKPACK';
    renderBackpackGrid();
    updateBackpackWeight();
    enableCrossInventoryDrag();
}

function closeBackpackPanel() {
    backpackData = null;
    backpackId = null;
    document.getElementById('backpack-panel').classList.add('hidden');
}

function refreshBackpack(data) {
    if (!backpackId) return;
    backpackData = data;
    backpackData.backpackId = backpackId;
    renderBackpackGrid();
    updateBackpackWeight();
}

// Close button
document.getElementById('bp-close-btn').addEventListener('click', () => {
    sendNUI('closeBackpack', {});
    closeBackpackPanel();
});

// ============================================
// RENDER BACKPACK GRID
// ============================================
function renderBackpackGrid() {
    const grid = document.getElementById('bp-grid');
    grid.innerHTML = '';

    if (!backpackData) return;
    const totalSlots = backpackData.maxSlots || 15;

    for (let i = 1; i <= totalSlots; i++) {
        const slot = document.createElement('div');
        slot.className = 'inv-slot bp-slot';
        slot.dataset.bpSlot = i;
        slot.dataset.source = 'backpack';

        const slotData = backpackData.slots?.[i];

        if (slotData) {
            slot.classList.add('has-item');
            if (slotData.category) {
                slot.classList.add('cat-' + slotData.category);
            }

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

            const label = document.createElement('div');
            label.className = 'slot-label';
            label.textContent = slotData.label || slotData.item;
            slot.appendChild(label);

            if (slotData.count > 1) {
                const count = document.createElement('div');
                count.className = 'slot-count';
                count.textContent = 'x' + slotData.count;
                slot.appendChild(count);
            }

            const weight = document.createElement('div');
            weight.className = 'slot-weight';
            weight.textContent = (slotData.weight * slotData.count).toFixed(1);
            slot.appendChild(weight);

            slot.draggable = true;
            slot.addEventListener('dragstart', onBPDragStart);
            slot.addEventListener('mouseenter', (e) => showTooltip(e, slotData));
            slot.addEventListener('mouseleave', hideTooltip);
        }

        // Drop target
        slot.addEventListener('dragover', onBPDragOver);
        slot.addEventListener('dragleave', onBPDragLeave);
        slot.addEventListener('drop', onBPDrop);

        grid.appendChild(slot);
    }
}

// ============================================
// BACKPACK WEIGHT
// ============================================
function updateBackpackWeight() {
    if (!backpackData) return;

    const current = backpackData.weight || 0;
    const max = backpackData.maxWeight || 40;
    const pct = Math.min((current / max) * 100, 100);

    document.getElementById('bp-current-weight').textContent = current.toFixed(1);
    document.getElementById('bp-max-weight').textContent = max.toFixed(1);

    const bar = document.getElementById('bp-weight-bar');
    bar.style.width = pct + '%';
    bar.classList.remove('warning', 'danger');
    if (pct > 85) bar.classList.add('danger');
    else if (pct > 65) bar.classList.add('warning');
}

// ============================================
// DRAG & DROP WITHIN BACKPACK
// ============================================
function onBPDragStart(e) {
    bpDragSlot = parseInt(e.currentTarget.dataset.bpSlot);
    bpDragSource = 'backpack';
    e.currentTarget.classList.add('dragging');
    e.dataTransfer.effectAllowed = 'move';
    e.dataTransfer.setData('text/plain', 'bp:' + bpDragSlot);
}

function onBPDragOver(e) {
    e.preventDefault();
    e.currentTarget.classList.add('drag-over');
}

function onBPDragLeave(e) {
    e.currentTarget.classList.remove('drag-over');
}

function onBPDrop(e) {
    e.preventDefault();
    e.currentTarget.classList.remove('drag-over');

    const rawData = e.dataTransfer.getData('text/plain');
    const toBPSlot = parseInt(e.currentTarget.dataset.bpSlot);

    if (!backpackId || !toBPSlot) return;

    if (rawData.startsWith('bp:')) {
        // Moving within backpack
        const fromBPSlot = parseInt(rawData.split(':')[1]);
        if (fromBPSlot !== toBPSlot) {
            sendNUI('moveBPSlot', { from: fromBPSlot, to: toBPSlot, backpackId: backpackId });
        }
    } else {
        // Moving from main inventory to backpack
        const fromInvSlot = parseInt(rawData);
        if (fromInvSlot) {
            sendNUI('moveToBackpack', { invSlot: fromInvSlot, bpSlot: toBPSlot, backpackId: backpackId });
        }
    }

    document.querySelectorAll('.dragging').forEach(el => el.classList.remove('dragging'));
    bpDragSlot = null;
    bpDragSource = null;
}

// ============================================
// CROSS-INVENTORY DRAG
// Allow dropping backpack items onto main inv slots
// ============================================
function enableCrossInventoryDrag() {
    // Override main inventory drop to accept backpack items
    const mainGrid = document.getElementById('inv-grid');
    if (!mainGrid) return;

    // Re-bind drop on main inv slots to check for backpack source
    mainGrid.addEventListener('drop', (e) => {
        const rawData = e.dataTransfer.getData('text/plain');
        if (!rawData || !rawData.startsWith('bp:')) return;

        e.preventDefault();
        e.stopPropagation();

        const targetSlot = e.target.closest('.inv-slot');
        if (!targetSlot) return;
        targetSlot.classList.remove('drag-over');

        const fromBPSlot = parseInt(rawData.split(':')[1]);
        const toInvSlot = parseInt(targetSlot.dataset.slot);

        if (fromBPSlot && toInvSlot && backpackId) {
            sendNUI('moveFromBackpack', { bpSlot: fromBPSlot, invSlot: toInvSlot, backpackId: backpackId });
        }

        document.querySelectorAll('.dragging').forEach(el => el.classList.remove('dragging'));
        bpDragSlot = null;
        bpDragSource = null;
    }, true); // capture phase to intercept before main handler
}
