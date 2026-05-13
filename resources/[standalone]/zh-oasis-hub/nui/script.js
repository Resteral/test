window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'openHub') {
        document.getElementById('oasis-app').style.display = 'flex';
        updateStats(data.payload);
    }
});

function showTab(tabId) {
    // Switch Navigation
    document.querySelectorAll('.nav-item').forEach(item => {
        item.classList.remove('active');
        if (item.innerText.toLowerCase().includes(tabId)) {
            item.classList.add('active');
        }
    });

    // Switch Content
    document.querySelectorAll('.tab-content').forEach(tab => {
        tab.classList.remove('active');
    });
    document.getElementById(`tab-${tabId}`).classList.add('active');
}

function updateStats(payload) {
    if (!payload) return;
    document.getElementById('player-name').innerText = payload.name.toUpperCase();
    document.getElementById('player-rep').innerText = payload.rep.toLocaleString();
    document.getElementById('stat-money').innerText = `$${payload.money.toLocaleString()}`;
    document.getElementById('stat-turfs').innerText = payload.turfs;
}

document.onkeyup = (e) => {
    if (e.key === "Escape") {
        document.getElementById('oasis-app').style.display = 'none';
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
    }
};
