let selectedItem = null;
let currentOutfit = {}; // Category based tracking

window.addEventListener('message', function(event) {
    if (event.data.action === 'openClothing') {
        document.getElementById('clothing-container').classList.remove('hidden');
        renderItems(event.data.items);
        updateValuation();
    }
});

function renderItems(items) {
    const grid = document.getElementById('item-grid');
    grid.innerHTML = '';
    
    items.forEach(item => {
        const card = document.createElement('div');
        card.className = `item-card tier-${item.rarity || 'common'}`;
        card.innerHTML = `
            <div class="tier-label">${(item.rarity || 'common').toUpperCase()}</div>
            <div class="item-icon-container">
                <i class="${item.icon || 'fas fa-tshirt'}"></i>
            </div>
            <div class="item-name">${item.label}</div>
            <div class="item-price">${item.price} RC</div>
        `;
        
        card.onclick = () => {
            document.querySelectorAll('.item-card').forEach(c => c.classList.remove('selected'));
            card.classList.add('selected');
            selectedItem = item;
            
            // Update current outfit for valuation
            currentOutfit[item.category] = item.price;
            updateValuation();

            fetch(`https://${GetParentResourceName()}/previewItem`, {
                method: 'POST',
                body: JSON.stringify({ item: item })
            });
        };
        
        grid.appendChild(card);
    });
}

function updateValuation() {
    let total = 0;
    Object.keys(currentOutfit).forEach(cat => {
        total += currentOutfit[cat];
    });
    document.getElementById('total-price').innerText = `${total} RC`;
}

document.getElementById('buy-item').onclick = () => {
    if (selectedItem) {
        fetch(`https://${GetParentResourceName()}/buyApparel`, {
            method: 'POST',
            body: JSON.stringify({ item: selectedItem })
        });
    }
};

document.getElementById('close-shop').onclick = () => {
    document.getElementById('clothing-container').classList.add('hidden');
    currentOutfit = {}; // Reset for next session
    fetch(`https://${GetParentResourceName()}/closeClothing`, {
        method: 'POST'
    });
};
