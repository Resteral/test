window.addEventListener('message', function(event) {
    if (event.data.action === 'openCreator') {
        document.getElementById('creator-container').style.display = 'flex';
    }
});

document.getElementById('create-char').onclick = () => {
    const data = {
        firstname: document.getElementById('firstname').value,
        lastname: document.getElementById('lastname').value,
        birthdate: document.getElementById('birthdate').value,
        specialty: document.getElementById('specialty').value
    };

    if (data.firstname && data.lastname && data.birthdate) {
        // Start Initialization Effect
        document.getElementById('create-char').innerText = 'INITIALIZING...';
        document.getElementById('create-char').disabled = true;

        setTimeout(() => {
            fetch(`https://${GetParentResourceName()}/setupCharacter`, {
                method: 'POST',
                body: JSON.stringify(data)
            });
        }, 2000);
    } else {
        alert('BIOMETRIC_DATA_INCOMPLETE');
    }
};
