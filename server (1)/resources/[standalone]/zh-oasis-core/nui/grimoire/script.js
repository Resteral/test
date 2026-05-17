window.addEventListener('message', function(event) {
    if (event.data.action === 'openGrimoire') {
        document.getElementById('grimoire-container').classList.remove('hidden');
        renderAbilities(event.data.abilities, event.data.level);
    }
});

function renderAbilities(abilities, currentLevel) {
    const list = document.getElementById('ability-list');
    list.innerHTML = '';
    
    Object.keys(abilities).forEach(id => {
        const ability = abilities[id];
        const isLocked = currentLevel < ability.level;
        
        const item = document.createElement('div');
        item.className = `ability-item ${isLocked ? 'locked' : ''}`;
        item.innerHTML = `
            <span>${ability.label}</span>
            <span class="level-badge">LVL ${ability.level}</span>
        `;
        
        if (!isLocked) {
            item.onclick = () => {
                showInstruction(ability);
                fetch(`https://${GetParentResourceName()}/castAbility`, {
                    method: 'POST',
                    body: JSON.stringify({ id: id })
                });
            };
        } else {
            item.onclick = () => {
                showInstruction(ability, true);
            };
        }
        
        list.appendChild(item);
    });
}

function showInstruction(ability, isLocked = false) {
    document.getElementById('ability-title').innerText = ability.label;
    document.getElementById('ability-instruction').innerHTML = isLocked ? 
        `Thy soul is yet too weak to decipher these runes. Attain Witchcraft Level ${ability.level} to unlock this arcane truth.` : 
        ability.instruction;
}

document.getElementById('close-book').onclick = () => {
    document.getElementById('grimoire-container').classList.add('hidden');
    fetch(`https://${GetParentResourceName()}/closeGrimoire`, {
        method: 'POST'
    });
};

document.onkeyup = function(data) {
    if (data.key === 'Escape') {
        document.getElementById('close-book').onclick();
    }
};
