window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.type === "updateStatus") {
        if (data.health !== undefined) updateBar("health", data.health);
        if (data.armor !== undefined) updateBar("armor", data.armor);
        if (data.stamina !== undefined) updateBar("stamina", data.stamina);
        if (data.hunger !== undefined) updateBar("hunger", data.hunger);
        if (data.thirst !== undefined) updateBar("thirst", data.thirst);
        
        if (data.postal) {
            const postalElement = document.getElementById('postal-badge') || document.getElementById('postal-text');
            if (postalElement) postalElement.innerText = data.postal;
        }
        if (data.street) {
            const streetElement = document.getElementById('street-name');
            if (streetElement) streetElement.innerText = data.street;
        }
        if (data.zone) {
            const zoneElement = document.getElementById('zone-name');
            if (zoneElement) zoneElement.innerText = data.zone;
        }
    }

    if (data.type === "setTheme") {
        document.body.className = data.theme;
    }

    if (data.type === "setLayout") {
        document.body.classList.remove('layout-standard', 'layout-minimal', 'layout-tactical');
        document.body.classList.add('layout-' + data.layout);
    }
});

function updateBar(id, percent) {
    const element = document.querySelector(`#${id} .bar-fill`);
    const textElement = document.getElementById(`${id}-text`);
    
    if (element) {
        element.style.width = Math.max(0, Math.min(100, percent)) + "%";
    }
    
    if (textElement) {
        textElement.innerText = Math.ceil(percent);
    }
}
