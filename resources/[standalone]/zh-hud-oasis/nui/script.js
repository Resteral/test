window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.type === "updateStatus") {
        if (data.hunger !== undefined) updateBar("hunger", data.hunger);
        if (data.thirst !== undefined) updateBar("thirst", data.thirst);
        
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
        document.body.classList.remove("theme-standard", "theme-azure", "theme-crimson", "theme-emerald");
        document.body.classList.add(data.theme);
    }

    if (data.type === "setLayout") {
        document.body.classList.remove("layout-standard", "layout-minimal", "layout-tactical");
        document.body.classList.add("layout-" + data.layout);
    }
});

function updateBar(id, percent) {
    const element = document.querySelector(`#${id} .bar-fill`);
    if (element) {
        element.style.width = Math.max(0, Math.min(100, percent)) + "%";
    }
}

document.addEventListener('DOMContentLoaded', () => {
    updateBar("hunger", 100);
    updateBar("thirst", 100);
});
