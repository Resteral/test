// ============================================
// MAIN NUI CONTROLLER
// Tab switching, message router, close
// ============================================

const app = document.getElementById('app');

// ============================================
// TAB NAVIGATION
// ============================================
const navTabs = document.querySelectorAll('.nav-tab');
const panels = document.querySelectorAll('.tab-panel');

navTabs.forEach(tab => {
    tab.addEventListener('click', () => {
        const target = tab.dataset.tab;
        navTabs.forEach(t => t.classList.remove('active'));
        panels.forEach(p => p.classList.remove('active'));
        tab.classList.add('active');
        document.getElementById('panel-' + target).classList.add('active');
    });
});

// ============================================
// NUI MESSAGE HANDLER
// ============================================
window.addEventListener('message', function(event) {
    const data = event.data;
    if (!data || !data.action) return;

    switch (data.action) {
        case 'open':
            app.classList.remove('hidden');
            break;

        case 'close':
            app.classList.add('hidden');
            break;

        // Crafting
        case 'loadRecipes':
            if (window.loadRecipes) window.loadRecipes(data.recipes, data.playerLevel);
            break;
        case 'craftStarted':
            if (window.onCraftStarted) window.onCraftStarted(data.recipeId, data.craftTime);
            break;
        case 'craftComplete':
            if (window.onCraftComplete) window.onCraftComplete(data);
            break;

        // Progression
        case 'syncStats':
            if (window.syncStats) window.syncStats(data.stats);
            break;
        case 'levelUp':
            if (window.showLevelUp) window.showLevelUp(data.skill, data.level, data.label);
            break;

        // Crew
        case 'syncCrew':
            if (window.syncCrew) window.syncCrew(data.crew);
            break;
        case 'crewResult':
            if (window.onCrewResult) window.onCrewResult(data.success, data.message);
            break;
        case 'crewInvite':
            if (window.onCrewInvite) window.onCrewInvite(data.crewId, data.crewName, data.inviterName);
            break;
        case 'crewInviteExpired':
            if (window.onCrewInviteExpired) window.onCrewInviteExpired();
            break;
    }
});

// ============================================
// CLOSE ON ESC
// ============================================
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        app.classList.add('hidden');
        fetch('https://crew-craft/close', {
            method: 'POST',
            body: JSON.stringify({})
        });
    }
});

// ============================================
// NUI POST HELPER
// ============================================
function nuiPost(endpoint, data) {
    return fetch('https://crew-craft/' + endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data || {})
    });
}
