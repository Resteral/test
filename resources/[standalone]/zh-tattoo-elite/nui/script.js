// ZH Tattoo Elite: Drawing Logic
const canvas = document.getElementById('tattoo-canvas');
const ctx = canvas.getContext('2d');
let drawing = false;

canvas.addEventListener('mousedown', startDrawing);
canvas.addEventListener('mousemove', draw);
canvas.addEventListener('mouseup', stopDrawing);

function startDrawing(e) {
    drawing = true;
    draw(e);
}

function draw(e) {
    if (!drawing) return;
    ctx.lineWidth = 4;
    ctx.lineCap = 'round';
    ctx.strokeStyle = '#000000';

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

function clearCanvas() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
}

function applyTattoo() {
    const dataUrl = canvas.toDataURL("image/png");
    fetch(`https://${GetParentResourceName()}/saveTattoo`, {
        method: 'POST',
        body: JSON.stringify({ img: dataUrl })
    });
}

function closeApp() {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

window.addEventListener('message', (event) => {
    if (event.data.action === "open") {
        document.body.style.display = "flex";
        clearCanvas();
    } else if (event.data.action === "close") {
        document.body.style.display = "none";
    }
});
