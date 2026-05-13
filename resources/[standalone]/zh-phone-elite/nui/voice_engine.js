// ZH Phone Elite: Real-Time Voice Processing Engine
// Uses Web Audio API to modify mic input during calls

let audioCtx = null;
let micSource = null;
let micStream = null;
let currentEffect = null;
let destinationNode = null;

const VOICE_PRESETS = {
    none: null,

    robot: (ctx, src, dest) => {
        const dist = ctx.createWaveShaper();
        const curve = new Float32Array(256);
        for (let i = 0; i < 256; i++) curve[i] = ((i - 128) * 2) / 256;
        dist.curve = curve;
        dist.oversample = '4x';

        const osc = ctx.createOscillator();
        osc.type = 'sawtooth';
        osc.frequency.value = 80;

        const gain = ctx.createGain();
        gain.gain.value = 0.3;
        osc.connect(gain);

        const merger = ctx.createChannelMerger(2);
        src.connect(merger, 0, 0);
        gain.connect(merger, 0, 1);
        merger.connect(dist);
        dist.connect(dest);
        osc.start();
        return [dist, osc, gain, merger];
    },

    deep: (ctx, src, dest) => {
        const filter = ctx.createBiquadFilter();
        filter.type = 'lowshelf';
        filter.frequency.value = 300;
        filter.gain.value = 15;

        const pitch = ctx.createBiquadFilter();
        pitch.type = 'lowpass';
        pitch.frequency.value = 800;

        src.connect(filter);
        filter.connect(pitch);
        pitch.connect(dest);
        return [filter, pitch];
    },

    chipmunk: (ctx, src, dest) => {
        const filter = ctx.createBiquadFilter();
        filter.type = 'highshelf';
        filter.frequency.value = 2000;
        filter.gain.value = 18;

        src.connect(filter);
        filter.connect(dest);
        return [filter];
    },

    whisper: (ctx, src, dest) => {
        const gain = ctx.createGain();
        gain.gain.value = 0.25;

        const filter = ctx.createBiquadFilter();
        filter.type = 'bandpass';
        filter.frequency.value = 3000;
        filter.Q.value = 0.8;

        src.connect(filter);
        filter.connect(gain);
        gain.connect(dest);
        return [filter, gain];
    },

    distorted: (ctx, src, dest) => {
        const dist = ctx.createWaveShaper();
        const samples = 256;
        const curve = new Float32Array(samples);
        const deg = Math.PI / 180;
        for (let i = 0; i < samples; i++) {
            const x = i * 2 / samples - 1;
            curve[i] = (3 + 200) * x * 20 * deg / (Math.PI + 200 * Math.abs(x));
        }
        dist.curve = curve;
        dist.oversample = '4x';
        src.connect(dist);
        dist.connect(dest);
        return [dist];
    },

    alien: (ctx, src, dest) => {
        const modOsc = ctx.createOscillator();
        modOsc.frequency.value = 40;
        modOsc.type = 'sine';

        const modGain = ctx.createGain();
        modGain.gain.value = 400;

        const carrierOsc = ctx.createOscillator();
        carrierOsc.type = 'sine';
        carrierOsc.frequency.value = 440;

        modOsc.connect(modGain);
        modGain.connect(carrierOsc.frequency);

        const merger = ctx.createChannelMerger(2);
        src.connect(merger, 0, 0);
        carrierOsc.connect(merger, 0, 1);

        const gainOut = ctx.createGain();
        gainOut.gain.value = 0.6;
        merger.connect(gainOut);
        gainOut.connect(dest);

        modOsc.start();
        carrierOsc.start();
        return [modOsc, modGain, carrierOsc, merger, gainOut];
    }
};

async function initAudioContext() {
    if (audioCtx) return;

    try {
        micStream = await navigator.mediaDevices.getUserMedia({ audio: true, video: false });
        audioCtx = new (window.AudioContext || window.webkitAudioContext)();
        micSource = audioCtx.createMediaStreamSource(micStream);
        destinationNode = audioCtx.destination;
    } catch (e) {
        console.warn('[VoiceChanger] Mic access denied or unavailable:', e);
    }
}

function disconnectEffect() {
    if (currentEffect) {
        if (Array.isArray(currentEffect)) {
            currentEffect.forEach(node => {
                try { node.disconnect(); } catch(e) {}
                if (node.stop) try { node.stop(); } catch(e) {}
            });
        }
        currentEffect = null;
    }
    if (micSource) try { micSource.disconnect(); } catch(e) {}
}

async function setVoicePreset(preset) {
    await initAudioContext();
    if (!audioCtx || !micSource) return;

    disconnectEffect();

    if (preset === 'none' || !VOICE_PRESETS[preset]) {
        micSource.connect(destinationNode);
        console.log('[VoiceChanger] Preset cleared — natural voice.');
        return;
    }

    currentEffect = VOICE_PRESETS[preset](audioCtx, micSource, destinationNode);
    console.log('[VoiceChanger] Active preset:', preset);
}

// Listen for messages from Lua
window.addEventListener('message', (event) => {
    if (event.data.action === 'setVoicePreset') {
        setVoicePreset(event.data.preset);
    }
});

console.log('[VoiceChanger] Audio engine initialized and listening.');
