document.addEventListener('DOMContentLoaded', () => {
    const app = document.getElementById('app');
    const imageUrlInput = document.getElementById('imageUrl');
    const textureNameInput = document.getElementById('textureName');
    const applyBtn = document.getElementById('applyBtn');
    const closeBtn = document.getElementById('closeBtn');

    window.addEventListener('message', (event) => {
        if (event.data.action === 'open') {
            app.style.display = 'flex';
        }
    });

    function closeUI() {
        app.style.display = 'none';
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            body: JSON.stringify({})
        });
    }

    closeBtn.addEventListener('click', closeUI);

    applyBtn.addEventListener('click', () => {
        const url = imageUrlInput.value;
        const texture = textureNameInput.value;

        if (url && texture) {
            fetch(`https://${GetParentResourceName()}/applyGraphic`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    url: url,
                    textureName: texture
                })
            });
            closeUI();
        }
    });

    document.addEventListener('keyup', (e) => {
        if (e.key === 'Escape') {
            closeUI();
        }
    });
});
