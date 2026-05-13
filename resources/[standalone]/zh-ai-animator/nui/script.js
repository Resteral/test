window.addEventListener('message', function(event) {
    if (event.data.type === 'show') {
        document.getElementById('app').classList.remove('hidden');
    }
});

document.getElementById('generate-btn').addEventListener('click', function() {
    const prompt = document.getElementById('prompt-input').value;
    if (prompt.trim() !== "") {
        fetch(`https://${GetParentResourceName()}/startAnimation`, {
            method: 'POST',
            body: JSON.stringify({ prompt: prompt })
        });
        document.getElementById('app').classList.add('hidden');
    }
});

document.getElementById('close-btn').addEventListener('click', function() {
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        body: JSON.stringify({})
    });
    document.getElementById('app').classList.add('hidden');
});

// ESC key to close
window.addEventListener('keydown', function(event) {
    if (event.key === "Escape") {
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            body: JSON.stringify({})
        });
        document.getElementById('app').classList.add('hidden');
    }
});
