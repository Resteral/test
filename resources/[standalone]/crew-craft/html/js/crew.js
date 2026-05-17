// ============================================
// CREW UI
// Create, manage, invite, ranks
// ============================================

let currentCrew = null;
let myIdentifier = null;

// ============================================
// SYNC CREW FROM SERVER
// ============================================
window.syncCrew = function(crew) {
    currentCrew = crew;
    renderCrew();
};

window.onCrewResult = function(success, message) {
    // Re-request crew data
    nuiPost('requestCrew');
};

window.onCrewInvite = function(crewId, crewName, inviterName) {
    const popup = document.getElementById('crew-invite-popup');
    const text = document.getElementById('invite-text');
    text.innerHTML = '<strong>' + inviterName + '</strong> invited you to join<br><strong>' + crewName + '</strong>';
    popup.classList.remove('hidden');
};

window.onCrewInviteExpired = function() {
    document.getElementById('crew-invite-popup').classList.add('hidden');
};

// ============================================
// RENDER CREW
// ============================================
function renderCrew() {
    const noCrew = document.getElementById('crew-no-crew');
    const hasCrew = document.getElementById('crew-has-crew');

    if (!currentCrew) {
        noCrew.classList.remove('hidden');
        hasCrew.classList.add('hidden');
        return;
    }

    noCrew.classList.add('hidden');
    hasCrew.classList.remove('hidden');

    // Header
    document.getElementById('crew-name').textContent = currentCrew.name || '-';
    document.getElementById('crew-tag').textContent = '[' + (currentCrew.tag || '?') + ']';
    document.getElementById('crew-level-badge').textContent = 'LVL ' + (currentCrew.level || 1);

    // Members
    const membersList = document.getElementById('crew-members');
    membersList.innerHTML = '';

    const members = currentCrew.members || [];
    const rankOrder = { boss: 0, underboss: 1, captain: 2, soldier: 3 };

    // Sort: boss first, then by rank
    members.sort((a, b) => (rankOrder[a.rank] || 99) - (rankOrder[b.rank] || 99));

    members.forEach(member => {
        const row = document.createElement('div');
        row.className = 'member-row';

        const rankLabel = (member.rank || 'soldier').charAt(0).toUpperCase() + (member.rank || 'soldier').slice(1);
        const rankClass = 'rank-' + (member.rank || 'soldier');

        row.innerHTML = `
            <span class="member-rank-badge ${rankClass}">${rankLabel}</span>
            <span class="member-name">${member.name || 'Unknown'}</span>
            <span class="member-xp">${(member.xp || 0).toLocaleString()} XP</span>
        `;

        membersList.appendChild(row);
    });
}

// ============================================
// CREATE CREW
// ============================================
document.getElementById('btn-create-crew').addEventListener('click', () => {
    const name = document.getElementById('crew-name-input').value.trim();
    const tag = document.getElementById('crew-tag-input').value.trim().toUpperCase();

    if (!name || name.length < 3) return;
    if (!tag || tag.length < 2) return;

    nuiPost('createCrew', { name: name, tag: tag });
});

// ============================================
// INVITE PLAYER
// ============================================
document.getElementById('btn-invite').addEventListener('click', () => {
    const targetId = document.getElementById('invite-id-input').value.trim();
    if (!targetId) return;
    nuiPost('invitePlayer', { targetId: parseInt(targetId) });
    document.getElementById('invite-id-input').value = '';
});

// ============================================
// LEAVE CREW
// ============================================
document.getElementById('btn-leave-crew').addEventListener('click', () => {
    if (confirm('Are you sure you want to leave this crew?')) {
        nuiPost('leaveCrew');
    }
});

// ============================================
// INVITE ACCEPT / DECLINE
// ============================================
document.getElementById('btn-accept-invite').addEventListener('click', () => {
    nuiPost('acceptInvite');
    document.getElementById('crew-invite-popup').classList.add('hidden');
});

document.getElementById('btn-decline-invite').addEventListener('click', () => {
    nuiPost('declineInvite');
    document.getElementById('crew-invite-popup').classList.add('hidden');
});
