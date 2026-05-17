// ============================================
// CRAFTING UI
// Recipe grid, detail panel, craft progress
// ============================================

let allRecipes = [];
let selectedRecipe = null;
let currentCategory = 'all';
let playerLevel = 1;

// Item label lookup (based on output item names)
const itemLabels = {
    'latex_gloves': 'Latex Gloves', 'sales_gloves': 'Hustler Gloves',
    'hacking_gloves': 'Hacking Gloves', 'graverobbing_gloves': 'Graverobber Gloves',
    'black_market_gloves': 'Black Market Gloves', 'ghost_gloves': 'Ghost Gloves',
    'duffel_bag': 'Duffel Bag', 'military_backpack': 'Military Backpack',
    'hoodie': 'Dark Hoodie', 'ski_mask': 'Ski Mask',
    'kevlar_vest': 'Kevlar Vest', 'heavy_armor': 'Heavy Plate Carrier',
    'usb_hack_tool': 'USB Hack Tool', 'advanced_hack_tool': 'Advanced Hack Tool',
    'signal_jammer': 'Signal Jammer', 'thermal_scanner': 'Thermal Scanner',
    'gps_tracker': 'GPS Tracker', 'emp_device': 'EMP Device',
    'night_vision': 'Night Vision Goggles', 'lockpick': 'Lockpick',
    'advanced_lockpick': 'Advanced Lockpick', 'electronic_lockpick': 'Electronic Lockpick',
    'repairkit': 'Repair Kit', 'digital_scale': 'Digital Scale',
    'burner_phone': 'Burner Phone',
    // Materials
    'scrap_metal': 'Scrap Metal', 'electronics': 'Electronic Parts',
    'fabric': 'Fabric', 'kevlar_plate': 'Kevlar Plate',
    'leather': 'Leather', 'adhesive': 'Adhesive',
    'bone_fragment': 'Bone Fragment', 'cursed_amulet': 'Cursed Amulet',
};

function getLabel(itemName) {
    return itemLabels[itemName] || itemName.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
}

// ============================================
// CATEGORY FILTER
// ============================================
document.querySelectorAll('.cat-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        document.querySelectorAll('.cat-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        currentCategory = btn.dataset.cat;
        renderRecipes();
    });
});

// ============================================
// LOAD RECIPES FROM SERVER
// ============================================
window.loadRecipes = function(recipes, level) {
    allRecipes = recipes || [];
    playerLevel = level || 1;
    document.getElementById('craft-level').textContent = 'LVL ' + playerLevel;
    selectedRecipe = null;
    renderRecipes();
    renderDetail();
};

// ============================================
// RENDER RECIPE GRID
// ============================================
function renderRecipes() {
    const grid = document.getElementById('recipe-grid');
    grid.innerHTML = '';

    const filtered = currentCategory === 'all'
        ? allRecipes
        : allRecipes.filter(r => r.category === currentCategory);

    filtered.forEach(recipe => {
        const card = document.createElement('div');
        card.className = 'recipe-card';
        if (recipe.locked) card.classList.add('locked');
        if (!recipe.canCraft && !recipe.locked) card.classList.add('cannot-craft');
        if (selectedRecipe && selectedRecipe.id === recipe.id) card.classList.add('selected');

        card.innerHTML = `
            <div class="rc-name">${recipe.label}</div>
            <div class="rc-meta">
                <span class="rc-level">Lv.${recipe.requiredLevel}</span>
                <span class="rc-amount">x${recipe.output.amount}</span>
            </div>
        `;

        card.addEventListener('click', () => {
            selectedRecipe = recipe;
            renderRecipes();
            renderDetail();
        });

        grid.appendChild(card);
    });
}

// ============================================
// RENDER DETAIL PANEL
// ============================================
function renderDetail() {
    const detail = document.getElementById('craft-detail');

    if (!selectedRecipe) {
        detail.innerHTML = '<div class="detail-placeholder"><span>Select a recipe</span></div>';
        return;
    }

    const r = selectedRecipe;
    let inputsHTML = '';
    r.inputs.forEach(inp => {
        inputsHTML += `
            <div class="detail-input-row">
                <span class="detail-input-name">${getLabel(inp.item)}</span>
                <span class="detail-input-count">${inp.amount}x</span>
            </div>
        `;
    });

    detail.innerHTML = `
        <div class="detail-name">${r.label}</div>
        <div class="detail-category">${r.category}</div>

        <div class="detail-section">
            <div class="detail-section-title">REQUIRES</div>
            ${inputsHTML}
        </div>

        <div class="detail-section">
            <div class="detail-section-title">OUTPUT</div>
            <div class="detail-output">
                <span class="detail-output-amount">x${r.output.amount}</span>
                <span class="detail-output-name">${getLabel(r.output.item)}</span>
            </div>
        </div>

        <div class="detail-section">
            <div class="detail-xp">+${r.xp} Crafting XP</div>
            <div class="detail-time">Craft Time: ${r.time}s</div>
            ${r.locked ? '<div style="color:#ef4444;font-size:11px;margin-top:4px;">Requires Crafting Level ' + r.requiredLevel + '</div>' : ''}
        </div>

        <button class="btn-craft" id="btn-craft" ${(!r.canCraft) ? 'disabled' : ''}>
            ${r.locked ? 'LOCKED' : r.canCraft ? 'CRAFT' : 'MISSING MATERIALS'}
        </button>
    `;

    const craftBtn = document.getElementById('btn-craft');
    if (craftBtn && r.canCraft) {
        craftBtn.addEventListener('click', () => {
            nuiPost('craft', { recipeId: r.id });
        });
    }
}

// ============================================
// CRAFT PROGRESS
// ============================================
let craftTimer = null;

window.onCraftStarted = function(recipeId, craftTime) {
    const overlay = document.getElementById('craft-progress');
    const bar = document.getElementById('progress-bar');
    const timeEl = document.getElementById('progress-time');

    overlay.classList.remove('hidden');
    bar.style.width = '0%';

    const startTime = Date.now();
    const duration = craftTime * 1000;

    if (craftTimer) clearInterval(craftTimer);
    craftTimer = setInterval(() => {
        const elapsed = Date.now() - startTime;
        const pct = Math.min((elapsed / duration) * 100, 100);
        bar.style.width = pct + '%';

        const remaining = Math.max(0, Math.ceil((duration - elapsed) / 1000));
        timeEl.textContent = remaining + 's';

        if (pct >= 100) {
            clearInterval(craftTimer);
            craftTimer = null;
        }
    }, 50);
};

window.onCraftComplete = function(data) {
    const overlay = document.getElementById('craft-progress');
    overlay.classList.add('hidden');

    if (craftTimer) {
        clearInterval(craftTimer);
        craftTimer = null;
    }

    if (data.success) {
        // Flash the detail panel green briefly
        const detail = document.getElementById('craft-detail');
        detail.style.background = 'rgba(74, 222, 128, 0.05)';
        setTimeout(() => { detail.style.background = ''; }, 600);
    }

    // Re-request updated recipes
    nuiPost('requestRecipes');
};
