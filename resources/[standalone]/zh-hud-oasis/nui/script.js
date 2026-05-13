window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.type === "updateStatus") {
        if (data.health !== undefined) updateBar("health", data.health);
        if (data.armor !== undefined) updateBar("armor", data.armor);
        if (data.stamina !== undefined) updateBar("stamina", data.stamina);
        if (data.stress !== undefined) updateBar("stress", data.stress);
        
        if (data.postal) {
            document.getElementById('postal-text').innerText = data.postal;
        }
        if (data.street) {
            document.getElementById('street-name').innerText = data.street;
        }
        if (data.zone) {
            document.getElementById('zone-name').innerText = data.zone;
        }
    }

    if (data.type === "setTheme") {
        document.body.className = data.theme;
    }
});

function updateBar(id, percent) {
    const element = document.querySelector(`#${id} .bar-fill`);
    if (element) {
        element.style.width = Math.max(0, Math.min(100, percent)) + "%";
    }
}

document.addEventListener('DOMContentLoaded', () => {
    updateBar("health", 0);
    updateBar("armor", 0);
    updateBar("stamina", 0);
    updateBar("stress", 0);
});
