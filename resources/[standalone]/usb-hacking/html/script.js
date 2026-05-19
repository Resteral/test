// ============================================
// USB HACKING MINIGAME LOGIC
// ============================================

let currentDifficulty = 1;
let currentGameType = '';

// --- Number Sequence Game State ---
let numLevel = 1;
let numTotalLevels = 3;
let currentSequence = '';
let sequenceLength = 4;
let showTime = 3000; // ms
let gameTimer = null;
let timeLeft = 0;

// ============================================
// NUI MESSAGE HANDLER
// ============================================
window.addEventListener('message', (event) => {
    const data = event.data;
    
    if (data.action === 'startHack') {
        document.getElementById('app').classList.remove('hidden');
        startGame(data.gameType, data.difficulty);
    }
});

// ============================================
// MAIN GAME CONTROLLER
// ============================================
function startGame(type, diff) {
    currentGameType = type;
    currentDifficulty = diff;
    
    hideAllScreens();
    showScreen('boot-screen');
    
    playBootSequence(() => {
        if (type === 'number_sequence') {
            initNumberGame();
        }
    });
}

function endGame(success) {
    hideAllScreens();
    
    fetch(`https://${GetParentResourceName()}/hackResult`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ success: success })
    });
    
    setTimeout(() => {
        document.getElementById('app').classList.add('hidden');
    }, 500);
}

// Close button
document.getElementById('close-btn').addEventListener('click', () => {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
    document.getElementById('app').classList.add('hidden');
});

// Escape key to close
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
        document.getElementById('app').classList.add('hidden');
    }
});

// ============================================
// UI HELPERS
// ============================================
function hideAllScreens() {
    document.querySelectorAll('.screen').forEach(s => s.classList.add('hidden'));
}

function showScreen(id) {
    document.getElementById(id).classList.remove('hidden');
}

// ============================================
// BOOT SEQUENCE
// ============================================
function playBootSequence(callback) {
    const bootText = document.getElementById('boot-text');
    bootText.innerHTML = '';
    
    const lines = [
        "Initializing USB protocol...",
        "Bypassing primary firewall...",
        "Establishing secure connection to mainframe...",
        "Accessing memory banks...",
        "Injecting payload...",
        "WARNING: Intrusion detected.",
        "Commencing manual override sequence..."
    ];
    
    let i = 0;
    const interval = setInterval(() => {
        if (i < lines.length) {
            bootText.innerHTML += lines[i] + "<br>";
            i++;
        } else {
            clearInterval(interval);
            setTimeout(() => {
                callback();
            }, 800);
        }
    }, 200);
}

// ============================================
// NUMBER SEQUENCE GAME
// ============================================
function initNumberGame() {
    hideAllScreens();
    showScreen('number-game');
    
    numLevel = 1;
    numTotalLevels = 2 + currentDifficulty; // Diff 1: 3 levels, Diff 3: 5 levels
    sequenceLength = 3 + currentDifficulty; // Diff 1: 4 nums, Diff 3: 6 nums
    showTime = Math.max(1000, 4000 - (currentDifficulty * 500)); 
    
    document.getElementById('num-total-levels').textContent = numTotalLevels;
    
    startNumberLevel();
}

function startNumberLevel() {
    document.getElementById('num-level').textContent = numLevel;
    document.getElementById('num-feedback').innerHTML = '';
    document.getElementById('num-input-container').classList.add('hidden');
    const display = document.getElementById('num-display');
    
    // Generate Sequence
    currentSequence = '';
    for(let i=0; i<sequenceLength; i++) {
        currentSequence += Math.floor(Math.random() * 10).toString();
    }
    
    display.textContent = currentSequence;
    
    // Hide after showTime
    setTimeout(() => {
        display.textContent = '?'.repeat(sequenceLength);
        document.getElementById('num-input-container').classList.remove('hidden');
        document.getElementById('num-input').value = '';
        document.getElementById('num-input').focus();
        
        // Start input timer
        startNumberTimer();
    }, showTime);
}

function startNumberTimer() {
    timeLeft = 10; // 10 seconds to input
    updateTimerDisplay();
    
    clearInterval(gameTimer);
    gameTimer = setInterval(() => {
        timeLeft--;
        updateTimerDisplay();
        
        if (timeLeft <= 0) {
            clearInterval(gameTimer);
            handleNumberSubmit(true); // timeout
        }
    }, 1000);
}

function updateTimerDisplay() {
    document.getElementById('num-time').textContent = `00:${timeLeft.toString().padStart(2, '0')}`;
}

document.getElementById('num-submit').addEventListener('click', () => handleNumberSubmit(false));
document.getElementById('num-input').addEventListener('keypress', (e) => {
    if (e.key === 'Enter') handleNumberSubmit(false);
});

function handleNumberSubmit(isTimeout) {
    clearInterval(gameTimer);
    const input = document.getElementById('num-input').value;
    const feedback = document.getElementById('num-feedback');
    document.getElementById('num-input-container').classList.add('hidden');
    
    if (isTimeout || input !== currentSequence) {
        // FAIL
        feedback.className = 'feedback error';
        feedback.textContent = 'ACCESS DENIED - OVERRIDE FAILED';
        setTimeout(() => endGame(false), 2000);
    } else {
        // PASS
        feedback.className = 'feedback success';
        feedback.textContent = 'SEQUENCE ACCEPTED';
        
        if (numLevel >= numTotalLevels) {
            // FULL WIN
            setTimeout(() => {
                feedback.textContent = 'SYSTEM OVERRIDDEN. ROOT ACCESS GRANTED.';
                setTimeout(() => endGame(true), 2000);
            }, 1000);
        } else {
            // NEXT LEVEL
            numLevel++;
            sequenceLength++; // gets harder
            setTimeout(startNumberLevel, 1500);
        }
    }
}