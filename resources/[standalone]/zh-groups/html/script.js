let currentNpcId = null;

window.addEventListener('message', (event) => {
    const data = event.data;
    
    if (data.action === 'openGroupMenu') {
        currentNpcId = data.npcId;
        
        // Populate UI
        document.getElementById('npc-name').textContent = data.npcName;
        document.getElementById('npc-faction').textContent = data.faction;
        document.getElementById('npc-greeting').textContent = data.greeting;
        document.getElementById('npc-desc').textContent = data.description;
        document.getElementById('npc-drug').textContent = data.favoriteDrug;
        
        document.getElementById('stat-rep').textContent = data.rep;
        document.getElementById('stat-points').textContent = data.points;
        document.getElementById('stat-deals').textContent = data.drugsSold;
        
        // Render Tasks
        const container = document.getElementById('tasks-container');
        container.innerHTML = '';
        
        for (const [taskId, task] of Object.entries(data.tasks)) {
            const isUnlocked = data.rep >= task.requiredRep;
            
            const card = document.createElement('div');
            card.className = 'task-card';
            
            card.innerHTML = `
                <div class="task-header">
                    <div class="task-title">${task.label}</div>
                    <div class="task-req ${isUnlocked ? 'unlocked' : 'locked'}">
                        Req Rep: ${task.requiredRep}
                    </div>
                </div>
                <div class="task-desc">${task.description}</div>
                <div class="task-rewards">
                    <span class="rew-rep">+${task.rewardRep} Rep</span>
                    <span class="rew-pts">+${task.rewardPoints} Points</span>
                </div>
                <button class="btn-start-task" data-id="${taskId}" ${isUnlocked ? '' : 'disabled'}>
                    ${isUnlocked ? 'Start Task' : 'Locked'}
                </button>
            `;
            
            container.appendChild(card);
        }
        
        // Add listeners to new task buttons
        document.querySelectorAll('.btn-start-task').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const id = e.currentTarget.dataset.id;
                fetch(`https://${GetParentResourceName()}/startTask`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ npcId: currentNpcId, taskId: id })
                });
                closeMenu();
            });
        });
        
        document.getElementById('app').classList.remove('hidden');
    } else if (data.action === 'updateDrugsSold') {
        document.getElementById('stat-deals').textContent = data.count;
        // Bump rep locally just for visuals so they don't have to reopen the menu
        let currentRep = parseInt(document.getElementById('stat-rep').textContent);
        document.getElementById('stat-rep').textContent = currentRep + 5;
    }
});

document.getElementById('btn-close').addEventListener('click', closeMenu);

document.getElementById('btn-offer-drug').addEventListener('click', () => {
    fetch(`https://${GetParentResourceName()}/offerDrug`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ npcId: currentNpcId })
    });
    // Don't close UI, let them offer multiple
});

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') closeMenu();
});

function closeMenu() {
    document.getElementById('app').classList.add('hidden');
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}