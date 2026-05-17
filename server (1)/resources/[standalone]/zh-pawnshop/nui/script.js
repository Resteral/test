let currentTab = 'browse';
let commissionRate = 0.15;
let selectedItemToSell = null;

window.addEventListener('message', function(event) {
    const data = event.data;
    if (data.action === 'open') {
        commissionRate = data.commission || 0.15;
        document.getElementById('commission-rate').innerText = (commissionRate * 100) + '%';
        document.getElementById('app').style.display = 'flex';
        switchTab('browse');
    } else if (data.action === 'close') {
        document.getElementById('app').style.display = 'none';
    }
});

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        closeUI();
    }
});

document.getElementById('close-btn').addEventListener('click', closeUI);

document.querySelectorAll('.nav-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        switchTab(btn.dataset.tab);
    });
});

function closeUI() {
    document.getElementById('app').style.display = 'none';
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

function switchTab(tabId) {
    currentTab = tabId;
    
    // Update active nav button
    document.querySelectorAll('.nav-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.tab === tabId);
    });

    // Update title and view
    const titles = {
        'browse': 'Browse Market',
        'my-items': 'My Listings',
        'sell': 'Sell Item'
    };
    document.getElementById('page-title').innerText = titles[tabId];

    document.querySelectorAll('.view').forEach(view => {
        view.classList.remove('active');
    });
    document.getElementById(`view-${tabId}`).classList.add('active');

    // Load data
    if (tabId === 'browse') {
        loadListings();
    } else if (tabId === 'my-items') {
        loadMyItems();
    } else if (tabId === 'sell') {
        loadInventory();
    }
}

// FORMATTER
const formatCurrency = (amount) => {
    return new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 }).format(amount);
};

const formatItemCurrency = (amount, currency) => {
    if (currency === 'crypto') {
        return amount + ' RC';
    } else if (currency === 'blood_money') {
        return formatCurrency(amount) + ' (Dirty)';
    }
    return formatCurrency(amount);
};

// LOAD BROWSE
function loadListings() {
    const grid = document.getElementById('browse-grid');
    grid.innerHTML = '<div class="empty-state"><i class="fa-solid fa-spinner fa-spin"></i><p>Loading market data...</p></div>';

    fetch(`https://${GetParentResourceName()}/getListings`, { method: 'POST', body: JSON.stringify({}) })
    .then(resp => resp.json())
    .then(items => {
        grid.innerHTML = '';
        if (!items || items.length === 0) {
            grid.innerHTML = '<div class="empty-state"><i class="fa-solid fa-store-slash"></i><p>No items currently listed on the market.</p></div>';
            return;
        }

        items.forEach(item => {
            const card = document.createElement('div');
            card.className = 'item-card';
            card.innerHTML = `
                <div class="item-icon"><i class="fa-solid fa-box"></i></div>
                <h3>${item.item_label}</h3>
                <div class="item-details">
                    <span>Qty: ${item.amount}</span>
                    <span>Seller: ${item.seller_name}</span>
                </div>
                <div class="price">${formatItemCurrency(item.price, item.currency)}</div>
                <button class="btn btn-primary" onclick="buyItem(${item.id})">Purchase</button>
            `;
            grid.appendChild(card);
        });
    });
}

// LOAD MY ITEMS
function loadMyItems() {
    const grid = document.getElementById('my-items-grid');
    grid.innerHTML = '<div class="empty-state"><i class="fa-solid fa-spinner fa-spin"></i><p>Loading your listings...</p></div>';

    fetch(`https://${GetParentResourceName()}/getMyItems`, { method: 'POST', body: JSON.stringify({}) })
    .then(resp => resp.json())
    .then(items => {
        grid.innerHTML = '';
        if (!items || items.length === 0) {
            grid.innerHTML = '<div class="empty-state"><i class="fa-solid fa-box-open"></i><p>You have no active or sold listings.</p></div>';
            return;
        }

        items.forEach(item => {
            const isSold = item.status === 'sold';
            const statusClass = isSold ? 'status-sold' : 'status-listed';
            const payout = isSold ? Math.floor(item.price * (1 - commissionRate)) : 0;
            
            const card = document.createElement('div');
            card.className = 'item-card';
            card.innerHTML = `
                <div class="status-badge ${statusClass}">${item.status.toUpperCase()}</div>
                <div class="item-icon"><i class="fa-solid fa-box"></i></div>
                <h3>${item.item_label}</h3>
                <div class="item-details">
                    <span>Qty: ${item.amount}</span>
                </div>
                <div class="price">${formatItemCurrency(item.price, item.currency)}</div>
                ${isSold 
                    ? `<button class="btn btn-success" onclick="claimItem(${item.id})">Claim ${formatItemCurrency(payout, item.currency)}</button>` 
                    : `<button class="btn btn-danger" onclick="cancelListing(${item.id})">Cancel Listing</button>`
                }
            `;
            grid.appendChild(card);
        });
    });
}

// LOAD INVENTORY TO SELL
function loadInventory() {
    const grid = document.getElementById('inventory-grid');
    grid.innerHTML = '<div class="empty-state"><i class="fa-solid fa-spinner fa-spin"></i><p>Loading inventory...</p></div>';

    fetch(`https://${GetParentResourceName()}/getInventory`, { method: 'POST', body: JSON.stringify({}) })
    .then(resp => resp.json())
    .then(items => {
        grid.innerHTML = '';
        
        let validItems = 0;

        for (const [slot, item] of Object.entries(items)) {
            if (item && item.name) {
                validItems++;
                const card = document.createElement('div');
                card.className = 'item-card';
                card.innerHTML = `
                    <div class="item-icon"><i class="fa-solid fa-cube"></i></div>
                    <h3>${item.label || item.name}</h3>
                    <div class="item-details" style="justify-content: center;">
                        <span>In Inventory: ${item.count}</span>
                    </div>
                    <button class="btn btn-secondary" onclick='openSellModal(${JSON.stringify(item)})'>Sell Item</button>
                `;
                grid.appendChild(card);
            }
        }

        if (validItems === 0) {
            grid.innerHTML = '<div class="empty-state"><i class="fa-solid fa-box-open"></i><p>Your pockets are empty.</p></div>';
        }
    });
}

// ACTIONS
function buyItem(id) {
    fetch(`https://${GetParentResourceName()}/buyItem`, { 
        method: 'POST', 
        body: JSON.stringify({ id: id }) 
    }).then(resp => resp.json()).then(res => {
        if (res.success) {
            loadListings();
        }
    });
}

function claimItem(id) {
    fetch(`https://${GetParentResourceName()}/claimItem`, { 
        method: 'POST', 
        body: JSON.stringify({ id: id }) 
    }).then(resp => resp.json()).then(res => {
        if (res.success) {
            loadMyItems();
        }
    });
}

function cancelListing(id) {
    fetch(`https://${GetParentResourceName()}/cancelListing`, { 
        method: 'POST', 
        body: JSON.stringify({ id: id }) 
    }).then(resp => resp.json()).then(res => {
        if (res.success) {
            loadMyItems();
        }
    });
}

// SELL MODAL
const sellPriceInput = document.getElementById('sell-price');
const expectedPayoutElem = document.getElementById('expected-payout');
const sellCurrencySelect = document.getElementById('sell-currency');

function updateExpectedPayout() {
    const val = parseInt(sellPriceInput.value);
    const currency = sellCurrencySelect.value;
    if (!isNaN(val) && val > 0) {
        const payout = Math.floor(val * (1 - commissionRate));
        expectedPayoutElem.innerText = formatItemCurrency(payout, currency);
    } else {
        if (currency === 'crypto') {
            expectedPayoutElem.innerText = '0 RC';
        } else if (currency === 'blood_money') {
            expectedPayoutElem.innerText = '$0 (Dirty)';
        } else {
            expectedPayoutElem.innerText = '$0';
        }
    }
}

function openSellModal(item) {
    selectedItemToSell = item;
    document.getElementById('modal-item-name').innerText = item.label || item.name;
    document.getElementById('modal-item-max').innerText = `Max: ${item.count}`;
    document.getElementById('sell-amount').max = item.count;
    document.getElementById('sell-amount').value = 1;
    sellPriceInput.value = '';
    sellCurrencySelect.value = 'money';
    expectedPayoutElem.innerText = '$0';
    
    // Automatically pre-select or lock crypto for premium items
    const premiumItems = {
        'hacking_laptop': true,
        'money_laundry_machine': true,
        'drug_table': true,
        'usb_tier3': true,
        'WEAPON_CERAMICPISTOL': true
    };
    if (premiumItems[item.name]) {
        sellCurrencySelect.value = 'crypto';
    }
    
    document.getElementById('sell-modal').classList.add('active');
}

document.getElementById('cancel-sell').addEventListener('click', () => {
    document.getElementById('sell-modal').classList.remove('active');
    selectedItemToSell = null;
});

sellPriceInput.addEventListener('input', updateExpectedPayout);
sellCurrencySelect.addEventListener('change', updateExpectedPayout);

document.getElementById('confirm-sell').addEventListener('click', () => {
    if (!selectedItemToSell) return;

    const amount = parseInt(document.getElementById('sell-amount').value);
    const price = parseInt(sellPriceInput.value);
    const currency = sellCurrencySelect.value;

    if (isNaN(amount) || amount <= 0 || amount > selectedItemToSell.count) return;
    if (isNaN(price) || price <= 0) return;

    fetch(`https://${GetParentResourceName()}/listItem`, { 
        method: 'POST', 
        body: JSON.stringify({ 
            slot: selectedItemToSell.slot,
            amount: amount,
            price: price,
            currency: currency
        }) 
    }).then(resp => resp.json()).then(res => {
        if (res.success) {
            document.getElementById('sell-modal').classList.remove('active');
            selectedItemToSell = null;
            switchTab('my-items'); // Swap to my items to see listing
        }
    });
});
