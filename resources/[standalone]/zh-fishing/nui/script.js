const TIER_ICONS = { 0:'🥾', 1:'🐟', 2:'🐠', 3:'🦈', 4:'🌟' };
const TIER_LABELS = { 0:'JUNK', 1:'COMMON', 2:'UNCOMMON', 3:'RARE', 4:'LEGENDARY' };

window.addEventListener('message', (e) => {
    const d = e.data;
    if (d.action === 'showFishing') handleState(d);
    if (d.action === 'updateReel') updateReel(d);
    if (d.action === 'hideFishing') hide();
});

function handleState(d) {
    document.getElementById('fishing-ui').style.display = 'flex';
    document.getElementById('bite-alert').style.display = 'none';
    document.getElementById('reel-ui').style.display = 'none';
    document.getElementById('catch-result').style.display = 'none';

    const stateLabel = document.getElementById('state-label');

    if (d.state === 'waiting') {
        stateLabel.innerText = 'LINE_IN_WATER // WAITING...';
    }
    else if (d.state === 'bite') {
        stateLabel.innerText = 'FISH_DETECTED';
        document.getElementById('bite-alert').style.display = 'block';
    }
    else if (d.state === 'reeling') {
        stateLabel.innerText = 'REELING // ' + (d.fishName || 'UNKNOWN').toUpperCase();
        document.getElementById('fish-name-label').innerText = d.fishName || 'Unknown';
        document.getElementById('reel-ui').style.display = 'flex';
    }
    else if (d.state === 'caught' && d.fish) {
        stateLabel.innerText = 'CATCH_CONFIRMED';
        document.getElementById('catch-icon').innerText = TIER_ICONS[d.fish.tier] || '🐟';
        document.getElementById('catch-name').innerText = d.fish.name || 'Fish';
        document.getElementById('catch-tier').innerText = TIER_LABELS[d.fish.tier] || '';
        document.getElementById('catch-result').style.display = 'block';
    }
    else if (d.state === 'missed') {
        stateLabel.innerText = 'FISH_ESCAPED // TOO_SLOW';
    }
    else if (d.state === 'snapped') {
        stateLabel.innerText = 'LINE_SNAPPED // FISH_LOST';
    }
}

function updateReel(d) {
    const tensionBar = document.getElementById('tension-bar');
    const progressBar = document.getElementById('progress-bar');
    if (tensionBar) tensionBar.style.width = (Math.min(1, d.tension) * 100) + '%';
    if (progressBar) progressBar.style.width = (Math.min(1, d.progress) * 100) + '%';
}

function hide() {
    document.getElementById('fishing-ui').style.display = 'none';
}
