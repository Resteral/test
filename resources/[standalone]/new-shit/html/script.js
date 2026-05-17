// ============================================
// PICKING MINIGAME - NUI Script
// ============================================

const MINIGAME = {
    active: false,
    rounds: 3,
    currentRound: 0,
    speed: 2.0,
    barPosition: 0,      // 0 to 100
    barDirection: 1,      // 1 = right, -1 = left
    animFrame: null,
    lastTime: 0,
    score: 0,
    results: [],

    // Zone positions (percentage from left of bar)
    zones: {
        ok:      { start: 30, end: 70 },
        good:    { start: 37, end: 63 },
        perfect: { start: 44, end: 56 },
    }
};

// Listen for NUI messages from client
window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'startMinigame') {
        startMinigame(data.data);
    }
});

function startMinigame(config) {
    MINIGAME.active = true;
    MINIGAME.rounds = config.rounds || 3;
    MINIGAME.speed = config.speed || 2.0;
    MINIGAME.currentRound = 0;
    MINIGAME.score = 0;
    MINIGAME.results = [];
    MINIGAME.barPosition = 0;
    MINIGAME.barDirection = 1;

    document.getElementById('minigame-container').classList.remove('hidden');
    document.getElementById('score-display').textContent = 'Score: 0';
    updateRoundDisplay();

    // Start animation
    MINIGAME.lastTime = performance.now();
    MINIGAME.animFrame = requestAnimationFrame(gameLoop);
}

function gameLoop(timestamp) {
    if (!MINIGAME.active) return;

    const dt = (timestamp - MINIGAME.lastTime) / 1000;
    MINIGAME.lastTime = timestamp;

    // Move bar
    MINIGAME.barPosition += MINIGAME.barDirection * MINIGAME.speed * 60 * dt;

    // Bounce
    if (MINIGAME.barPosition >= 100) {
        MINIGAME.barPosition = 100;
        MINIGAME.barDirection = -1;
    } else if (MINIGAME.barPosition <= 0) {
        MINIGAME.barPosition = 0;
        MINIGAME.barDirection = 1;
    }

    // Update visual
    const bar = document.getElementById('moving-bar');
    bar.style.left = MINIGAME.barPosition + '%';

    MINIGAME.animFrame = requestAnimationFrame(gameLoop);
}

// Listen for E key press
document.addEventListener('keydown', (event) => {
    if (!MINIGAME.active) return;

    if (event.key === 'e' || event.key === 'E') {
        attemptHit();
    }

    // Escape to close
    if (event.key === 'Escape') {
        cancelMinigame();
    }
});

function attemptHit() {
    const pos = MINIGAME.barPosition;
    const zones = MINIGAME.zones;

    let result;
    let points;

    if (pos >= zones.perfect.start && pos <= zones.perfect.end) {
        result = 'perfect';
        points = 3;
    } else if (pos >= zones.good.start && pos <= zones.good.end) {
        result = 'good';
        points = 2;
    } else if (pos >= zones.ok.start && pos <= zones.ok.end) {
        result = 'ok';
        points = 1;
    } else {
        result = 'miss';
        points = 0;
    }

    MINIGAME.results.push(result);
    MINIGAME.score += points;
    MINIGAME.currentRound++;

    // Visual feedback
    const bar = document.getElementById('moving-bar');
    const container = document.querySelector('.minigame-bar-container');

    bar.className = 'moving-bar hit-' + result;
    container.classList.add('flash-' + (result === 'miss' ? 'miss' : 'perfect'));

    setTimeout(() => {
        bar.className = 'moving-bar';
        container.classList.remove('flash-perfect', 'flash-miss');
    }, 300);

    // Update score
    document.getElementById('score-display').textContent = 'Score: ' + MINIGAME.score;

    // Send round result to client
    fetch(`https://${GetParentResourceName()}/minigameRound`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ result: result })
    });

    // Check if done
    if (MINIGAME.currentRound >= MINIGAME.rounds) {
        setTimeout(() => endMinigame(), 500);
    } else {
        updateRoundDisplay();
        // Speed up slightly each round
        MINIGAME.speed += 0.3;
    }
}

function updateRoundDisplay() {
    document.getElementById('round-display').textContent =
        `Round ${MINIGAME.currentRound + 1}/${MINIGAME.rounds}`;
}

function endMinigame() {
    MINIGAME.active = false;
    cancelAnimationFrame(MINIGAME.animFrame);

    document.getElementById('minigame-container').classList.add('hidden');

    fetch(`https://${GetParentResourceName()}/minigameComplete`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ results: MINIGAME.results, score: MINIGAME.score })
    });
}

function cancelMinigame() {
    MINIGAME.active = false;
    cancelAnimationFrame(MINIGAME.animFrame);

    document.getElementById('minigame-container').classList.add('hidden');

    fetch(`https://${GetParentResourceName()}/closeMinigame`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

function GetParentResourceName() {
    return window.GetParentResourceName ? GetParentResourceName() : 'new-shit';
}
