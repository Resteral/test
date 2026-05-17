// ZH Beauty Elite: Drawing Engine
const canvas = document.getElementById('beauty-canvas');
const ctx = canvas.getContext('2d');
const colorInput = document.getElementById('brush-color');
let drawing = false;
let currentMode = 'nails';

function setMode(mode) {
    currentMode = mode;
    clearCanvas();
}

function drawHandMockup() {
    ctx.strokeStyle = "rgba(255, 255, 255, 0.2)";
    ctx.lineWidth = 2;
    for (let i = 0; i < 5; i++) {
        ctx.strokeRect(50 + (i * 100), 150, 60, 100);
    }
}

function clearCanvas() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    // Draw context mockup
    ctx.strokeStyle = "rgba(255, 255, 255, 0.2)";
    ctx.lineWidth = 2;
    if (currentMode === 'nails') {
        drawHandMockup();
    } else if (currentMode === 'makeup') {
        ctx.beginPath();
        ctx.arc(300, 200, 100, 0, Math.PI * 2); // Face Mockup
        ctx.stroke();
    }
}

canvas.addEventListener('mousedown', startDrawing);
canvas.addEventListener('mousemove', draw);
canvas.addEventListener('mouseup', stopDrawing);

function startDrawing(e) {
    drawing = true;
    draw(e);
}

function draw(e) {
    if (!drawing) return;
    ctx.lineWidth = 10;
    ctx.lineCap = 'round';
    ctx.strokeStyle = colorInput.value;

    const rect = canvas.getBoundingClientRect();
    ctx.lineTo(e.clientX - rect.left, e.clientY - rect.top);
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(e.clientX - rect.left, e.clientY - rect.top);
}

function stopDrawing() {
    drawing = false;
    ctx.beginPath();
}

function clearNails() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    drawHandMockup();
}

function applyNails() {
    const dataUrl = canvas.toDataURL("image/png");
    fetch(`https://${GetParentResourceName()}/saveBeauty`, {
        method: 'POST',
        body: JSON.stringify({ img: dataUrl, mode: currentMode })
    });
}

function closeApp() {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

window.addEventListener('message', (event) => {
    if (event.data.action === "open") {
        document.body.style.display = "flex";
        clearNails();
    } else if (event.data.action === "close") {
        document.body.style.display = "none";
    }
});
