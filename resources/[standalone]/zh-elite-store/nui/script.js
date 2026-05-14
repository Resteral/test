const storeItems = {
    gear: [
        { id: 'armour', name: 'Bulletproof Vest', price: 2500, icon: 'fas fa-shield-halved' },
        { id: 'backpack', name: 'Tactical Backpack', price: 5000, icon: 'fas fa-suitcase' },
        { id: 'scuba_gear', name: 'Scuba Gear', price: 12000, icon: 'fas fa-person-swimming' }
    ],
    weapons: [
        { id: 'weapon_pistol', name: 'Combat Pistol', price: 15000, icon: 'fas fa-gun' },
        { id: 'weapon_smg', name: 'Submachine Gun', price: 45000, icon: 'fas fa-person-rifle' },
        { id: 'weapon_knife', name: 'Combat Knife', price: 2500, icon: 'fas fa-knife-kitchen' }
    ],
    vehicles: [
        { id: 'panto', name: 'Compact Panto', price: 25000, icon: 'fas fa-car-side' },
        { id: 'sanchez', name: 'Sanchez Dirtbike', price: 35000, icon: 'fas fa-motorcycle' },
        { id: 'zentorno', name: 'Pegassi Zentorno', price: 750000, icon: 'fas fa-car-rear' }
    ],
    upgrades: [
        { id: 'bp_upgrade', name: 'Premium Battlepass', price: 50000, icon: 'fas fa-crown' },
        { id: 'market_license', name: 'Market License', price: 100000, icon: 'fas fa-id-badge' }
    ]
};

let currentCategory = 'gear';

window.addEventListener('message', (event) => {
    if (event.data.action === 'openStore') {
        const balance = document.getElementById('cash-balance');
        if (balance) balance.innerText = `$${(event.data.cash || 0).toLocaleString()}`;
        
        const firstNavItem = document.querySelector('.nav-item');
        if (firstNavItem) switchCategory('gear', firstNavItem);
        
        document.getElementById('store-app').style.display = 'flex';
    }
});

function switchCategory(cat, el) {
    currentCategory = cat;
    document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
    el.classList.add('active');
    document.getElementById('cat-title').innerText = el.innerText;
    renderItems();
}

function renderItems() {
    const grid = document.getElementById('item-grid');
    grid.innerHTML = '';
    
    storeItems[currentCategory].forEach(item => {
        const card = document.createElement('div');
        card.className = 'store-card';
        card.innerHTML = `
            <div class="item-icon"><i class="${item.icon}"></i></div>
            <div class="item-name">${item.name}</div>
            <div class="item-price">$${item.price.toLocaleString()}</div>
            <button class="buy-btn" onclick="buyItem('${item.id}', ${item.price})">PURCHASE</button>
        `;
        grid.appendChild(card);
    });
}

function buyItem(id, price) {
    fetch(`https://${window.GetParentResourceName()}/buyItem`, {
        method: 'POST',
        body: JSON.stringify({ id, price })
    });
}

function closeStore() {
    document.getElementById('store-app').style.display = 'none';
    fetch(`https://${window.GetParentResourceName()}/close`, { method: 'POST' });
}

document.onkeyup = function(data) {
    if (data.which == 27) closeStore();
};
