const input = document.getElementById('cmd-input');
const output = document.getElementById('output');
const container = document.getElementById('laptop-container');

window.addEventListener('message', (event) => {
    if (event.data.action === 'openLaptop') {
        container.style.display = 'block';
        input.focus();
    }
});

input.onkeydown = (e) => {
    if (e.key === 'Enter') {
        const cmd = input.value.toLowerCase().trim();
        processCommand(cmd);
        input.value = '';
    } else if (e.key === 'Escape') {
        closeLaptop();
    }
};

function print(text, type = '') {
    const div = document.createElement('div');
    div.innerHTML = text;
    if (type) div.className = type;
    output.appendChild(div);
    output.scrollTop = output.scrollHeight;
}

function processCommand(cmd) {
    print(`<span class="prompt">root@nexus:~$</span> ${cmd}`);
    
    if (cmd === 'help') {
        print(`
            AVAILABLE_MODULES:<br>
            - scan_housing  : Locate residential signals.<br>
            - track_ghost   : Intercept Blackmarket dealer frequency.<br>
            - heist_logs    : Access recent security breach reports.<br>
            - predict_event : Calculate next hotzone collision.<br>
            - cc_skim       : Siphon small funds from local accounts. [LEAVES_TRACE]<br>
            - breach_heist  : Compromise high-security vault networks.<br>
            - hijack_cctv   : Intercept nearby private security feeds.<br>
            - clear         : Clear terminal.<br>
            - exit          : Shutdown OS.
        `);
    } else if (cmd === 'clear') {
        output.innerHTML = '';
    } else if (cmd === 'exit') {
        closeLaptop();
    } else if (cmd === 'scan_housing' || cmd === 'track_ghost' || cmd === 'heist_logs' || cmd === 'predict_event' || cmd === 'cc_skim' || cmd === 'breach_heist' || cmd === 'hijack_cctv') {
        print('INITIALIZING_BRUTE_FORCE_SEQUENCE...', 'glitch');
        fetch(`https://zh-hacker-os/${cmd}`, { method: 'POST' });
    } else {
        print(`sh: command not found: ${cmd}`);
    }
}

function closeLaptop() {
    container.style.display = 'none';
    fetch(`https://zh-hacker-os/close`, { method: 'POST' });
}
