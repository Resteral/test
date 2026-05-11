// ============================================================================
// ZH-DRUGLAB NUI JavaScript
// Handles all minigames, HUD updates, and NUI ↔ Lua communication
// ============================================================================

// ============================================================================
// NUI MESSAGE LISTENER
// ============================================================================

window.addEventListener('message', (event) => {
    const data = event.data;

    switch (data.action) {
        // Lab HUD
        case 'showLabHUD':
            showLabHUD(data.lab);
            break;
        case 'hideLabHUD':
            hideLabHUD();
            break;
        case 'hideAll':
            hideAll();
            break;

        // Minigames
        case 'startSafecracker':
            startSafecracker(data.difficulty);
            break;
        case 'startChemicalMix':
            startChemicalMix(data.difficulty);
            break;
        case 'startWireCut':
            startWireCut(data.wireCount, data.timeLimit);
            break;
        case 'startTempControl':
            startTempControl(data.duration, data.targetTemp, data.tolerance);
            break;

        // Growing minigame
        case 'startGrowGame':
            startGrowGame(data.barSpeed, data.greenZoneSize, data.rounds);
            break;

        // Harvest minigame
        case 'startHarvestGame':
            startHarvestGame(data.budCount, data.timeLimit);
            break;

        // Effects
        case 'showLootScreen':
            showLootScreen(data.loot);
            break;
        case 'robberyAlert':
            showRobberyAlert(data.labName);
            break;
        case 'harvestEffect':
            showEffect('🌿', `+${data.amount}x Harvested`);
            break;
        case 'processEffect':
            showEffect('⚗️', `+${data.amount}x Processed`);
            break;
        case 'cookEffect':
            showEffect('🔬', `+${data.amount}x Crystal Meth`);
            break;
    }
});

// Escape key to close UI
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        fetch('https://zh-druglab/closeUI', { method: 'POST', body: JSON.stringify({}) });
    }
});

// ============================================================================
// LAB HUD
// ============================================================================

function showLabHUD(labName) {
    const hud = document.getElementById('lab-hud');
    document.getElementById('hud-lab-name').textContent = labName || 'Drug Lab';
    hud.classList.remove('hidden');
}

function hideLabHUD() {
    document.getElementById('lab-hud').classList.add('hidden');
}

function hideAll() {
    document.querySelectorAll('.hidden-toggle').forEach(el => el.classList.add('hidden'));
    document.getElementById('lab-hud').classList.add('hidden');
    document.getElementById('safecracker-overlay').classList.add('hidden');
    document.getElementById('chemical-mix-overlay').classList.add('hidden');
    document.getElementById('wire-cut-overlay').classList.add('hidden');
    document.getElementById('temp-control-overlay').classList.add('hidden');
    document.getElementById('grow-game-overlay').classList.add('hidden');
    document.getElementById('harvest-game-overlay').classList.add('hidden');
    document.getElementById('loot-overlay').classList.add('hidden');
    document.getElementById('robbery-alert').classList.add('hidden');
    document.getElementById('effect-overlay').classList.add('hidden');
}

// ============================================================================
// SAFECRACKER MINIGAME
// A dial-based combination lock: rotate with A/D, confirm with SPACE
// ============================================================================

let safeState = null;

function startSafecracker(difficulty) {
    const overlay = document.getElementById('safecracker-overlay');
    overlay.classList.remove('hidden');

    const solutionLength = difficulty?.solutionLength || 4;
    const duration = difficulty?.duration || 30;

    // Generate random combination
    const combo = [];
    for (let i = 0; i < solutionLength; i++) {
        combo.push(Math.floor(Math.random() * 100));
    }

    safeState = {
        combo: combo,
        currentSlot: 0,
        currentValue: 0,
        timeLeft: duration,
        active: true,
    };

    // Build combo slot display
    const slotsDiv = document.getElementById('combo-slots');
    slotsDiv.innerHTML = '';
    for (let i = 0; i < solutionLength; i++) {
        const slot = document.createElement('div');
        slot.className = 'combo-slot' + (i === 0 ? ' active' : '');
        slot.id = `combo-slot-${i}`;
        slot.textContent = '?';
        slotsDiv.appendChild(slot);
    }

    // Draw dial
    drawDial(0);

    // Start timer
    const timerFill = document.getElementById('timer-fill');
    const timerText = document.getElementById('timer-text');
    timerFill.style.width = '100%';
    timerFill.classList.remove('danger');

    const timerInterval = setInterval(() => {
        if (!safeState || !safeState.active) {
            clearInterval(timerInterval);
            return;
        }

        safeState.timeLeft -= 0.1;
        const pct = (safeState.timeLeft / duration) * 100;
        timerFill.style.width = pct + '%';
        timerText.textContent = Math.ceil(safeState.timeLeft) + 's';

        if (pct < 25) timerFill.classList.add('danger');

        if (safeState.timeLeft <= 0) {
            clearInterval(timerInterval);
            endSafecracker(false);
        }
    }, 100);

    // Key handler
    const keyHandler = (e) => {
        if (!safeState || !safeState.active) {
            document.removeEventListener('keydown', keyHandler);
            return;
        }

        if (e.key === 'a' || e.key === 'A' || e.key === 'ArrowLeft') {
            safeState.currentValue = (safeState.currentValue - 1 + 100) % 100;
            drawDial(safeState.currentValue);
            document.getElementById('dial-number').textContent = safeState.currentValue;
        } else if (e.key === 'd' || e.key === 'D' || e.key === 'ArrowRight') {
            safeState.currentValue = (safeState.currentValue + 1) % 100;
            drawDial(safeState.currentValue);
            document.getElementById('dial-number').textContent = safeState.currentValue;
        } else if (e.key === ' ' || e.key === 'Enter') {
            e.preventDefault();
            // Check if current value matches combo
            const target = safeState.combo[safeState.currentSlot];
            const diff = Math.abs(safeState.currentValue - target);

            if (diff <= 2) {
                // Correct!
                const slot = document.getElementById(`combo-slot-${safeState.currentSlot}`);
                slot.textContent = safeState.currentValue;
                slot.classList.remove('active');
                slot.classList.add('filled');

                safeState.currentSlot++;

                if (safeState.currentSlot >= safeState.combo.length) {
                    // All slots filled - success!
                    clearInterval(timerInterval);
                    document.removeEventListener('keydown', keyHandler);
                    endSafecracker(true);
                } else {
                    // Move to next slot
                    const nextSlot = document.getElementById(`combo-slot-${safeState.currentSlot}`);
                    nextSlot.classList.add('active');
                }
            } else {
                // Wrong - flash the slot red
                const slot = document.getElementById(`combo-slot-${safeState.currentSlot}`);
                slot.style.borderColor = '#ff4444';
                slot.style.background = 'rgba(255, 68, 68, 0.1)';
                setTimeout(() => {
                    slot.style.borderColor = '';
                    slot.style.background = '';
                }, 400);
            }
        }
    };

    document.addEventListener('keydown', keyHandler);
}

function drawDial(value) {
    const canvas = document.getElementById('safe-dial');
    const ctx = canvas.getContext('2d');
    const cx = 150, cy = 150, r = 130;

    ctx.clearRect(0, 0, 300, 300);

    // Draw tick marks
    for (let i = 0; i < 100; i++) {
        const angle = (i / 100) * Math.PI * 2 - Math.PI / 2;
        const inner = i % 10 === 0 ? r - 25 : i % 5 === 0 ? r - 18 : r - 12;
        const outer = r - 5;

        ctx.beginPath();
        ctx.moveTo(cx + Math.cos(angle) * inner, cy + Math.sin(angle) * inner);
        ctx.lineTo(cx + Math.cos(angle) * outer, cy + Math.sin(angle) * outer);
        ctx.strokeStyle = i % 10 === 0 ? '#ffaa00' : 'rgba(255, 255, 255, 0.2)';
        ctx.lineWidth = i % 10 === 0 ? 2 : 1;
        ctx.stroke();

        // Number labels for multiples of 10
        if (i % 10 === 0) {
            const labelR = r - 35;
            ctx.fillStyle = '#888';
            ctx.font = '12px Orbitron';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.fillText(i.toString(), cx + Math.cos(angle) * labelR, cy + Math.sin(angle) * labelR);
        }
    }

    // Draw pointer
    const pointerAngle = (value / 100) * Math.PI * 2 - Math.PI / 2;
    ctx.beginPath();
    ctx.moveTo(cx, cy);
    ctx.lineTo(cx + Math.cos(pointerAngle) * (r - 8), cy + Math.sin(pointerAngle) * (r - 8));
    ctx.strokeStyle = '#ffaa00';
    ctx.lineWidth = 3;
    ctx.lineCap = 'round';
    ctx.stroke();

    // Pointer tip glow
    ctx.beginPath();
    ctx.arc(cx + Math.cos(pointerAngle) * (r - 8), cy + Math.sin(pointerAngle) * (r - 8), 4, 0, Math.PI * 2);
    ctx.fillStyle = '#ffaa00';
    ctx.shadowColor = '#ffaa00';
    ctx.shadowBlur = 10;
    ctx.fill();
    ctx.shadowBlur = 0;
}

function endSafecracker(success) {
    safeState.active = false;
    safeState = null;

    setTimeout(() => {
        document.getElementById('safecracker-overlay').classList.add('hidden');
        fetch('https://zh-druglab/safecrackerResult', {
            method: 'POST',
            body: JSON.stringify({ success: success }),
        });
    }, success ? 800 : 500);
}

// ============================================================================
// CHEMICAL MIXING MINIGAME
// Mix 3 chemicals to match a target color
// ============================================================================

let chemState = null;

function startChemicalMix(difficulty) {
    const overlay = document.getElementById('chemical-mix-overlay');
    overlay.classList.remove('hidden');

    const colors = [
        { r: 255, g: 50, b: 50 },   // Red
        { r: 50, g: 50, b: 255 },    // Blue
        { r: 50, g: 255, b: 50 },    // Green
    ];

    // Generate target by random mixing
    const targetMix = [
        Math.floor(Math.random() * 5) + 1,
        Math.floor(Math.random() * 5) + 1,
        Math.floor(Math.random() * 5) + 1,
    ];

    const targetColor = mixColors(colors, targetMix);

    chemState = {
        colors: colors,
        targetMix: targetMix,
        targetColor: targetColor,
        currentMix: [0, 0, 0],
        maxPerBeaker: 8,
        active: true,
    };

    // Set target color swatch
    document.getElementById('target-color').style.background =
        `rgb(${targetColor.r}, ${targetColor.g}, ${targetColor.b})`;
    updateChemResult();

    // Key handler
    const keyHandler = (e) => {
        if (!chemState || !chemState.active) {
            document.removeEventListener('keydown', keyHandler);
            return;
        }

        if (e.key === '1' && chemState.currentMix[0] < chemState.maxPerBeaker) {
            chemState.currentMix[0]++;
            updateBeaker(0);
            updateChemResult();
        } else if (e.key === '2' && chemState.currentMix[1] < chemState.maxPerBeaker) {
            chemState.currentMix[1]++;
            updateBeaker(1);
            updateChemResult();
        } else if (e.key === '3' && chemState.currentMix[2] < chemState.maxPerBeaker) {
            chemState.currentMix[2]++;
            updateBeaker(2);
            updateChemResult();
        } else if (e.key === 'Enter') {
            document.removeEventListener('keydown', keyHandler);
            endChemicalMix();
        }
    };

    document.addEventListener('keydown', keyHandler);
}

function mixColors(colors, amounts) {
    const total = amounts[0] + amounts[1] + amounts[2];
    if (total === 0) return { r: 128, g: 128, b: 128 };

    return {
        r: Math.round((colors[0].r * amounts[0] + colors[1].r * amounts[1] + colors[2].r * amounts[2]) / total),
        g: Math.round((colors[0].g * amounts[0] + colors[1].g * amounts[1] + colors[2].g * amounts[2]) / total),
        b: Math.round((colors[0].b * amounts[0] + colors[1].b * amounts[1] + colors[2].b * amounts[2]) / total),
    };
}

function updateBeaker(index) {
    const beaker = document.getElementById(`beaker-${index + 1}`);
    const liquid = beaker.querySelector('.beaker-liquid');
    const level = (chemState.currentMix[index] / chemState.maxPerBeaker) * 100;
    liquid.style.setProperty('--level', level + '%');
}

function updateChemResult() {
    if (!chemState) return;
    const result = mixColors(chemState.colors, chemState.currentMix);
    document.getElementById('result-color').style.background =
        `rgb(${result.r}, ${result.g}, ${result.b})`;
}

function endChemicalMix() {
    if (!chemState) return;

    const result = mixColors(chemState.colors, chemState.currentMix);
    const target = chemState.targetColor;

    // Calculate color distance
    const dist = Math.sqrt(
        Math.pow(result.r - target.r, 2) +
        Math.pow(result.g - target.g, 2) +
        Math.pow(result.b - target.b, 2)
    );

    const success = dist < 60; // Tolerance threshold

    chemState.active = false;
    chemState = null;

    setTimeout(() => {
        document.getElementById('chemical-mix-overlay').classList.add('hidden');
        fetch('https://zh-druglab/chemicalMixResult', {
            method: 'POST',
            body: JSON.stringify({ success: success }),
        });
    }, 500);
}

// ============================================================================
// WIRE CUTTING MINIGAME
// Cut wires in the correct sequence based on color hints
// ============================================================================

let wireState = null;

function startWireCut(wireCount, timeLimit) {
    const overlay = document.getElementById('wire-cut-overlay');
    overlay.classList.remove('hidden');

    wireCount = wireCount || 4;
    timeLimit = timeLimit || 15;

    const wireColors = ['#ff4444', '#4444ff', '#44ff44', '#ffaa00', '#ff44ff', '#44ffff'];
    const wireNames = ['Red', 'Blue', 'Green', 'Yellow', 'Pink', 'Cyan'];

    // Create wire order
    const wires = [];
    const correctOrder = [];

    for (let i = 0; i < wireCount; i++) {
        wires.push({
            id: i,
            color: wireColors[i],
            name: wireNames[i],
            cut: false,
        });
        correctOrder.push(i);
    }

    // Shuffle correct order
    for (let i = correctOrder.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [correctOrder[i], correctOrder[j]] = [correctOrder[j], correctOrder[i]];
    }

    wireState = {
        wires: wires,
        correctOrder: correctOrder,
        currentStep: 0,
        timeLeft: timeLimit,
        active: true,
    };

    // Build wire panel
    const panel = document.getElementById('wire-panel');
    panel.innerHTML = '';

    wires.forEach((wire, idx) => {
        const row = document.createElement('div');
        row.className = 'wire-row';
        row.id = `wire-${idx}`;
        row.innerHTML = `
            <div class="wire-color" style="background: ${wire.color}; color: ${wire.color}"></div>
            <div class="wire-label">${wire.name} Wire</div>
            <div class="wire-status">LIVE</div>
        `;
        row.addEventListener('click', () => cutWire(idx));
        panel.appendChild(row);
    });

    // Show hint (reveal first wire to cut)
    updateWireHint();

    // Timer
    const timerFill = document.getElementById('wire-timer-fill');
    const timerText = document.getElementById('wire-timer-text');
    timerFill.style.width = '100%';
    timerFill.classList.remove('danger');

    const timerInterval = setInterval(() => {
        if (!wireState || !wireState.active) {
            clearInterval(timerInterval);
            return;
        }

        wireState.timeLeft -= 0.1;
        const pct = (wireState.timeLeft / timeLimit) * 100;
        timerFill.style.width = pct + '%';
        timerText.textContent = Math.ceil(wireState.timeLeft) + 's';

        if (pct < 25) timerFill.classList.add('danger');

        if (wireState.timeLeft <= 0) {
            clearInterval(timerInterval);
            endWireCut(false);
        }
    }, 100);
}

function cutWire(idx) {
    if (!wireState || !wireState.active) return;

    const expectedIdx = wireState.correctOrder[wireState.currentStep];
    const row = document.getElementById(`wire-${idx}`);

    if (idx === expectedIdx) {
        // Correct wire!
        row.classList.add('cut');
        row.querySelector('.wire-status').textContent = 'CUT ✓';
        wireState.wires[idx].cut = true;
        wireState.currentStep++;

        if (wireState.currentStep >= wireState.correctOrder.length) {
            endWireCut(true);
        } else {
            updateWireHint();
        }
    } else {
        // Wrong wire!
        row.classList.add('wrong');
        row.querySelector('.wire-status').textContent = 'WRONG ✗';
        endWireCut(false);
    }
}

function updateWireHint() {
    if (!wireState) return;
    const nextIdx = wireState.correctOrder[wireState.currentStep];
    const wire = wireState.wires[nextIdx];
    document.getElementById('wire-hint').textContent = `Cut the ${wire.name} wire next`;
}

function endWireCut(success) {
    if (!wireState) return;
    wireState.active = false;
    wireState = null;

    setTimeout(() => {
        document.getElementById('wire-cut-overlay').classList.add('hidden');
        fetch('https://zh-druglab/wireCutResult', {
            method: 'POST',
            body: JSON.stringify({ success: success }),
        });
    }, 600);
}

// ============================================================================
// TEMPERATURE CONTROL MINIGAME
// Keep temperature in the green zone for a duration
// ============================================================================

let tempState = null;

function startTempControl(duration, targetTemp, tolerance) {
    const overlay = document.getElementById('temp-control-overlay');
    overlay.classList.remove('hidden');

    duration = duration || 10;
    targetTemp = targetTemp || 185;
    tolerance = tolerance || 15;

    tempState = {
        currentTemp: 100,
        targetTemp: targetTemp,
        tolerance: tolerance,
        duration: duration,
        timeInZone: 0,
        requiredTime: duration * 0.6, // Must stay 60% of time in zone
        totalTime: 0,
        active: true,
        drift: 0,
    };

    // Set target zone on thermometer
    const targetPct = ((targetTemp - 100) / 200) * 100;
    const tolPct = (tolerance / 200) * 100;
    const targetEl = document.getElementById('thermo-target');
    targetEl.style.bottom = (targetPct - tolPct / 2) + '%';
    targetEl.style.height = tolPct + '%';

    document.getElementById('temp-target-text').textContent = `Target: ${targetTemp}°C (±${tolerance}°)`;

    // Timer
    const timerFill = document.getElementById('temp-timer-fill');
    timerFill.style.width = '100%';

    // Key handler
    const keysDown = {};
    const keyDownHandler = (e) => {
        keysDown[e.key.toLowerCase()] = true;
    };
    const keyUpHandler = (e) => {
        keysDown[e.key.toLowerCase()] = false;
    };
    document.addEventListener('keydown', keyDownHandler);
    document.addEventListener('keyup', keyUpHandler);

    // Game loop
    const gameLoop = setInterval(() => {
        if (!tempState || !tempState.active) {
            clearInterval(gameLoop);
            document.removeEventListener('keydown', keyDownHandler);
            document.removeEventListener('keyup', keyUpHandler);
            return;
        }

        // Random drift
        tempState.drift += (Math.random() - 0.5) * 3;
        tempState.drift = Math.max(-5, Math.min(5, tempState.drift));

        // Player input
        if (keysDown['w'] || keysDown['arrowup']) {
            tempState.currentTemp += 2;
        }
        if (keysDown['s'] || keysDown['arrowdown']) {
            tempState.currentTemp -= 2;
        }

        // Apply drift
        tempState.currentTemp += tempState.drift * 0.1;

        // Natural cooling
        tempState.currentTemp -= 0.3;

        // Clamp
        tempState.currentTemp = Math.max(100, Math.min(300, tempState.currentTemp));

        // Check if in target zone
        const inZone = Math.abs(tempState.currentTemp - tempState.targetTemp) <= tempState.tolerance;
        if (inZone) {
            tempState.timeInZone += 0.05;
        }

        tempState.totalTime += 0.05;

        // Update display
        const tempPct = ((tempState.currentTemp - 100) / 200) * 100;
        document.getElementById('thermo-fill').style.height = tempPct + '%';

        const tempDisplay = document.getElementById('temp-current');
        tempDisplay.textContent = Math.round(tempState.currentTemp) + '°C';
        tempDisplay.style.color = inZone ? '#00ffa3' : '#ff4444';

        const timePct = (1 - tempState.totalTime / duration) * 100;
        timerFill.style.width = Math.max(0, timePct) + '%';
        if (timePct < 25) timerFill.classList.add('danger');

        // Check end condition
        if (tempState.totalTime >= duration) {
            clearInterval(gameLoop);
            document.removeEventListener('keydown', keyDownHandler);
            document.removeEventListener('keyup', keyUpHandler);
            endTempControl(tempState.timeInZone >= tempState.requiredTime);
        }
    }, 50);
}

function endTempControl(success) {
    if (!tempState) return;
    tempState.active = false;
    tempState = null;

    setTimeout(() => {
        document.getElementById('temp-control-overlay').classList.add('hidden');
        fetch('https://zh-druglab/tempControlResult', {
            method: 'POST',
            body: JSON.stringify({ success: success }),
        });
    }, 500);
}

// ============================================================================
// LOOT SCREEN
// ============================================================================

function showLootScreen(loot) {
    const overlay = document.getElementById('loot-overlay');
    const itemsDiv = document.getElementById('loot-items');
    itemsDiv.innerHTML = '';

    if (loot && loot.length > 0) {
        loot.forEach((item, index) => {
            const div = document.createElement('div');
            div.className = 'loot-item';
            div.style.animationDelay = (index * 0.15) + 's';
            div.innerHTML = `
                <span class="loot-item-name">${item.label || item.item}</span>
                <span class="loot-item-amount">x${item.amount}</span>
            `;
            itemsDiv.appendChild(div);
        });
    } else {
        itemsDiv.innerHTML = '<div style="text-align:center;color:#888;padding:20px;">Nothing found...</div>';
    }

    overlay.classList.remove('hidden');

    document.getElementById('loot-close').onclick = () => {
        overlay.classList.add('hidden');
        fetch('https://zh-druglab/closeUI', { method: 'POST', body: JSON.stringify({}) });
    };
}

// ============================================================================
// ROBBERY ALERT
// ============================================================================

function showRobberyAlert(labName) {
    const alert = document.getElementById('robbery-alert');
    document.getElementById('alert-lab-name').textContent = labName || '';
    alert.classList.remove('hidden');

    setTimeout(() => {
        alert.classList.add('hidden');
    }, 4000);
}

// ============================================================================
// GROWING MINIGAME: Water Timing
// A bar bounces left-right, press SPACE when marker is in the green zone
// ============================================================================

let growState = null;

function startGrowGame(barSpeed, greenZoneSize, rounds) {
    const overlay = document.getElementById('grow-game-overlay');
    overlay.classList.remove('hidden');

    barSpeed = barSpeed || 2.0;
    greenZoneSize = greenZoneSize || 0.2;
    rounds = rounds || 2;

    // Random green zone position
    const greenStart = Math.random() * (1 - greenZoneSize);

    growState = {
        barSpeed: barSpeed,
        greenStart: greenStart,
        greenEnd: greenStart + greenZoneSize,
        greenZoneSize: greenZoneSize,
        rounds: rounds,
        currentRound: 1,
        markerPos: 0.0,
        direction: 1,
        active: true,
        waitingForInput: false,
    };

    document.getElementById('grow-current-round').textContent = '1';
    document.getElementById('grow-total-rounds').textContent = rounds;
    document.getElementById('grow-result-display').classList.add('hidden');

    // Position green zone
    const greenZone = document.getElementById('grow-green-zone');
    greenZone.style.left = (greenStart * 100) + '%';
    greenZone.style.width = (greenZoneSize * 100) + '%';

    // Position marker at start
    const marker = document.getElementById('grow-marker');
    marker.style.left = '0%';
    marker.style.background = '#ffffff';

    // Game loop
    let lastTime = performance.now();
    const animLoop = (now) => {
        if (!growState || !growState.active) return;

        const dt = (now - lastTime) / 1000;
        lastTime = now;

        // Move marker
        growState.markerPos += growState.direction * growState.barSpeed * dt;
        if (growState.markerPos >= 1.0) {
            growState.markerPos = 1.0;
            growState.direction = -1;
        } else if (growState.markerPos <= 0.0) {
            growState.markerPos = 0.0;
            growState.direction = 1;
        }

        marker.style.left = (growState.markerPos * 100) + '%';

        requestAnimationFrame(animLoop);
    };
    requestAnimationFrame(animLoop);

    // Key handler
    const keyHandler = (e) => {
        if (!growState || !growState.active) {
            document.removeEventListener('keydown', keyHandler);
            return;
        }

        if (e.key === ' ' || e.code === 'Space') {
            e.preventDefault();

            // Check if marker is in green zone
            const pos = growState.markerPos;
            const inZone = pos >= growState.greenStart && pos <= growState.greenEnd;

            const resultDisplay = document.getElementById('grow-result-display');
            const resultText = document.getElementById('grow-result-text');
            const markerEl = document.getElementById('grow-marker');

            if (inZone) {
                // Success for this round
                markerEl.style.background = '#00ffa3';
                resultText.textContent = 'NICE!';
                resultText.style.color = '#00ffa3';
                resultDisplay.classList.remove('hidden');

                growState.currentRound++;

                if (growState.currentRound > growState.rounds) {
                    // All rounds complete - win!
                    growState.active = false;
                    document.removeEventListener('keydown', keyHandler);

                    setTimeout(() => {
                        overlay.classList.add('hidden');
                        fetch('https://zh-druglab/growGameResult', {
                            method: 'POST',
                            body: JSON.stringify({ success: true }),
                        });
                    }, 600);
                } else {
                    // Next round with new green zone position
                    setTimeout(() => {
                        if (!growState) return;
                        resultDisplay.classList.add('hidden');
                        document.getElementById('grow-current-round').textContent = growState.currentRound;

                        // New random green zone
                        const newGreenStart = Math.random() * (1 - growState.greenZoneSize);
                        growState.greenStart = newGreenStart;
                        growState.greenEnd = newGreenStart + growState.greenZoneSize;

                        const greenZone = document.getElementById('grow-green-zone');
                        greenZone.style.left = (newGreenStart * 100) + '%';
                        greenZone.style.width = (growState.greenZoneSize * 100) + '%';

                        markerEl.style.background = '#ffffff';

                        // Speed up slightly each round
                        growState.barSpeed += 0.3;
                    }, 400);
                }
            } else {
                // Failed - missed the green zone
                markerEl.style.background = '#ff4444';
                resultText.textContent = 'MISS!';
                resultText.style.color = '#ff4444';
                resultDisplay.classList.remove('hidden');

                growState.active = false;
                document.removeEventListener('keydown', keyHandler);

                setTimeout(() => {
                    overlay.classList.add('hidden');
                    fetch('https://zh-druglab/growGameResult', {
                        method: 'POST',
                        body: JSON.stringify({ success: false }),
                    });
                }, 800);
            }
        }
    };

    document.addEventListener('keydown', keyHandler);
}

// ============================================================================
// HARVEST MINIGAME: Pick the Buds
// Glowing buds appear on a plant drawing — click them before time runs out
// ============================================================================

let harvestState = null;

function startHarvestGame(budCount, timeLimit) {
    const overlay = document.getElementById('harvest-game-overlay');
    overlay.classList.remove('hidden');

    budCount = budCount || 5;
    timeLimit = timeLimit || 12;

    const canvas = document.getElementById('harvest-canvas');
    const ctx = canvas.getContext('2d');
    const W = 350, H = 350;

    // Generate random bud positions around a plant shape
    const buds = [];
    for (let i = 0; i < budCount; i++) {
        const angle = (Math.PI * 2 * i / budCount) - Math.PI / 2 + (Math.random() - 0.5) * 0.5;
        const dist = 60 + Math.random() * 50;
        buds.push({
            x: W / 2 + Math.cos(angle) * dist,
            y: H / 2 - 30 + Math.sin(angle) * dist * 0.7,
            radius: 14 + Math.random() * 6,
            picked: false,
            glow: Math.random() * Math.PI * 2,
        });
    }

    harvestState = {
        buds: buds,
        picked: 0,
        target: budCount,
        timeLeft: timeLimit,
        active: true,
    };

    document.getElementById('harvest-picked').textContent = '0';
    document.getElementById('harvest-target').textContent = budCount;

    const timerFill = document.getElementById('harvest-timer-fill');
    const timerText = document.getElementById('harvest-timer-text');
    timerFill.style.width = '100%';
    timerFill.classList.remove('danger');

    // Timer
    const timerInterval = setInterval(() => {
        if (!harvestState || !harvestState.active) {
            clearInterval(timerInterval);
            return;
        }
        harvestState.timeLeft -= 0.1;
        const pct = (harvestState.timeLeft / timeLimit) * 100;
        timerFill.style.width = pct + '%';
        timerText.textContent = Math.ceil(harvestState.timeLeft) + 's';
        if (pct < 25) timerFill.classList.add('danger');
        if (harvestState.timeLeft <= 0) {
            clearInterval(timerInterval);
            endHarvestGame(false);
        }
    }, 100);

    // Draw loop
    let animFrame;
    const draw = () => {
        if (!harvestState || !harvestState.active) return;
        ctx.clearRect(0, 0, W, H);

        // Draw stem
        ctx.strokeStyle = '#2d6b30';
        ctx.lineWidth = 6;
        ctx.beginPath();
        ctx.moveTo(W / 2, H - 30);
        ctx.quadraticCurveTo(W / 2 - 20, H / 2 + 30, W / 2, H / 2 - 60);
        ctx.quadraticCurveTo(W / 2 + 15, H / 2 - 100, W / 2, H / 2 - 120);
        ctx.stroke();

        // Draw leaves
        const leafPositions = [
            { x: W / 2 - 30, y: H / 2 + 10, angle: -0.5 },
            { x: W / 2 + 25, y: H / 2 - 10, angle: 0.4 },
            { x: W / 2 - 20, y: H / 2 - 50, angle: -0.3 },
            { x: W / 2 + 18, y: H / 2 - 70, angle: 0.6 },
            { x: W / 2 - 10, y: H / 2 - 90, angle: -0.7 },
            { x: W / 2 + 10, y: H / 2 - 100, angle: 0.2 },
        ];

        leafPositions.forEach(l => {
            ctx.save();
            ctx.translate(l.x, l.y);
            ctx.rotate(l.angle);
            ctx.fillStyle = '#3a8a3d';
            ctx.beginPath();
            ctx.ellipse(0, 0, 22, 8, 0, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = '#2d6b30';
            ctx.lineWidth = 1;
            ctx.beginPath();
            ctx.moveTo(-20, 0);
            ctx.lineTo(20, 0);
            ctx.stroke();
            ctx.restore();
        });

        // Draw buds
        const now = performance.now() / 1000;
        harvestState.buds.forEach((bud, i) => {
            if (bud.picked) {
                // Picked bud - faded
                ctx.globalAlpha = 0.2;
                ctx.fillStyle = '#4CAF50';
                ctx.beginPath();
                ctx.arc(bud.x, bud.y, bud.radius * 0.7, 0, Math.PI * 2);
                ctx.fill();
                ctx.globalAlpha = 1;
                return;
            }

            // Glow pulse
            const glowSize = Math.sin(now * 3 + bud.glow) * 4 + 4;
            const gradient = ctx.createRadialGradient(bud.x, bud.y, 0, bud.x, bud.y, bud.radius + glowSize);
            gradient.addColorStop(0, 'rgba(76, 175, 80, 0.9)');
            gradient.addColorStop(0.6, 'rgba(76, 175, 80, 0.4)');
            gradient.addColorStop(1, 'rgba(76, 175, 80, 0)');
            ctx.fillStyle = gradient;
            ctx.beginPath();
            ctx.arc(bud.x, bud.y, bud.radius + glowSize, 0, Math.PI * 2);
            ctx.fill();

            // Bud body
            ctx.fillStyle = '#4CAF50';
            ctx.beginPath();
            ctx.arc(bud.x, bud.y, bud.radius, 0, Math.PI * 2);
            ctx.fill();

            // Bud highlight
            ctx.fillStyle = 'rgba(255,255,255,0.2)';
            ctx.beginPath();
            ctx.arc(bud.x - 3, bud.y - 3, bud.radius * 0.5, 0, Math.PI * 2);
            ctx.fill();

            // Number
            ctx.fillStyle = '#ffffff';
            ctx.font = 'bold 12px Orbitron';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.fillText((i + 1).toString(), bud.x, bud.y);
        });

        animFrame = requestAnimationFrame(draw);
    };
    draw();

    // Click handler
    const clickHandler = (e) => {
        if (!harvestState || !harvestState.active) return;

        const rect = canvas.getBoundingClientRect();
        const scaleX = W / rect.width;
        const scaleY = H / rect.height;
        const mx = (e.clientX - rect.left) * scaleX;
        const my = (e.clientY - rect.top) * scaleY;

        harvestState.buds.forEach((bud) => {
            if (bud.picked) return;
            const dx = mx - bud.x;
            const dy = my - bud.y;
            if (dx * dx + dy * dy <= (bud.radius + 5) * (bud.radius + 5)) {
                bud.picked = true;
                harvestState.picked++;
                document.getElementById('harvest-picked').textContent = harvestState.picked;

                if (harvestState.picked >= harvestState.target) {
                    harvestState.active = false;
                    cancelAnimationFrame(animFrame);
                    clearInterval(timerInterval);
                    canvas.removeEventListener('click', clickHandler);
                    endHarvestGame(true);
                }
            }
        });
    };

    canvas.addEventListener('click', clickHandler);
}

function endHarvestGame(success) {
    if (!harvestState) return;
    harvestState.active = false;
    harvestState = null;

    setTimeout(() => {
        document.getElementById('harvest-game-overlay').classList.add('hidden');
        fetch('https://zh-druglab/harvestGameResult', {
            method: 'POST',
            body: JSON.stringify({ success: success }),
        });
    }, success ? 800 : 500);
}

// ============================================================================
// EFFECT OVERLAY (floating text feedback)
// ============================================================================

function showEffect(icon, text) {
    const overlay = document.getElementById('effect-overlay');
    document.getElementById('effect-icon').textContent = icon;
    document.getElementById('effect-text').textContent = text;

    overlay.classList.remove('hidden');
    // Reset animation
    overlay.style.animation = 'none';
    overlay.offsetHeight; // Trigger reflow
    overlay.style.animation = '';

    setTimeout(() => {
        overlay.classList.add('hidden');
    }, 2000);
}
