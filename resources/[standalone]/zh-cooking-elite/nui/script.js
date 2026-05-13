let currentRecipe = null;
let prepProgress = 0;
let isCooking = false;

const recipes = [
    {
        id: 'tactical_steak',
        name: 'TACTICAL_STEAK',
        desc: 'High-protein fuel for syndicate operations.',
        health: '+20 HP',
        armor: '+25 AR',
        ingredients: [
            { name: 'Raw Beef', amount: 1 },
            { name: 'Synthetic Oil', amount: 1 },
            { name: 'Spice Pack', amount: 1 }
        ]
    },
    {
        id: 'syndicate_pizza',
        name: 'SYNDICATE_PIZZA',
        desc: 'Deep-dish fuel for extended urban siege.',
        health: '+10 HP',
        armor: '+50 AR',
        ingredients: [
            { name: 'Dough', amount: 1 },
            { name: 'Meat Blend', amount: 2 },
            { name: 'Cheese', amount: 1 }
        ]
    }
];

window.addEventListener('message', (event) => {
    if (event.data.action === 'openCooking') {
        document.getElementById('cooking-app').style.display = 'flex';
        renderRecipes();
    }
});

function renderRecipes() {
    const container = document.getElementById('recipes-container');
    container.innerHTML = '';
    recipes.forEach(recipe => {
        const el = document.createElement('div');
        el.className = 'recipe-item';
        el.innerHTML = `<h4>${recipe.name}</h4><p style="font-size: 10px; color: var(--text-dim)">${recipe.desc}</p>`;
        el.onclick = () => selectRecipe(recipe);
        container.appendChild(el);
    });
}

function selectRecipe(recipe) {
    currentRecipe = recipe;
    document.getElementById('recipe-focus').style.display = 'block';
    document.getElementById('focus-name').innerText = recipe.name;
    document.getElementById('focus-desc').innerText = recipe.desc;
    document.getElementById('stat-health').innerText = recipe.health;
    document.getElementById('stat-armor').innerText = recipe.armor;

    const ingList = document.getElementById('ingredient-list');
    ingList.innerHTML = '';
    recipe.ingredients.forEach(ing => {
        const li = document.createElement('li');
        li.innerHTML = `<span>${ing.name}</span> <span>x${ing.amount}</span>`;
        ingList.appendChild(li);
    });
}

function startCooking() {
    if (!currentRecipe) return;
    document.getElementById('prep-overlay').style.display = 'flex';
    isCooking = true;
    prepProgress = 0;
    runMinigame();
}

function runMinigame() {
    if (!isCooking) return;
    
    // Rhythm Logic: Player must press space when bar hits certain points or just fast
    window.onkeydown = (e) => {
        if (e.code === 'Space' && isCooking) {
            prepProgress += 5;
            updateProgress();
            
            if (prepProgress >= 100) {
                finishCooking();
            }
        }
    };
}

function updateProgress() {
    document.getElementById('prep-progress').style.width = `${prepProgress}%`;
}

function finishCooking() {
    isCooking = false;
    document.getElementById('prep-overlay').style.display = 'none';
    document.getElementById('cooking-app').style.display = 'none';
    
    fetch(`https://${GetParentResourceName()}/finishCooking`, {
        method: 'POST',
        body: JSON.stringify({ recipeId: currentRecipe.id })
    });
    
    // Close NUI
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

document.onkeyup = (e) => {
    if (e.key === "Escape") {
        document.getElementById('cooking-app').style.display = 'none';
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
    }
};
