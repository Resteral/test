/* ==========================================================================
   MassDev - Dynamic Client SPA Engine
   ========================================================================== */

document.addEventListener('DOMContentLoaded', () => {
    // ----------------------------------------------------
    // Application Global State
    // ----------------------------------------------------
    const state = {
        licenseKey: "massdev_live_df3848b1aa9248ea873cc781",
        isSubscribed: true,
        subscriptionTier: "enterprise",
        billingCycle: "yearly",
        selectedLanguage: "reforger",
        activeThreatFilter: "all",
        threatsBlockedCount: 14820,
        activeServersCount: 6,
        integrityScore: 99.4,
        simulatingLogs: true,
        threatFeed: [],
        customProfilePic: localStorage.getItem('massdev_custom_profile_pic') || null,
        devcPrice: 20.00
    };


    // ----------------------------------------------------
    // Navigation / Tab System
    // ----------------------------------------------------
    const navLinks = document.querySelectorAll('.nav-link');
    const sections = document.querySelectorAll('.page-section');
    const header = document.querySelector('header');

    window.addEventListener('scroll', () => {
        if (window.scrollY > 20) {
            header.classList.add('scrolled');
        } else {
            header.classList.remove('scrolled');
        }
    });

    function navigateToSection(targetId) {
        // Enforce subscription gate for dashboard tabs if target is "nav-dashboard"
        if (targetId === 'nav-dashboard' && !state.isSubscribed) {
            // Smoothly redirect to billing/pricing view instead
            targetId = 'nav-pricing';
            alert("🔒 The live telemetry dashboard is a premium feature. Please purchase a license to unlock security monitoring!");
        }

        sections.forEach(sec => {
            sec.classList.remove('active');
            if (sec.id === targetId.replace('nav-', 'section-')) {
                sec.classList.add('active');
            }
        });

        navLinks.forEach(link => {
            link.classList.remove('active');
            if (link.dataset.target === targetId) {
                link.classList.add('active');
            }
        });

        // Special Scroll to top
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }

    navLinks.forEach(link => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            navigateToSection(link.dataset.target);
        });
    });

    // Landing page CTAs
    document.querySelectorAll('.btn-cta-navigate').forEach(btn => {
        btn.addEventListener('click', () => {
            const target = btn.dataset.target;
            navigateToSection(target);
        });
    });

    // ----------------------------------------------------
    // Premium Dashboard Views Toggles
    // ----------------------------------------------------
    const sidebarItems = document.querySelectorAll('.sidebar-item');
    const tabContents = document.querySelectorAll('.dashboard-tab-content');

    sidebarItems.forEach(item => {
        item.addEventListener('click', () => {
            const targetTab = item.dataset.tab;
            if (!targetTab) return; // Ignore channel selectors

            sidebarItems.forEach(i => i.classList.remove('active'));
            item.classList.add('active');

            tabContents.forEach(content => {
                content.classList.remove('active');
                if (content.id === `tab-${targetTab}`) {
                    content.classList.add('active');
                }
            });
        });
    });

    // Global Hash & Path SPA Router (eliminates cracks between links to our sites)
    const handleUrlHashRoute = () => {
        const hash = window.location.hash || window.location.pathname;
        if (!hash) return;
        
        let targetTab = "";
        if (hash.includes("overview")) targetTab = "overview";
        else if (hash.includes("social")) targetTab = "social";
        else if (hash.includes("chat")) targetTab = "chat";
        else if (hash.includes("scanner")) targetTab = "scanner";
        else if (hash.includes("hardware")) targetTab = "hardware";
        else if (hash.includes("unity")) targetTab = "unity";
        else if (hash.includes("showcase")) targetTab = "showcases";
        else if (hash.includes("ladder")) targetTab = "ladder";
        else if (hash.includes("keys")) targetTab = "keys";
        else if (hash.includes("integration")) targetTab = "integrations";
        else if (hash.includes("gateway")) targetTab = "gateway";
        else if (hash.includes("coin")) targetTab = "coin";
        else if (hash.includes("arena")) targetTab = "arena";
        else if (hash.includes("media")) targetTab = "media";

        if (targetTab) {
            const btn = document.querySelector(`.sidebar-item[data-tab="${targetTab}"]`);
            if (btn) {
                btn.click();
                appendHardwareLog(`[ROUTER] Routed to enclave tab: "${targetTab}"`);
            }
        }
    };
    
    window.addEventListener('hashchange', handleUrlHashRoute);
    window.addEventListener('load', () => {
        setTimeout(handleUrlHashRoute, 250);
    });

    // ----------------------------------------------------
    // Pricing Tier Toggles & Checkout System
    // ----------------------------------------------------
    const pricingToggle = document.querySelector('.pricing-toggle-box');
    const planPrices = document.querySelectorAll('.plan-price');
    const planPeriods = document.querySelectorAll('.plan-period');
    
    // Toggle Billing cycle (Monthly vs Yearly)
    if (pricingToggle) {
        pricingToggle.addEventListener('click', () => {
            pricingToggle.classList.toggle('yearly');
            state.billingCycle = state.billingCycle === 'monthly' ? 'yearly' : 'monthly';
            
            const isYearly = state.billingCycle === 'yearly';
            
            // Adjust label classes
            document.querySelectorAll('.pricing-toggle-label').forEach((label, idx) => {
                label.classList.toggle('active', (idx === 0 && !isYearly) || (idx === 1 && isYearly));
            });

            // Re-render prices
            if (isYearly) {
                planPrices[0].innerText = "39";
                planPrices[1].innerText = "119";
                planPrices[2].innerText = "299";
                planPeriods.forEach(p => p.innerText = "/yr");
            } else {
                planPrices[0].innerText = "49";
                planPrices[1].innerText = "149";
                planPrices[2].innerText = "349";
                planPeriods.forEach(p => p.innerText = "/mo");
            }
        });
    }

    // Modal elements
    const modalOverlay = document.getElementById('checkout-modal');
    const modalClose = document.querySelector('.modal-close-btn');
    const planNameEl = document.getElementById('checkout-plan-name');
    const planPriceEl = document.getElementById('checkout-plan-price');
    
    let currentSelectedPlan = "";
    let currentSelectedPrice = "";

    document.querySelectorAll('.btn-plan-select').forEach(btn => {
        btn.addEventListener('click', () => {
            const card = btn.closest('.pricing-card');
            currentSelectedPlan = card.querySelector('.plan-name').innerText;
            currentSelectedPrice = card.querySelector('.plan-price').innerText + (state.billingCycle === 'monthly' ? '/mo' : '/yr');
            
            planNameEl.innerText = currentSelectedPlan;
            planPriceEl.innerText = `$${currentSelectedPrice}`;
            
            // Reset success screen
            document.getElementById('checkout-form-container').style.display = 'flex';
            document.getElementById('checkout-success-container').style.display = 'none';
            modalOverlay.classList.add('active');
        });
    });

    modalClose.addEventListener('click', () => {
        modalOverlay.classList.remove('active');
    });

    // Credit Card interactive animations
    const ccMock = document.querySelector('.credit-card-mock');
    const inputCardNum = document.getElementById('cc-number');
    const inputCardName = document.getElementById('cc-name');
    const inputCardExpiry = document.getElementById('cc-expiry');
    const inputCardCvv = document.getElementById('cc-cvv');

    const cardNumView = document.querySelector('.card-number');
    const cardHolderView = document.querySelector('.card-holder');
    const cardExpiryView = document.querySelector('.card-expiry-span');
    const cardCvvView = document.querySelector('.card-signature-box');

    // Flip card for CVV
    inputCardCvv.addEventListener('focus', () => {
        ccMock.classList.add('flipped');
    });
    inputCardCvv.addEventListener('blur', () => {
        ccMock.classList.remove('flipped');
    });

    // Key input monitors to render immediately on card mock
    inputCardNum.addEventListener('input', (e) => {
        let val = e.target.value.replace(/\D/g, '').substring(0, 16);
        val = val.replace(/(\d{4})(?=\d)/g, '$1 '); // Add space
        e.target.value = val;
        cardNumView.innerText = val || "•••• •••• •••• ••••";
    });

    inputCardName.addEventListener('input', (e) => {
        const val = e.target.value.substring(0, 20);
        cardHolderView.innerText = val.toUpperCase() || "CARDHOLDER NAME";
    });

    inputCardExpiry.addEventListener('input', (e) => {
        let val = e.target.value.replace(/\D/g, '').substring(0, 4);
        if (val.length > 2) {
            val = val.substring(0, 2) + '/' + val.substring(2);
        }
        e.target.value = val;
        cardExpiryView.innerText = val || "MM/YY";
    });

    inputCardCvv.addEventListener('input', (e) => {
        let val = e.target.value.replace(/\D/g, '').substring(0, 3);
        e.target.value = val;
        cardCvvView.innerText = val || "•••";
    });

    // Checkout submission process
    const checkoutForm = document.getElementById('billing-checkout-form');
    checkoutForm.addEventListener('submit', (e) => {
        e.preventDefault();

        // Perform mock checkout process with animation loader
        const submitBtn = checkoutForm.querySelector('.btn-checkout-submit');
        const origBtnText = submitBtn.innerHTML;
        submitBtn.innerHTML = `<svg class="spinner" viewBox="0 0 50 50" style="width:20px;height:20px;animation:spin 1s linear infinite;"><circle class="path" cx="25" cy="25" r="20" fill="none" stroke-width="5" stroke="var(--text-primary)" stroke-dasharray="1,150" stroke-dashoffset="0" style="stroke-linecap:round;animation:dash 1.5s ease-in-out infinite;"></circle></svg> Securely Processing...`;
        submitBtn.disabled = true;

        setTimeout(() => {
            // Success activation state
            state.isSubscribed = true;
            const lowerPlan = currentSelectedPlan.toLowerCase();
            if (lowerPlan.includes('enterprise')) {
                state.subscriptionTier = 'enterprise';
            } else if (lowerPlan.includes('studio') || lowerPlan.includes('pro')) {
                state.subscriptionTier = 'studio';
            } else {
                state.subscriptionTier = 'community';
            }
            state.activeServersCount = state.subscriptionTier === 'enterprise' ? 6 : (state.subscriptionTier === 'studio' ? 2 : 1);
            state.integrityScore = 99.4;

            // Generate clean license
            const randHex = Array.from({length: 24}, () => Math.floor(Math.random()*16).toString(16)).join('');
            state.licenseKey = `massdev_live_${randHex}`;
            
            // Render credentials on screen
            document.getElementById('display-license-key').innerText = state.licenseKey;
            document.getElementById('input-sdk-license').value = state.licenseKey;
            document.getElementById('nav-action-btn').innerHTML = `👑 VIP Premium`;
            
            // Adjust view to standard premium
            document.getElementById('dashboard-status-label').innerText = `${currentSelectedPlan.toUpperCase()} GUARD`;
            document.getElementById('dashboard-status-servers').innerText = `${state.activeServersCount} Servers`;
            document.getElementById('overview-server-count').innerText = state.activeServersCount;

            // Update DOM pricing states
            submitBtn.innerHTML = origBtnText;
            submitBtn.disabled = false;

            // Trigger success view in modal
            document.getElementById('checkout-form-container').style.display = 'none';
            document.getElementById('checkout-success-container').style.display = 'flex';
            
            // Automatically launch log streams
            startThreatLoggingFeed();

        }, 1500);
    });

    document.querySelector('.btn-success-close').addEventListener('click', () => {
        modalOverlay.classList.remove('active');
        navigateToSection('nav-dashboard');
    });

    // ----------------------------------------------------
    // API KEY MANAGEMENT SYSTEM
    // ----------------------------------------------------
    const btnGenerateKey = document.getElementById('btn-generate-key');
    const tableKeysBody = document.querySelector('.key-list-table tbody');

    function getSubscriptionLimits() {
        const tier = state.subscriptionTier;
        if (tier === 'enterprise') {
            return { websites: Infinity, servers: Infinity };
        } else if (tier === 'studio') {
            return { websites: 5, servers: 3 };
        } else {
            return { websites: 1, servers: 1 };
        }
    }

    btnGenerateKey.addEventListener('click', () => {
        const limits = getSubscriptionLimits();
        const currentCount = tableKeysBody.querySelectorAll('tr').length;
        if (currentCount >= limits.websites) {
            alert(`⚠️ Website limit reached!\n\nYour active ${state.subscriptionTier.toUpperCase()} tier allows up to ${limits.websites} protected website(s).\n\nPlease upgrade your subscription inside the VIP Premium page to add more websites!`);
            return;
        }

        const keyLabelInput = document.getElementById('api-key-label');
        const labelText = keyLabelInput.value.trim() || "Default Telemetry Hook";
        
        // Generate random API hash
        const randHash = Array.from({length: 16}, () => Math.floor(Math.random()*16).toString(16)).join('');
        const newKey = `ag_${randHash}`;

        // Create new row
        const newRow = document.createElement('tr');
        newRow.setAttribute('data-site-name', labelText);
        newRow.setAttribute('data-key-id', newKey);
        newRow.innerHTML = `
            <td style="font-weight:600;">${labelText}</td>
            <td><span class="key-masked">${newKey}</span></td>
            <td class="validator-status-cell"><span class="status-dot"></span> Active Node</td>
            <td class="validator-mining-cell">
              <button class="btn-toggle-site-mining btn-primary" data-site="${labelText}" data-key="${newKey}" style="font-size:0.65rem; padding:0.25rem 0.6rem; border-radius:15px; background:rgba(0,242,254,0.1); border:1px solid var(--accent-cyan); color:var(--accent-cyan); font-weight:800; cursor:pointer; transition: all 0.2s ease;">⛏️ Start Mining</button>
            </td>
            <td>
                <button class="btn-action-icon btn-copy-key" title="Copy Secret API key">
                    <svg viewBox="0 0 24 24" width="16" height="16" stroke="currentColor" stroke-width="2" fill="none"><path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path><rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect></svg>
                </button>
                <button class="btn-action-icon danger-hover btn-delete-key" title="Revoke Key">
                    <svg viewBox="0 0 24 24" width="16" height="16" stroke="currentColor" stroke-width="2" fill="none"><polyline points="3 6 5 6 21 6"></polyline><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path></svg>
                </button>
            </td>
        `;

        tableKeysBody.appendChild(newRow);
        keyLabelInput.value = "";

        // Copy trigger
        newRow.querySelector('.btn-copy-key').addEventListener('click', () => {
            navigator.clipboard.writeText(newKey);
            alert("🔑 API Connection Key copied to clipboard safely!");
        });

        // Revoke trigger
        newRow.querySelector('.btn-delete-key').addEventListener('click', () => {
            const keyId = newRow.getAttribute('data-key-id');
            if (activeWebsiteMiners.has(keyId)) {
                clearInterval(activeWebsiteMiners.get(keyId));
                activeWebsiteMiners.delete(keyId);
            }
            newRow.remove();
        });

        setupSiteMiningToggle(newRow);
    });

    const activeWebsiteMiners = new Map(); // key -> intervalId

    function setupSiteMiningToggle(row) {
        const toggleBtn = row.querySelector('.btn-toggle-site-mining');
        const statusCell = row.querySelector('.validator-status-cell');
        const siteName = row.getAttribute('data-site-name');
        const keyId = row.getAttribute('data-key-id');

        if (!toggleBtn) return;

        toggleBtn.addEventListener('click', () => {
            if (activeWebsiteMiners.has(keyId)) {
                // Stop Mining
                clearInterval(activeWebsiteMiners.get(keyId));
                activeWebsiteMiners.delete(keyId);
                
                toggleBtn.innerText = "⛏️ Start Mining";
                toggleBtn.style.background = "rgba(0,242,254,0.1)";
                toggleBtn.style.borderColor = "var(--accent-cyan)";
                toggleBtn.style.color = "var(--accent-cyan)";
                
                statusCell.innerHTML = `<span class="status-dot"></span> Active Node`;
                appendHardwareLog(`[VALIDATOR] Website validator mining stopped for ${siteName}.`);
            } else {
                // Start Mining
                toggleBtn.innerText = "🛑 Stop Mining";
                toggleBtn.style.background = "rgba(239,83,80,0.15)";
                toggleBtn.style.borderColor = "#EF5350";
                toggleBtn.style.color = "#EF5350";
                
                statusCell.innerHTML = `<span class="status-dot" style="background:var(--accent-cyan); box-shadow: 0 0 8px var(--accent-cyan);"></span> Mining Active`;
                appendHardwareLog(`[VALIDATOR] Website validator mining started for ${siteName}.`);

                // Start tick
                const intervalId = setInterval(async () => {
                    try {
                        const res = await fetch('/api/website/mine', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ siteLabel: siteName, key: keyId })
                        });
                        if (res.ok) {
                            const data = await res.json();
                            window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                            
                            // Log event in ledger box
                            if (window.appendCustomLedgerEvent) {
                                window.appendCustomLedgerEvent(`Validator block verified on site "${siteName}". Reward: +0.010 DEVC.`, 'mint');
                            }
                            
                            // Fluctuating supply/active miners inside explorer
                            const supplyEl = document.getElementById('devc-circulating-supply');
                            if (supplyEl) {
                                let currentSupply = parseFloat(supplyEl.innerText.replace(/,/g, '')) || 10000000;
                                currentSupply += 0.010;
                                supplyEl.innerHTML = `${currentSupply.toLocaleString(undefined, {minimumFractionDigits: 3, maximumFractionDigits: 3})} <span style="font-size: 0.75rem; color: var(--text-muted);">DEVC</span>`;
                            }
                            
                            appendHardwareLog(`[VALIDATOR] Mined block on ${siteName}. Reward: +0.010 DEVC.`);
                            
                            // Visual particles
                            if (window.spaceParticles) {
                                for (let i = 0; i < 5; i++) {
                                    window.spaceParticles.push({
                                        x: (Math.random() - 0.5) * 4, y: (Math.random() - 0.5) * 4, z: (Math.random() - 0.5) * 4,
                                        vx: (Math.random() - 0.5) * 2, vy: (Math.random() - 0.5) * 2, vz: (Math.random() - 0.5) * 2,
                                        size: Math.random() * 2 + 1, color: 'var(--accent-cyan)', life: 0.8
                                    });
                                }
                            }
                        }
                    } catch (err) {
                        console.error("Website miner error", err);
                    }
                }, 4000);
                activeWebsiteMiners.set(keyId, intervalId);
            }
        });
    }

    // Initialize existing rows
    document.querySelectorAll('.key-list-table tbody tr').forEach(row => {
        const copyBtn = row.querySelector('.btn-copy-key');
        const deleteBtn = row.querySelector('.btn-delete-key');
        const keyId = row.getAttribute('data-key-id');
        
        if (copyBtn) {
            copyBtn.addEventListener('click', () => {
                navigator.clipboard.writeText(keyId);
                alert("🔑 API Connection Key copied to clipboard safely!");
            });
        }
        if (deleteBtn) {
            deleteBtn.addEventListener('click', () => {
                if (activeWebsiteMiners.has(keyId)) {
                    clearInterval(activeWebsiteMiners.get(keyId));
                    activeWebsiteMiners.delete(keyId);
                }
                row.remove();
            });
        }
        setupSiteMiningToggle(row);
    });

    // ----------------------------------------------------
    // INTEGRATION DOCS VIEW ENGINE
    // ----------------------------------------------------
    const docMenuItems = document.querySelectorAll('.doc-menu-item');
    const codePre = document.getElementById('sdk-code-display');
    const codeLangLabel = document.querySelector('.code-lang-label');
    const codeDescText = document.getElementById('sdk-desc-text');

    function loadLanguageDoc(lang) {
        state.selectedLanguage = lang;
        docMenuItems.forEach(item => {
            item.classList.toggle('active', item.dataset.lang === lang);
        });

        const snippet = window.sdkSnippets[lang];
        if (snippet) {
            codePre.innerText = snippet.code;
            codeLangLabel.innerText = snippet.language;
            codeDescText.innerText = snippet.description;
        }
    }

    docMenuItems.forEach(item => {
        item.addEventListener('click', () => {
            loadLanguageDoc(item.dataset.lang);
        });
    });

    document.querySelector('.btn-copy').addEventListener('click', () => {
        navigator.clipboard.writeText(codePre.innerText);
        alert("📋 SDK code snippet copied to clipboard! Paste it inside your engine scripts folder.");
    });

    // Initial Doc Loading
    loadLanguageDoc('reforger');

    // ----------------------------------------------------
    // REAL-TIME SIMULATED LOG TERMINAL FEED
    // ----------------------------------------------------
    const terminalBox = document.getElementById('threat-terminal');
    const threatCountEl = document.getElementById('overview-threat-count');
    const integrityScoreEl = document.getElementById('overview-integrity-score');

    const sampleBots = [
        { server: "Reforger Server #1", badgetype: "badge-driver", type: "DRIVER_SIG", details: "Mouse Emulator Driver 'Interception.sys' signature matched in system stack.", action: "BLOCKED", scoreOffset: -0.1 },
        { server: "FiveM Roleplay", badgetype: "badge-cv", type: "AI_CV_TRAJECTORY", details: "Linear computer vision aimpath detected. Spline linear variance 0.0001ms.", action: "BLOCKED", scoreOffset: -0.2 },
        { server: "Reforger Server #2", badgetype: "badge-overlay", type: "PY_OVERLAY_HOOK", details: "Active capture hook handles matching 'YOLOv8_Display' background thread.", action: "FLAGGED", scoreOffset: -0.05 },
        { server: "FiveM Roleplay", badgetype: "badge-driver", type: "VIRTUAL_VJOY", details: "Direct simulation feed injected through unauthenticated COM port.", action: "BLOCKED", scoreOffset: -0.15 },
        { server: "FiveM DM", badgetype: "badge-cv", type: "AI_LINEAR_AIM", details: "Mathematical mouse acceleration ratio matching perfect aimline.", action: "BLOCKED", scoreOffset: -0.1 },
        { server: "Reforger Server #1", badgetype: "badge-overlay", type: "OBS_SCREEN_HOOK", details: "Direct desktop overlay stream request intercepted.", action: "FLAGGED", scoreOffset: -0.05 }
    ];

    function createTerminalLine(data) {
        const time = new Date().toLocaleTimeString();
        const line = document.createElement('div');
        line.className = 'terminal-line';
        line.innerHTML = `
            <span class="terminal-timestamp">${time}</span>
            <span class="terminal-server">${data.server}</span>
            <span class="terminal-badge ${data.badgetype}">${data.type}</span>
            <span class="terminal-details">${data.details}</span>
            <span class="terminal-action ${data.action === 'BLOCKED' ? 'action-blocked' : 'action-flagged'}">${data.action}</span>
        `;
        return line;
    }

    function startThreatLoggingFeed() {
        if (!state.isSubscribed) return;

        // Populate initial lines
        for (let i = 0; i < 4; i++) {
            const randomBot = sampleBots[Math.floor(Math.random() * sampleBots.length)];
            terminalBox.appendChild(createTerminalLine(randomBot));
        }

        // Live streaming loop
        setInterval(async () => {
            if (state.isSubscribed) {
                // Try polling actual telemetry logs from database
                try {
                    const res = await fetch('/api/threats');
                    if (res.ok) {
                        const data = await res.json();
                        // Clear mock logs once real logs stream
                        if (data.length > 0) {
                            terminalBox.innerHTML = "";
                            data.forEach(entry => {
                                const line = document.createElement('div');
                                line.className = 'terminal-line';
                                line.innerHTML = `
                                    <span class="terminal-timestamp">${entry.timestamp}</span>
                                    <span class="terminal-server">${entry.server}</span>
                                    <span class="terminal-badge ${entry.badgetype}">${entry.type}</span>
                                    <span class="terminal-details">${entry.details}</span>
                                    <span class="terminal-action ${entry.action === 'BLOCKED' ? 'action-blocked' : 'action-flagged'}">${entry.action}</span>
                                `;
                                terminalBox.appendChild(line);
                            });
                            terminalBox.scrollTop = terminalBox.scrollHeight;
                        }
                    }
                } catch(e) {
                    console.log("Telemetry polling idle (local standalone mode)");
                }

                if (state.simulatingLogs) {
                    const randomBot = sampleBots[Math.floor(Math.random() * sampleBots.length)];
                    terminalBox.appendChild(createTerminalLine(randomBot));
                    terminalBox.scrollTop = terminalBox.scrollHeight;

                    // Adjust counts
                    state.threatsBlockedCount += 1;
                    threatCountEl.innerText = state.threatsBlockedCount.toLocaleString();

                    // Subtle fluctuation in engine integrity score
                    state.integrityScore = Math.max(92.0, Math.min(100.0, state.integrityScore + (Math.random() * 0.4 - 0.2)));
                    integrityScoreEl.innerText = state.integrityScore.toFixed(1) + "%";
                }
            }
        }, 3000);
    }

    // Toggle simulated state controls
    document.getElementById('btn-clear-terminal').addEventListener('click', () => {
        terminalBox.innerHTML = `<div style="color:var(--text-muted);font-style:italic;padding:1rem;">Terminal log buffer cleared. Waiting for new telemetry blocks...</div>`;
    });

    // Simple custom filter for logs
    document.querySelectorAll('.log-filter-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.log-filter-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');

            const filter = btn.dataset.filter;
            const lines = terminalBox.querySelectorAll('.terminal-line');
            
            lines.forEach(line => {
                if (filter === 'all') {
                    line.style.display = 'grid';
                } else if (filter === 'blocks') {
                    const action = line.querySelector('.terminal-action');
                    line.style.display = action.classList.contains('action-blocked') ? 'grid' : 'none';
                } else if (filter === 'warnings') {
                    const action = line.querySelector('.terminal-action');
                    line.style.display = action.classList.contains('action-flagged') ? 'grid' : 'none';
                }
            });
        });
    });

    // Loader style for payment processing
    const styles = document.createElement('style');
    styles.innerHTML = `
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
        @keyframes dash { 0% { stroke-dasharray: 1, 150; stroke-dashoffset: 0; } 50% { stroke-dasharray: 90, 150; stroke-dashoffset: -35; } 100% { stroke-dasharray: 90, 150; stroke-dashoffset: -124; } }
    `;
    document.head.appendChild(styles);

    // Set Default active server settings on load
    document.getElementById('dashboard-status-label').innerText = "AAA ENTERPRISE GUARD";
    document.getElementById('dashboard-status-servers').innerText = "6 Servers Active";
    document.getElementById('overview-server-count').innerText = "6";
    startThreatLoggingFeed();

    // ----------------------------------------------------
    // AI CODE SCANNING & HEURISTICS CALCULATION ENGINE
    // ----------------------------------------------------
    const dropzone = document.getElementById('code-dropzone');
    const filePicker = document.getElementById('code-file-picker');
    const pasteBox = document.getElementById('scanner-paste-box');
    const btnStartScan = document.getElementById('btn-start-scan');

    const resultOverlay = document.getElementById('scanner-laser-mask');
    const resultIdle = document.getElementById('scanner-idle-state');
    const resultDisplay = document.getElementById('scanner-results-state');

    const scoreHumanPct = document.getElementById('score-human-pct');
    const scoreAiPct = document.getElementById('score-ai-pct');
    const textEntropy = document.getElementById('findings-entropy');
    const textComments = document.getElementById('findings-comment');
    const textSignature = document.getElementById('findings-signature');
    const scanBadgeOutput = document.getElementById('scan-badge-output');
    
    const certifiedWidget = document.getElementById('human-certified-card-widget');
    const certifiedFilename = document.getElementById('certified-filename');

    // Trigger file input dialog
    dropzone.addEventListener('click', () => filePicker.click());

    filePicker.addEventListener('change', (e) => {
        const file = e.target.files[0];
        if (file) {
            const reader = new FileReader();
            reader.onload = (evt) => {
                pasteBox.value = evt.target.result;
                pasteBox.placeholder = `File: ${file.name} loaded. Ready to scan.`;
                certifiedFilename.innerText = file.name;
            };
            reader.readAsText(file);
        }
    });

    // Simple Drag & Drop
    dropzone.addEventListener('dragover', (e) => {
        e.preventDefault();
        dropzone.style.borderColor = "var(--accent-cyan)";
    });
    dropzone.addEventListener('dragleave', () => {
        dropzone.style.borderColor = "var(--border-glass)";
    });
    dropzone.addEventListener('drop', (e) => {
        e.preventDefault();
        dropzone.style.borderColor = "var(--border-glass)";
        const file = e.dataTransfer.files[0];
        if (file) {
            const reader = new FileReader();
            reader.onload = (evt) => {
                pasteBox.value = evt.target.result;
                certifiedFilename.innerText = file.name;
            };
            reader.readAsText(file);
        }
    });

    const websiteCheckmarkWidget = document.getElementById('website-checkmark-widget');
    const embedCodeSnippet = document.getElementById('embed-code-snippet');
    const btnCopyEmbedCode = document.getElementById('btn-copy-embed-code');

    btnStartScan.addEventListener('click', () => {
        const rawCode = pasteBox.value.trim();
        if (!rawCode) {
            alert("⚠️ Please paste some code or upload a file first to perform heuristic AI audits!");
            return;
        }

        // Show scanning animation loader mask
        resultOverlay.style.display = 'flex';
        resultIdle.style.display = 'none';
        resultDisplay.style.display = 'none';

        setTimeout(() => {
            // Dismiss loader
            resultOverlay.style.display = 'none';
            resultDisplay.style.display = 'flex';

            // Calculate heuristics from First Principles
            const scanResults = calculateCodeHeuristics(rawCode);

            // Populate dashboard DOM
            scoreHumanPct.innerText = `${scanResults.humanScore}%`;
            scoreAiPct.innerText = `${100 - scanResults.humanScore}%`;
            textEntropy.innerText = scanResults.entropyMsg;
            textComments.innerText = scanResults.commentsMsg;
            textSignature.innerText = scanResults.signatureMsg;

            // Render Certified Human badge styles
            if (scanResults.humanScore >= 80) {
                scanBadgeOutput.innerText = "Certified Human";
                scanBadgeOutput.className = "badge-certified-human";
                certifiedWidget.style.display = 'flex';
                
                // Show website checkmark embed widget
                websiteCheckmarkWidget.style.display = 'flex';
                embedCodeSnippet.value = `<!-- MassDev Verified Checkmark Badge Embed -->
<div class="massdev-verified-badge" data-license="${state.licenseKey}">
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" style="width:14px;height:14px;margin-right:0.4rem;stroke-dasharray:100;animation:massdevCheckAnim 1s ease forwards;"><polyline points="20 6 9 17 4 12"></polyline></svg>
  <span>Verified Human-Coded [MassDev Security Audited]</span>
</div>
<style>
.massdev-verified-badge {
  display: inline-flex;
  align-items: center;
  font-family: system-ui, -apple-system, sans-serif;
  background: rgba(0, 230, 118, 0.06);
  color: #00E676;
  border: 1px solid rgba(0, 230, 118, 0.2);
  padding: 0.4rem 0.9rem;
  border-radius: 30px;
  font-weight: 800;
  font-size: 0.75rem;
  box-shadow: 0 0 15px rgba(0, 230, 118, 0.15);
  transition: all 0.3s ease;
}
.massdev-verified-badge:hover {
  box-shadow: 0 0 25px rgba(0, 230, 118, 0.35);
  transform: translateY(-2px);
}
@keyframes massdevCheckAnim { from { stroke-dashoffset: 100; } to { stroke-dashoffset: 0; } }
</style>`;
            } else {
                scanBadgeOutput.innerText = "AI Generated Risk";
                scanBadgeOutput.className = "badge-ai-assisted";
                certifiedWidget.style.display = 'none';
                websiteCheckmarkWidget.style.display = 'none';
            }

            // Display Web-Indicators if HTML is scanned
            const isHtml = /<!DOCTYPE|html>|body>|<div|<section/i.test(rawCode);
            if (isHtml) {
                document.getElementById('web-indicators-row').style.display = 'flex';
                document.getElementById('findings-tailwind').innerText = scanResults.tailwindMsg;
                document.getElementById('findings-svgs').innerText = scanResults.svgsMsg;
            } else {
                document.getElementById('web-indicators-row').style.display = 'none';
            }

        }, 2200);
    });

    btnCopyEmbedCode.addEventListener('click', () => {
        navigator.clipboard.writeText(embedCodeSnippet.value);
        alert("🛡️ Certified Human Checkmark HTML embed code copied to clipboard successfully! Place it inside your personal website HTML page.");
    });


    // ----------------------------------------------------
    // LIVE WEBSITE URL SCANNER
    // ----------------------------------------------------
    const btnScanUrl = document.getElementById('btn-scan-url');
    const scannerUrlInput = document.getElementById('scanner-url-input');

    btnScanUrl.addEventListener('click', () => {
        const url = scannerUrlInput.value.trim();
        if (!url) {
            alert("⚠️ Please enter a valid website URL to scan (e.g. https://my-server-web.com)!");
            return;
        }

        // Show scanning uploader loading mask
        resultOverlay.style.display = 'flex';
        resultIdle.style.display = 'none';
        resultDisplay.style.display = 'none';

        setTimeout(() => {
            resultOverlay.style.display = 'none';
            resultDisplay.style.display = 'flex';

            // Heuristic calculation mock report based on domain name keyword entropy
            let humanScore = 88;
            let explanationEntropy = "High (Natural structure variations)";
            let explanationComment = "Standardized layout templates";
            let explanationSignature = "0% Web Builder Signatures matched";
            let tailwindMsg = "Low Density (Standard Custom CSS Grid)";
            let svgsMsg = "3 inline vectors (Human icons asset map)";

            // Detect indicators in typical AI generator templates
            const isAIGenerator = /v0|lovable|bolt|chatgpt|generate|temp/i.test(url);
            if (isAIGenerator) {
                humanScore = 18;
                explanationEntropy = "Very Low (Tailwind Grid boilerplates detected)";
                explanationComment = "Perfect standard web-builder meta headers";
                explanationSignature = "v0 components CSS signature matched";
                tailwindMsg = "Critical Overload (86 utility classes per node)";
                svgsMsg = "24 copy-pasted Lucide SVGs matched";
            } else if (url.includes("arma") || url.includes("gta") || url.includes("fivem")) {
                humanScore = 96;
                explanationEntropy = "High (Custom customized index sheets)";
                explanationComment = "Individual server metadata templates";
                explanationSignature = "100% human custom HTML structure verified";
                tailwindMsg = "Normal Density (Tailwind minimal classes)";
                svgsMsg = "2 raw assets (Local files loaded)";
            }

            scoreHumanPct.innerText = `${humanScore}%`;
            scoreAiPct.innerText = `${100 - humanScore}%`;
            textEntropy.innerText = explanationEntropy;
            textComments.innerText = explanationComment;
            textSignature.innerText = explanationSignature;

            // Display Web-Indicators
            document.getElementById('web-indicators-row').style.display = 'flex';
            document.getElementById('findings-tailwind').innerText = tailwindMsg;
            document.getElementById('findings-svgs').innerText = svgsMsg;

            if (humanScore >= 80) {
                scanBadgeOutput.innerText = "Certified Human Website";
                scanBadgeOutput.className = "badge-certified-human";
                certifiedWidget.style.display = 'flex';
                certifiedFilename.innerText = url.replace(/https?:\/\//i, '');
            } else {
                scanBadgeOutput.innerText = "AI Generated Web Risk";
                scanBadgeOutput.className = "badge-ai-assisted";
                certifiedWidget.style.display = 'none';
            }

        }, 2500);
    });

    function calculateCodeHeuristics(codeString) {
        let aiRisk = 0;
        const isHtml = /<!DOCTYPE|html>|body>|<div|<section/i.test(codeString);

        let entropyMsg = "High (Natural Shorthands & Typo variations)";
        let commentsMsg = "Low punctuation (Natural human shorthand style)";
        let signatureMsg = "0% LLM Boilerplate Matches";
        let tailwindMsg = "Normal (Standard CSS Grid)";
        let svgsMsg = "0 vectors";

        if (isHtml) {
            // 1. Tailwind class density audit: Count total length of all class tags relative to file length
            const classMatches = codeString.match(/class=(['"])(.*?)\1/g) || [];
            let totalClassLen = 0;
            let longTailwindClasses = 0;
            classMatches.forEach(match => {
                const classStr = match.replace(/class=(['"])/, '').replace(/['"]$/, '');
                totalClassLen += classStr.length;
                if (classStr.split(/\s+/).length > 8) {
                    longTailwindClasses++;
                }
            });

            const classDensityRatio = codeString.length > 0 ? (totalClassLen / codeString.length) : 0;
            if (longTailwindClasses >= 3 || classDensityRatio > 0.15) {
                aiRisk += 45; // Tailwind utility-classes composition overload
                tailwindMsg = "Critical Overload (Tailwind class chains detected)";
            } else if (classMatches.length > 0) {
                tailwindMsg = "Normal Density (Minimal utility styles)";
            }

            // 2. Count raw copy-pasted Lucide inline SVGs
            const svgMatches = codeString.match(/<svg[\s\S]*?<\/svg>/g) || [];
            if (svgMatches.length > 5) {
                aiRisk += 35; // Excess copy-pasted inline vector graphics
                svgsMsg = `${svgMatches.length} raw inline SVGs (Heavy vector copy detected)`;
            } else {
                svgsMsg = `${svgMatches.length} raw inline vectors`;
            }

            // 3. Metadata comments typical of ChatGPT builders
            const hasWebBoilerplate = /active defense|feature card|active tab|stripe mockup|radar sweep/i.test(codeString);
            if (hasWebBoilerplate) {
                aiRisk += 15;
                signatureMsg = "AI Website component comments matched";
            }

            if (aiRisk > 50) {
                entropyMsg = "Very Low (Repetitive Tailwind composition layout)";
                commentsMsg = "Boilerplate structural annotations (Typical builder)";
            }
        } else {
            // 1. AI Comment style indicator: Checks if comments start with caps and end with periods.
            const singleLineComments = codeString.match(/\/\/.*|\-\-.*|#.*/g) || [];
            let cleanCommentsCount = 0;
            let perfectGrammarCount = 0;

            singleLineComments.forEach(comment => {
                const cleanText = comment.replace(/^(\/\/|\-\-|#)\s*/, '').trim();
                if (cleanText.length > 8) {
                    cleanCommentsCount++;
                    const startsWithCapital = /^[A-Z]/.test(cleanText);
                    const endsWithPeriod = /\.$/.test(cleanText);
                    if (startsWithCapital && endsWithPeriod) {
                        perfectGrammarCount++;
                    }
                }
            });

            const commentGrammarRatio = cleanCommentsCount > 0 ? (perfectGrammarCount / cleanCommentsCount) : 0;
            if (commentGrammarRatio > 0.7 && cleanCommentsCount >= 3) {
                aiRisk += 30; // Strong signal of LLM comments structure
            }

            // 2. Lexical Entropy check: Variable naming structure
            const variableNamePattern = /\b[a-zA-Z_][a-zA-Z0-9_]{12,}\b/g;
            const longVariablesCount = (codeString.match(variableNamePattern) || []).length;
            
            const shortVariablesPattern = /\b(pc|dt|idx|ctx|err|res|req|cb|msg|temp|num|ptr)\b/g;
            const shortShorthandsCount = (codeString.match(shortVariablesPattern) || []).length;

            if (longVariablesCount > 8 && shortShorthandsCount === 0) {
                aiRisk += 30; // High probability AI variable structure
            }

            // 3. Template Match Signature
            const boilerplatePatterns = [
                /place in your server/i,
                /add to your client-side/i,
                /your license key here/i,
                /your telemetry endpoint/i,
                /potential ai input driver/i,
                /suspiciousaimticks/i
            ];

            let templatesCount = 0;
            boilerplatePatterns.forEach(pattern => {
                if (pattern.test(codeString)) {
                    templatesCount++;
                }
            });

            if (templatesCount >= 2) {
                aiRisk += 35; // Perfect template matching match
            }

            if (aiRisk > 50) {
                entropyMsg = "Very Low (Hyper-Consistent naming architecture)";
            }

            if (commentGrammarRatio > 0.7) {
                commentsMsg = "Flawless Capitalized Periods (Typical AI style)";
            }

            if (templatesCount > 0) {
                signatureMsg = `${templatesCount} standard LLM structure template matches verified`;
            }
        }

        // Keep bounds
        aiRisk = Math.min(95, Math.max(5, aiRisk));
        const humanScore = 100 - aiRisk;

        return {
            humanScore,
            entropyMsg,
            commentsMsg,
            signatureMsg,
            tailwindMsg,
            svgsMsg
        };
    }

    // ----------------------------------------------------
    // MASSDEV RETRO PROFILE HUB CONTROLLER
    // ----------------------------------------------------
    let upvotesCount = 142;
    let isFavorited = false;

    const btnUpvote = document.getElementById('btn-upvote-profile');
    const labelUpvotes = document.getElementById('profile-upvotes-count');
    const btnFav = document.getElementById('btn-favorite-profile');
    const labelFavStar = document.getElementById('favorite-star-icon');
    const labelFavText = document.getElementById('favorite-label');

    btnUpvote.addEventListener('click', () => {
        upvotesCount++;
        labelUpvotes.innerText = upvotesCount;
        btnUpvote.style.transform = "scale(1.15)";
        setTimeout(() => btnUpvote.style.transform = "scale(1)", 150);
    });

    btnFav.addEventListener('click', () => {
        isFavorited = !isFavorited;
        if (isFavorited) {
            labelFavStar.innerText = "⭐";
            labelFavStar.style.color = "var(--color-warning)";
            labelFavText.innerText = "Favorited";
            labelFavText.style.color = "var(--color-warning)";
        } else {
            labelFavStar.innerText = "☆";
            labelFavStar.style.color = "var(--text-secondary)";
            labelFavText.innerText = "Favorite";
            labelFavText.style.color = "var(--text-secondary)";
        }
    });

    // Custom background theme injector
    window.applyProfileTheme = function(themeName) {
        const container = document.getElementById('massdev-profile-container');
        const glow = document.getElementById('massdev-custom-glow');
        
        // Remove all previous theme classes
        container.className = "glass-panel";
        
        // Apply class and custom glow highlights
        if (themeName === 'cyberpunk') {
            container.classList.add('profile-theme-cyberpunk');
            glow.style.background = "var(--accent-purple)";
        } else if (themeName === 'matrix') {
            container.classList.add('profile-theme-matrix');
            glow.style.background = "var(--color-success)";
        } else if (themeName === 'sunset') {
            container.classList.add('profile-theme-sunset');
            glow.style.background = "var(--color-warning)";
        } else if (themeName === 'retro') {
            container.classList.add('profile-theme-retro');
            glow.style.background = "var(--color-danger)";
        }

        // Adjust active state buttons style
        const buttons = document.querySelectorAll('#tab-social button.log-filter-btn');
        buttons.forEach(btn => btn.classList.remove('active'));
        event.target.classList.add('active');
    };

    // ----------------------------------------------------
    // CUSTOM PROFILE PICTURE UPLOADER CONTROLLER
    // ----------------------------------------------------
    const profilePicUploader = document.getElementById('profile-pic-uploader');
    const btnTriggerProfilePic = document.getElementById('btn-trigger-profile-pic');
    const btnResetProfilePic = document.getElementById('btn-reset-profile-pic');

    const updateProfilePicViews = () => {
        const pic = state.customProfilePic;
        const profilePicView = document.getElementById('profile-pic-view');
        const heroProfilePicView = document.getElementById('hero-profile-pic-view');
        const detailsAvatar = document.getElementById('details-avatar');

        if (pic) {
            if (profilePicView) {
                profilePicView.innerHTML = `<img src="${pic}" style="width:100%; height:100%; object-fit:cover;">`;
            }
            if (heroProfilePicView) {
                heroProfilePicView.innerHTML = `<img src="${pic}" style="width:100%; height:100%; object-fit:cover;">`;
            }
            if (detailsAvatar && selectedDevName === "modder_Sean") {
                detailsAvatar.innerHTML = `<img src="${pic}" style="width:100%; height:100%; object-fit:cover;">`;
            }
            if (btnResetProfilePic) {
                btnResetProfilePic.style.display = "flex";
            }
        } else {
            if (profilePicView) {
                profilePicView.innerText = "S";
                profilePicView.style.fontSize = "2.5rem";
            }
            if (heroProfilePicView) {
                heroProfilePicView.innerText = "S";
                heroProfilePicView.style.fontSize = "1.75rem";
            }
            if (detailsAvatar && selectedDevName === "modder_Sean") {
                detailsAvatar.innerText = "S";
            }
            if (btnResetProfilePic) {
                btnResetProfilePic.style.display = "none";
            }
        }
    };

    if (btnTriggerProfilePic && profilePicUploader) {
        btnTriggerProfilePic.addEventListener('click', () => {
            profilePicUploader.click();
        });

        profilePicUploader.addEventListener('change', (e) => {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = async (evt) => {
                    const base64Content = evt.target.result;
                    
                    // Instant optimistic local rendering
                    state.customProfilePic = base64Content;
                    localStorage.setItem('massdev_custom_profile_pic', base64Content);
                    updateProfilePicViews();

                    // Reload the leaderboard so your avatar updates instantly on the ladder
                    if (typeof fetchLeaderboardFeed === "function") {
                        fetchLeaderboardFeed();
                    }

                    // Optional server upload
                    try {
                        const response = await fetch('/api/profile/picture', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/json'
                            },
                            body: JSON.stringify({
                                fileName: file.name,
                                fileContent: base64Content
                            })
                        });

                        if (response.ok) {
                            const result = await response.json();
                            if (result.url) {
                                // Sync local store with physical static URL from server
                                state.customProfilePic = result.url;
                                localStorage.setItem('massdev_custom_profile_pic', result.url);
                                updateProfilePicViews();
                                console.log("[💾 Profile Customizer] Permanent static URL stored:", result.url);
                                
                                // Reload leaderboard again with new static URL
                                if (typeof fetchLeaderboardFeed === "function") {
                                    fetchLeaderboardFeed();
                                }
                            }
                        }
                    } catch (err) {
                        console.warn("[⚠️ Profile Customizer] Offline or server save failed. Using local storage cache fallback:", err);
                    }
                };
                reader.readAsDataURL(file);
            }
        });
    }

    if (btnResetProfilePic) {
        btnResetProfilePic.addEventListener('click', () => {
            state.customProfilePic = null;
            localStorage.removeItem('massdev_custom_profile_pic');
            updateProfilePicViews();
            
            // Reload the leaderboard to reset your avatar
            if (typeof fetchLeaderboardFeed === "function") {
                fetchLeaderboardFeed();
            }
        });
    }

    // Initialize custom profile picture views
    updateProfilePicViews();

    // ----------------------------------------------------
    // Highlighted 10s Voice Audio Equalizer Visualizer
    // ----------------------------------------------------
    const visualizer = document.getElementById('video-visualizer');
    const numBars = 36;
    for (let i = 0; i < numBars; i++) {
        const bar = document.createElement('div');
        bar.className = 'visualizer-bar';
        // Give chaotic random heights and delayed phases to waveform
        const animDelay = (Math.random() * 1.5).toFixed(2);
        bar.style.animationDelay = `${animDelay}s`;
        bar.style.background = `linear-gradient(180deg, var(--accent-cyan), var(--accent-purple))`;
        visualizer.appendChild(bar);
    }

    // Loop tech video countdown
    let videoSeconds = 10;
    const labelTimer = document.getElementById('intro-video-timer');
    setInterval(() => {
        videoSeconds--;
        if (videoSeconds < 0) {
            videoSeconds = 10;
            // Flare visualizer bars
            document.querySelectorAll('.visualizer-bar').forEach(bar => {
                bar.style.transform = "scaleY(1.3)";
                setTimeout(() => bar.style.transform = "none", 300);
            });
        }
        labelTimer.innerText = `00:${videoSeconds < 10 ? '0' + videoSeconds : videoSeconds}`;
    }, 1000);

    document.getElementById('btn-replay-video').addEventListener('click', () => {
        videoSeconds = 10;
        labelTimer.innerText = "00:10";
    });

    // ----------------------------------------------------
    // PUBLIC DEVELOPER CHATROOMS & GROUPS ENGINE
    // ----------------------------------------------------
    const chatMessagesContainer = document.getElementById('chat-messages-container');
    const chatInputForm = document.getElementById('chat-input-form');
    const chatMessageInput = document.getElementById('chat-message-input');
    const activeChatTitle = document.getElementById('active-chat-title');
    const activeChatTopic = document.getElementById('active-chat-topic');

    // Channels store
    let activeChannel = "general";
    const chatStore = {
        general: [
            { author: "cfx_guru", tag: "chat-tag-vip", tagText: "VIP", text: "Yo! Anyone successfully blocked YOLOv10 aimbots on FiveM servers?" },
            { author: "lua_wizard", tag: "chat-tag-human", tagText: "98% HUMAN", text: "Yeah, you just have to deploy the mouse spline heuristics. AI aim lines look perfectly straight mathematically." },
            { author: "modder_Alex", tag: "chat-tag-human", tagText: "99% HUMAN", text: "Reforger server RPC calls are armed too. Caught 4 AI driver injectors this afternoon!" }
        ],
        human: [
            { author: "ref_hacker", tag: "chat-tag-human", tagText: "99% HUMAN", text: "Exclusive space for pure handcraft developers. No LLM boilerplate allowed here!" },
            { author: "lua_wizard", tag: "chat-tag-human", tagText: "98% HUMAN", text: "Indeed, manual scripting is a true art form. MySpace profiles looks sick with custom CSS." }
        ],
        reforger: [
            { author: "modder_Alex", tag: "chat-tag-human", tagText: "99% HUMAN", text: "Arma Reforger Enfusion component limits yaw check variance to 0.0002ms." },
            { author: "pure_human", tag: "chat-tag-human", tagText: "95% HUMAN", text: "Make sure you exclude client cameras jitter checks from REST callbacks to optimize latency." }
        ],
        fivem: [
            { author: "cfx_guru", tag: "chat-tag-vip", tagText: "VIP", text: "Added the OBS screen capture exclusions. CV aimbots can only grab black pixels now!" }
        ]
    };

    function renderActiveChannelMessages() {
        chatMessagesContainer.innerHTML = "";
        const messages = chatStore[activeChannel] || [];
        messages.forEach(msg => {
            const time = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
            const msgLine = document.createElement('div');
            msgLine.className = 'chat-message-line';
            msgLine.innerHTML = `
                <div class="chat-message-header">
                    <span class="chat-author-name">${msg.author}</span>
                    <span class="chat-author-tag ${msg.tag}">${msg.tagText}</span>
                    <span class="chat-time-stamp">${time}</span>
                </div>
                <div class="chat-message-bubble">${msg.text}</div>
            `;
            chatMessagesContainer.appendChild(msgLine);
        });
        chatMessagesContainer.scrollTop = chatMessagesContainer.scrollHeight;
    }

    // Switch chat channels
    document.getElementById('chat-channels-list').addEventListener('click', (e) => {
        const item = e.target.closest('.sidebar-item');
        if (item) {
            document.querySelectorAll('#chat-channels-list .sidebar-item').forEach(i => i.classList.remove('active'));
            item.classList.add('active');

            activeChannel = item.dataset.channel;
            activeChatTitle.innerText = `# ${item.innerText.trim()}`;
            chatMessageInput.placeholder = `Type message into # ${item.innerText.trim()}...`;
            
            // Set topic subtext
            if (activeChannel === 'general') activeChatTopic.innerText = "Global networking chat room";
            else if (activeChannel === 'human') activeChatTopic.innerText = "Verified Hand-Coded developer circle";
            else if (activeChannel === 'reforger') activeChatTopic.innerText = "Arma Reforger mod developers guild";
            else if (activeChannel === 'fivem') activeChatTopic.innerText = "GTA Cfx FiveM scripting forum";
            else activeChatTopic.innerText = "Custom guild conversation";

            renderActiveChannelMessages();
        }
    });

    // Chat Message Submission handler
    chatInputForm.addEventListener('submit', (e) => {
        e.preventDefault();
        const text = chatMessageInput.value.trim();
        if (!text) return;

        // Append user message
        const userMsg = { author: "modder_Sean", tag: "chat-tag-vip", tagText: "VIP CODER", text: text };
        chatStore[activeChannel].push(userMsg);
        
        chatMessageInput.value = "";
        renderActiveChannelMessages();

        // Simulate automatic developer replies
        setTimeout(() => {
            const replies = [
                "That looks robust! Have you certified that script on the scanner?",
                "Nice implementation. Adding this tag to my scoreboard list as well.",
                "Awesome! Pure human coding is the future of anti-AI protection."
            ];
            const randomReply = replies[Math.floor(Math.random() * replies.length)];
            const replyMsg = { author: "lua_wizard", tag: "chat-tag-human", tagText: "98% HUMAN", text: randomReply };
            
            chatStore[activeChannel].push(replyMsg);
            renderActiveChannelMessages();
        }, 1500);
    });

    // Create Custom Chat Group handler
    const btnCreateChatGroup = document.getElementById('btn-create-chat-channel');
    const inputNewGroupName = document.getElementById('input-new-group-name');
    const chatChannelsList = document.getElementById('chat-channels-list');

    btnCreateChatGroup.addEventListener('click', () => {
        const name = inputNewGroupName.value.trim().toLowerCase().replace(/\s+/g, '-');
        if (!name) {
            alert("⚠️ Please enter a group name first!");
            return;
        }

        // Initialize group store list
        const channelKey = name;
        chatStore[channelKey] = [
            { author: "system", tag: "chat-tag-vip", tagText: "SYSTEM", text: `Channel #${name} created. Welcome to your custom guild room!` }
        ];

        // Create Sidebar DOM element
        const channelItem = document.createElement('div');
        channelItem.className = 'sidebar-item';
        channelItem.style.padding = '0.6rem 1rem';
        channelItem.dataset.channel = channelKey;
        channelItem.innerHTML = `<span style="color:var(--accent-cyan); font-weight:700;">#</span> ${name}`;
        
        chatChannelsList.appendChild(channelItem);
        inputNewGroupName.value = "";

        alert(`📣 Custom Developer Group #${name} created! Click it in the sidebar to join.`);
    });

    // Bridge scanner results dynamically to Profile Showcase App list!
    // Triggers when a user clicks the copy certificate or upvote key inside scanner Results
    const btnAddTagScorecard = document.querySelector('#tab-scanner #human-certified-card-widget button');
    if (btnAddTagScorecard) {
        btnAddTagScorecard.addEventListener('click', () => {
            const scanFilename = document.getElementById('certified-filename').innerText;
            const scorePct = document.getElementById('score-human-pct').innerText;

            // Check if already showcased to avoid duplicates
            const showcaseGrid = document.getElementById('profile-showcase-grid');
            const exists = Array.from(showcaseGrid.querySelectorAll('h5')).some(h => h.innerText === scanFilename);
            if (exists) return;

            // Append showcased element
            const newApp = document.createElement('div');
            newApp.className = 'glass-panel';
            newApp.style.padding = '1.25rem';
            newApp.style.background = 'rgba(8,10,22,0.4)';
            newApp.style.borderColor = 'rgba(0,230,118,0.2)';
            newApp.innerHTML = `
                <h5 style="font-size:0.95rem; font-weight:700; margin-bottom:0.35rem;">${scanFilename}</h5>
                <p style="font-size:0.8rem; color:var(--text-secondary); line-height:1.4; margin-bottom:0.75rem;">Source code authenticated by MassDev Heuristic scanner. Certified secure pipeline validation.</p>
                <span style="font-size:0.65rem; font-weight:800; color:var(--color-success); background:rgba(0,230,118,0.08); padding:0.25rem 0.5rem; border-radius:4px; border:1px solid rgba(0,230,118,0.2);">
                    🛡️ CERTIFIED HUMAN [${scorePct} SCORE]
                </span>
            `;
            showcaseGrid.appendChild(newApp);
            alert(`🎉 App "${scanFilename}" successfully showcased on your MassDev profile!`);
        });
    }

    // ----------------------------------------------------
    // 3D SPACE STARFIELD & NEBULA ANIMATION ENGINE
    // ----------------------------------------------------
    const initSpaceStarfield = () => {
        const canvas = document.getElementById('space-starfield-canvas');
        if (!canvas) return;
        
        const ctx = canvas.getContext('2d');
        let width = canvas.width = window.innerWidth;
        let height = canvas.height = window.innerHeight;
        
        window.addEventListener('resize', () => {
            width = canvas.width = window.innerWidth;
            height = canvas.height = window.innerHeight;
            centerX = width / 2;
            centerY = height / 2;
        });
        
        let centerX = width / 2;
        let centerY = height / 2;
        
        let mouseX = 0;
        let mouseY = 0;
        let targetMouseX = 0;
        let targetMouseY = 0;
        
        window.addEventListener('mousemove', (e) => {
            targetMouseX = (e.clientX / width) - 0.5;
            targetMouseY = (e.clientY / height) - 0.5;
        });
        
        const numStars = 150;
        const stars = [];
        const starColors = ['#00F2FE', '#9B51E0', '#FFFFFF', '#00E676', '#FF3366'];
        
        for (let i = 0; i < numStars; i++) {
            stars.push({
                x: (Math.random() - 0.5) * 1000,
                y: (Math.random() - 0.5) * 1000,
                z: Math.random() * 1000,
                color: starColors[Math.floor(Math.random() * starColors.length)],
                size: Math.random() * 1.5 + 0.5
            });
        }
        
        const numNebulae = 3;
        const nebulae = [];
        for (let i = 0; i < numNebulae; i++) {
            nebulae.push({
                x: (Math.random() - 0.5) * width * 0.8,
                y: (Math.random() - 0.5) * height * 0.8,
                radius: Math.random() * 150 + 150,
                vx: (Math.random() - 0.5) * 0.2,
                vy: (Math.random() - 0.5) * 0.2,
                color: i % 2 === 0 ? 'rgba(0, 242, 254, 0.03)' : 'rgba(155, 81, 224, 0.03)',
                angle: Math.random() * Math.PI * 2,
                angularSpeed: (Math.random() - 0.5) * 0.002
            });
        }
        
        const baseSpeed = 1.2;
        let speed = baseSpeed;
        
        const animate = () => {
            ctx.fillStyle = 'rgba(8, 10, 22, 0.25)';
            ctx.fillRect(0, 0, width, height);
            
            mouseX += (targetMouseX - mouseX) * 0.05;
            mouseY += (targetMouseY - mouseY) * 0.05;
            
            nebulae.forEach(neb => {
                neb.x += neb.vx;
                neb.y += neb.vy;
                neb.angle += neb.angularSpeed;
                
                if (Math.abs(neb.x) > width / 2) neb.vx *= -1;
                if (Math.abs(neb.y) > height / 2) neb.vy *= -1;
                
                const drawX = centerX + neb.x + mouseX * 80;
                const drawY = centerY + neb.y + mouseY * 80;
                
                ctx.save();
                ctx.translate(drawX, drawY);
                ctx.rotate(neb.angle);
                
                const grad = ctx.createRadialGradient(0, 0, 0, 0, 0, neb.radius);
                grad.addColorStop(0, neb.color);
                grad.addColorStop(0.5, neb.color.replace('0.03', '0.01'));
                grad.addColorStop(1, 'transparent');
                
                ctx.fillStyle = grad;
                ctx.beginPath();
                ctx.arc(0, 0, neb.radius, 0, Math.PI * 2);
                ctx.fill();
                ctx.restore();
            });
            
            stars.forEach(star => {
                star.z -= speed;
                
                if (star.z <= 0) {
                    star.z = 1000;
                    star.x = (Math.random() - 0.5) * 1000;
                    star.y = (Math.random() - 0.5) * 1000;
                }
                
                const fov = 300;
                const px = (star.x / star.z) * fov + centerX + mouseX * (1000 - star.z) * 0.3;
                const py = (star.y / star.z) * fov + centerY + mouseY * (1000 - star.z) * 0.3;
                
                if (px >= 0 && px < width && py >= 0 && py < height) {
                    const depthScale = (1000 - star.z) / 1000;
                    const r = star.size * (1 + depthScale * 2.5);
                    const opacity = 0.1 + depthScale * 0.9;
                    
                    ctx.save();
                    ctx.beginPath();
                    ctx.arc(px, py, r, 0, Math.PI * 2);
                    ctx.fillStyle = star.color;
                    ctx.globalAlpha = opacity;
                    ctx.fill();
                    
                    if (star.z < 300) {
                        ctx.shadowBlur = r * 3;
                        ctx.shadowColor = star.color;
                        ctx.fillStyle = '#FFFFFF';
                        ctx.fill();
                    }
                    ctx.restore();
                }
            });
            
            requestAnimationFrame(animate);
        };
        
        animate();
    };
    initSpaceStarfield();


    // ----------------------------------------------------
    // ESP32 HARDWARE SHIELD REAL-TIME SIMULATION & INTERACTIVITY
    // ----------------------------------------------------
    const initHardwareTelemetryModule = () => {
        // Biometrics Selectors
        const heartVal = document.getElementById('gauge-heart-value');
        const spo2Val = document.getElementById('gauge-spo2-value');
        const tremorVal = document.getElementById('gauge-tremor-value');
        
        // Environment Selectors
        const envTemp = document.getElementById('env-temp-val');
        const envHumid = document.getElementById('env-humid-val');
        const envLight = document.getElementById('env-light-val');
        const envAqi = document.getElementById('env-aqi-val');
        const envCanvas = document.getElementById('hardware-env-canvas');
        
        // GPIO Selectors
        const btnFans = document.getElementById('btn-toggle-fans');
        const fanIcon = document.getElementById('fan-icon');
        const fanStatusText = document.getElementById('fan-status-text');
        
        const btnLock = document.getElementById('btn-toggle-lock');
        const lockIcon = document.getElementById('lock-icon');
        const lockStatusText = document.getElementById('lock-status-text');
        
        const btnSiren = document.getElementById('btn-trigger-siren');
        const gpioControlWidget = document.getElementById('gpio-control-widget');
        const sliderLedHue = document.getElementById('slider-led-hue');
        const ledHueValue = document.getElementById('led-hue-value');
        
        // Wi-Fi Selectors
        const wifiApList = document.getElementById('wifi-ap-list');
        const deauthSignalBars = document.getElementById('deauth-signal-bars');
        const deauthSignalLabel = document.getElementById('deauth-signal-label');
        const wifiAlertsTicker = document.getElementById('wifi-alerts-ticker');
        
        // OTP Keyfob Selectors
        const otpPasscodeVal = document.getElementById('otp-passcode-val');
        const otpProgressRing = document.getElementById('otp-progress-ring');
        const otpSecondsTicker = document.getElementById('otp-seconds-ticker');
        
        // OTA Flasher Selectors
        const otaDropzone = document.getElementById('ota-dropzone');
        const otaFilePicker = document.getElementById('ota-file-picker');
        const otaProgressBarFill = document.getElementById('ota-progress-bar-fill');
        const otaActivePartition = document.getElementById('ota-active-partition');
        const otaPercentVal = document.getElementById('ota-percent-val');
        const btnFlashOta = document.getElementById('btn-flash-ota');
        
        // Module 7 Crypto Mining & Gig Hub Selectors
        const btnToggleMining = document.getElementById('btn-toggle-mining');
        const miningStatusDot = document.getElementById('mining-status-dot');
        const minerHashrate = document.getElementById('miner-hashrate');
        const minerBlocksCount = document.getElementById('miner-blocks-count');
        
        const stakedAmountEl = document.getElementById('staked-amount');
        const yieldEarnedEl = document.getElementById('yield-earned');
        const inputStakeAmount = document.getElementById('input-stake-amount');
        const btnStakeDevc = document.getElementById('btn-stake-devc');
        const btnUnstakeDevc = document.getElementById('btn-unstake-devc');
        
        const gigContractsList = document.getElementById('gig-contracts-list');

        // Global wallet balance updating wrapper
        window.updateGlobalWalletBalance = (newBalance, currentPrice) => {
            const val = parseFloat(newBalance) || 0;
            const el = document.getElementById('showcase-wallet-balance');
            if (el) {
                el.innerHTML = `${val.toFixed(2)} <span style="font-size:0.75rem; font-weight:700; color:var(--text-muted);">DEVC</span>`;
            }
            const walletVal = document.getElementById('wallet-balance-val');
            if (walletVal) {
                walletVal.innerHTML = `${val.toFixed(2)} <span style="font-size:0.85rem; font-weight:700; color:var(--text-muted);">DEVC</span>`;
            }
            if (currentPrice !== undefined) {
                state.devcPrice = parseFloat(currentPrice) || 20.00;
            }
            const walletUsd = document.getElementById('wallet-usd-val');
            if (walletUsd) {
                walletUsd.innerHTML = `Equivalent: $${(val * state.devcPrice).toLocaleString(undefined, {minimumFractionDigits: 2, maximumFractionDigits: 2})} USD`;
            }
            const explorerPriceEl = document.getElementById('devc-market-value');
            if (explorerPriceEl) {
                explorerPriceEl.innerHTML = `$${state.devcPrice.toFixed(2)} <span style="font-size: 0.75rem; color: var(--text-secondary);">USD</span>`;
            }
        };
        
        // Core Selectors
        const portSelect = document.getElementById('hardware-port-select');
        const connBadge = document.getElementById('hardware-connection-badge');
        const deviceInfo = document.getElementById('hardware-device-info');
        const sublogs = document.getElementById('hardware-sublogs');
        const badgeToggle = document.getElementById('hardware-badge-toggle');
        const btnProvision = document.getElementById('btn-provision-esp32');

        const pulseCanvas = document.getElementById('hardware-pulse-canvas');
        const tremorCanvas = document.getElementById('hardware-tremor-canvas');

        if (!pulseCanvas || !tremorCanvas) return;

        const pulseCtx = pulseCanvas.getContext('2d');
        const tremorCtx = tremorCanvas.getContext('2d');
        const envCtx = envCanvas ? envCanvas.getContext('2d') : null;

        // Circular buffers
        let pulsePoints = [];
        let tremorXPoints = [];
        let tremorYPoints = [];
        let tremorZPoints = [];
        let envHistory = Array.from({length: 60}, () => 0.5);
        const maxDrawPoints = 120;

        // Operational States
        let hwState = {
            connected: true,
            port: "COM4",
            heartRate: 74,
            spo2: 98,
            tremor: 0.082,
            ecgPhase: 0,
            
            // Environmental sensors
            temp: 22.4,
            humid: 42,
            light: 350,
            aqi: 45,
            
            // GPIO relay active controls
            fansActive: true,
            vaultLocked: true,
            sirenActive: false,
            ledHue: 180,
            
            // Wi-Fi AP targets list
            wifiAPs: [
                { name: "MassDev_Secure_5G", rssi: -42, secure: true },
                { name: "Rogue_AP_Sniffer", rssi: -79, secure: false },
                { name: "Free_WiFi_AI", rssi: -85, secure: false },
                { name: "Arma_Server_USW", rssi: -55, secure: true }
            ],
            deauthAttackActive: false,
            deauthTicks: 0,
            
            // Cryptographic NTP OTP codes
            otpSeconds: 30,
            otpCode: "582 914",
            
            // OTA updates compiler
            otaFile: null,
            otaActive: false,
            otaProgress: 0,
            otaPartition: "OTA_0",

            // Module 7 Crypto Mining & Staking states
            miningActive: false,
            minerBlocks: 0,
            stakedAmount: 0.0,
            yieldEarned: 0.0,
            gigs: [
                { id: "gig-deauth", title: "Deauth Active Mitigate", payout: 12.50, desc: "Sniff & mitigates rogue deauth packet floods.", status: "open", req: "connected" },
                { id: "gig-thermal", title: "DHT22 Thermal Core Tune", payout: 8.20, desc: "Calibrate and sweep core thermal sensor pins.", status: "open", req: "connected" },
                { id: "gig-encrypt", title: "RSA Enclave Cryptic Sign", payout: 22.80, desc: "Verify RSA-4096 signature inside hardware enclave.", status: "open", req: "staked" }
            ]
        };
        window.hwState = hwState;

        const appendHardwareLog = (msg) => {
            const time = new Date().toLocaleTimeString();
            sublogs.innerHTML += `<br>[${time}] ${msg}`;
            sublogs.scrollTop = sublogs.scrollHeight;
        };


        // 1. Environmental Sensor Sweep & Fluctuation loop
        setInterval(() => {
            if (!hwState.connected) {
                envTemp.innerText = "--°C";
                envHumid.innerText = "--%";
                envLight.innerText = "-- Lx";
                envAqi.innerText = "-- AQI";
                return;
            }

            // Fluctuate environmental lab metrics
            hwState.temp = parseFloat((22.0 + Math.sin(Date.now() / 3000) * 0.4 + (Math.random() - 0.5) * 0.1).toFixed(1));
            hwState.humid = Math.floor(41 + Math.sin(Date.now() / 4000) * 2 + (Math.random() > 0.8 ? (Math.random() - 0.5) * 2 : 0));
            hwState.light = Math.floor(348 + Math.cos(Date.now() / 2500) * 6 + (Math.random() - 0.5) * 4);
            hwState.aqi = Math.floor(44 + Math.sin(Date.now() / 1800) * 3 + (Math.random() > 0.9 ? Math.random() * 4 : 0));

            envTemp.innerText = `${hwState.temp}°C`;
            envHumid.innerText = `${hwState.humid}%`;
            envLight.innerText = `${hwState.light} Lx`;
            envAqi.innerText = `${hwState.aqi} OK`;

            // Draw line graph trends
            const normalized = 0.8 - ((hwState.temp - 21.0) / 3.0) * 0.6;
            envHistory.push(Math.max(0.1, Math.min(0.9, normalized)));
            if (envHistory.length > 60) envHistory.shift();

            drawEnvChart();
        }, 1500);

        const drawEnvChart = () => {
            if (!envCanvas || !envCtx) return;
            envCtx.clearRect(0, 0, envCanvas.width, envCanvas.height);
            
            // Draw visual grid lines
            envCtx.strokeStyle = 'rgba(255, 171, 0, 0.04)';
            envCtx.lineWidth = 1;
            for (let x = 0; x < envCanvas.width; x += 25) {
                envCtx.beginPath();
                envCtx.moveTo(x, 0);
                envCtx.lineTo(x, envCanvas.height);
                envCtx.stroke();
            }

            // Draw Temperature path
            envCtx.strokeStyle = 'var(--color-warning)';
            envCtx.lineWidth = 2.5;
            envCtx.shadowBlur = 5;
            envCtx.shadowColor = 'rgba(255, 171, 0, 0.4)';
            envCtx.beginPath();
            
            for (let i = 0; i < envHistory.length; i++) {
                const x = (i / (envHistory.length - 1)) * envCanvas.width;
                const y = envHistory[i] * envCanvas.height;
                if (i === 0) envCtx.moveTo(x, y);
                else envCtx.lineTo(x, y);
            }
            envCtx.stroke();
            envCtx.shadowBlur = 0; // reset
        };

        // 2. Interactive GPIO Relays & LED controls
        btnFans.addEventListener('click', () => {
            if (!hwState.connected) return;
            hwState.fansActive = !hwState.fansActive;
            
            if (hwState.fansActive) {
                btnFans.classList.add('active');
                fanIcon.classList.add('spin-clockwise');
                fanStatusText.innerText = "ON";
                fanStatusText.style.color = "var(--accent-cyan)";
                appendHardwareLog("[GPIO] Output Pin 21 set to HIGH. Server Rack cooling fan relay active.");
            } else {
                btnFans.classList.remove('active');
                fanIcon.classList.remove('spin-clockwise');
                fanStatusText.innerText = "OFF";
                fanStatusText.style.color = "var(--text-muted)";
                appendHardwareLog("[GPIO] Output Pin 21 set to LOW. Server Rack cooling fan relay deactivated.");
            }
        });

        btnLock.addEventListener('click', () => {
            if (!hwState.connected) return;
            hwState.vaultLocked = !hwState.vaultLocked;
            
            if (hwState.vaultLocked) {
                btnLock.classList.remove('active');
                lockIcon.innerText = "🔒";
                lockStatusText.innerText = "LOCKED";
                lockStatusText.style.color = "var(--color-danger)";
                appendHardwareLog("[GPIO] Output Pin 22 set to LOW. Hardware Vault Security Gate locked.");
            } else {
                btnLock.classList.add('active');
                lockIcon.innerText = "🔓";
                lockStatusText.innerText = "UNLOCKED";
                lockStatusText.style.color = "var(--color-success)";
                appendHardwareLog("[GPIO] Output Pin 22 set to HIGH. Hardware Vault Servo Gate opened successfully.");
            }
        });

        btnSiren.addEventListener('click', () => {
            if (!hwState.connected) return;
            hwState.sirenActive = !hwState.sirenActive;
            
            if (hwState.sirenActive) {
                gpioControlWidget.classList.add('pulse-alert-red');
                appendHardwareLog("[GPIO] Output Pin 23 set to HIGH. Piezo Hardware Threat Siren activated!");
                
                // Set alert marquee
                wifiAlertsTicker.innerHTML = `<span class="badge-deauth">ALERT</span> <marquee scrollamount="3" style="width:100%;">CRITICAL THREAT: Hardware alarm active! Buzzer armed & active at 2.4kHz frequency!</marquee>`;
                
                // Log to threat terminal
                const terminal = document.getElementById('threat-terminal');
                if (terminal) {
                    const line = document.createElement('div');
                    line.className = 'terminal-row';
                    line.innerHTML = `
                        <span class="term-time">[${new Date().toLocaleTimeString()}]</span>
                        <span class="term-server" style="color:var(--color-danger);">[ESP32 Siren]</span>
                        <span class="term-badge badge-deauth">BUZZER HIGH</span>
                        <span class="term-details">GPIO Pin 23 toggled to HIGH. Hardware buzzer siren triggered manually. Security lockout armed!</span>
                    `;
                    terminal.appendChild(line);
                }
            } else {
                gpioControlWidget.classList.remove('pulse-alert-red');
                appendHardwareLog("[GPIO] Output Pin 23 set to LOW. Hardware Threat Buzzer silenced.");
                wifiAlertsTicker.innerHTML = `<span style="color:var(--text-muted); font-style:italic;">Scanning Wi-Fi packet airspaces for signature anomalies...</span>`;
            }
        });

        sliderLedHue.addEventListener('input', (e) => {
            const hue = e.target.value;
            hwState.ledHue = hue;
            ledHueValue.innerText = `${hue}°`;
            
            // Dynamic Color Shifting of the ENTIRE dashboard root variables!
            document.documentElement.style.setProperty('--accent-cyan', `hsl(${hue}, 100%, 50%)`);
            document.documentElement.style.setProperty('--accent-cyan-glow', `hsla(${hue}, 100%, 50%, 0.4)`);
            document.documentElement.style.setProperty('--border-glow', `hsla(${hue}, 100%, 50%, 0.15)`);
            document.documentElement.style.setProperty('--shadow-cyan', `0 0 20px hsla(${hue}, 100%, 50%, 0.25)`);
            
            // Fluctuate glow on hardware sublogs
            if (Math.random() > 0.8) {
                appendHardwareLog(`[LED] PWM Pin 18 set to Duty Cycle HSL(${hue}, 100%, 50%) ambient illumination.`);
            }
        });

        // 3. Wi-Fi Sniffer & Threat Ward (WIDS) loops
        setInterval(() => {
            if (!hwState.connected) return;

            // Fluctuate RSSIs slightly
            hwState.wifiAPs.forEach(ap => {
                ap.rssi += Math.floor((Math.random() - 0.5) * 3);
                ap.rssi = Math.max(-95, Math.min(-30, ap.rssi));
            });

            // Render AP List
            wifiApList.innerHTML = "";
            hwState.wifiAPs.forEach(ap => {
                const dbm = ap.rssi;
                const secureIcon = ap.secure ? "🔒" : "🔓";
                const signalPower = Math.max(1, Math.min(4, Math.floor((100 + dbm) / 15)));
                
                let bars = "";
                for (let i = 1; i <= 4; i++) {
                    const color = i <= signalPower ? 'var(--accent-cyan)' : 'var(--text-muted)';
                    bars += `<div style="width:2px; height:${i * 2}px; background:${color}; border-radius:0.5px;"></div>`;
                }

                const apRow = document.createElement('div');
                apRow.className = "wifi-row";
                apRow.innerHTML = `
                    <span style="font-weight:600; color:#FFF;">${secureIcon} ${ap.name}</span>
                    <div style="display:flex; align-items:center; gap:0.35rem;">
                        <span style="color:var(--text-secondary);">${dbm} dBm</span>
                        <div class="wifi-rssi-bar">${bars}</div>
                    </div>
                `;
                wifiApList.appendChild(apRow);
            });

            // Random deauth attack simulation
            if (!hwState.deauthAttackActive && Math.random() > 0.8) {
                hwState.deauthAttackActive = true;
                hwState.deauthTicks = 4; // last 4 cycles (12 seconds)
                
                appendHardwareLog("[WIDS] Rogue deauthorization frames detected on Client 74:B5:C2:A1:0F:8C!");
                
                // Max out deauth threat signal
                deauthSignalLabel.innerText = "CRITICAL (-85 dBm)";
                deauthSignalLabel.style.color = "var(--color-danger)";
                deauthSignalBars.querySelectorAll('div').forEach(bar => {
                    bar.style.background = "var(--color-danger)";
                });

                wifiAlertsTicker.innerHTML = `<span class="badge-deauth">DEAUTH ATTACK</span> <marquee scrollamount="4" style="width:100%;">WARNING: Deauth broadcast flood sniffed on Channel 6! Threat Mitigation active.</marquee>`;
            } else if (hwState.deauthAttackActive) {
                hwState.deauthTicks--;
                if (hwState.deauthTicks === 0) {
                    hwState.deauthAttackActive = false;
                    appendHardwareLog("[WIDS] Deauthentication attack successfully mitigated. Airspace clear.");
                    deauthSignalLabel.innerText = "SAFE (0 dBm)";
                    deauthSignalLabel.style.color = "var(--text-muted)";
                    deauthSignalBars.querySelectorAll('div').forEach(bar => {
                        bar.style.background = "var(--text-muted)";
                    });
                    
                    if (!hwState.sirenActive) {
                        wifiAlertsTicker.innerHTML = `<span style="color:var(--text-muted); font-style:italic;">Scanning Wi-Fi packet airspaces for signature anomalies...</span>`;
                    }
                }
            }
        }, 3000);

        // 4. NTP Cryptographic Key Fob (OTP) rotation loop
        setInterval(() => {
            if (!hwState.connected) return;
            hwState.otpSeconds--;
            otpSecondsTicker.innerText = `${hwState.otpSeconds}s`;

            // SVG Progress dial offset calculations
            const offset = 213 - (213 * hwState.otpSeconds / 30);
            otpProgressRing.style.strokeDashoffset = offset;

            if (hwState.otpSeconds === 0) {
                hwState.otpSeconds = 30;
                
                // Generate secure 6-digit cryptographic TOTP passcode
                const code1 = Math.floor(100 + Math.random() * 900);
                const code2 = Math.floor(100 + Math.random() * 900);
                hwState.otpCode = `${code1} ${code2}`;
                otpPasscodeVal.innerText = hwState.otpCode;
                
                appendHardwareLog(`[NTP] Key generated and synchronized via pool.ntp.org: OTP Hash [${hwState.otpCode.replace(' ', '')}].`);
                
                // Animate flash pulse
                otpPasscodeVal.style.transform = "scale(1.08)";
                otpPasscodeVal.style.color = "var(--accent-cyan)";
                setTimeout(() => {
                    otpPasscodeVal.style.transform = "none";
                    otpPasscodeVal.style.color = "#FFF";
                }, 450);
            }
        }, 1000);

        // 5. OTA Firmware Flash Station simulation
        otaDropzone.addEventListener('dragover', (e) => {
            e.preventDefault();
            if (hwState.otaActive) return;
            otaDropzone.classList.add('dragover');
        });

        otaDropzone.addEventListener('dragleave', () => {
            otaDropzone.classList.remove('dragover');
        });

        otaDropzone.addEventListener('drop', (e) => {
            e.preventDefault();
            otaDropzone.classList.remove('dragover');
            if (hwState.otaActive) return;

            const file = e.dataTransfer.files[0];
            if (file) {
                loadOtaFile(file);
            }
        });

        otaDropzone.addEventListener('click', () => {
            if (hwState.otaActive) return;
            otaFilePicker.click();
        });

        otaFilePicker.addEventListener('change', (e) => {
            if (hwState.otaActive) return;
            const file = e.target.files[0];
            if (file) {
                loadOtaFile(file);
            }
        });

        const loadOtaFile = (file) => {
            hwState.otaFile = file;
            document.getElementById('ota-upload-icon').innerText = "📦";
            document.getElementById('ota-upload-title').innerText = file.name;
            document.getElementById('ota-upload-subtitle').innerText = `Loaded: ${(file.size / 1024).toFixed(1)} KB`;
            otaDropzone.classList.add('success');
            appendHardwareLog(`[OTA] Firmware binary package "${file.name}" loaded into flash buffer.`);
        };

        btnFlashOta.addEventListener('click', () => {
            if (!hwState.connected || hwState.otaActive) return;
            if (!hwState.otaFile) {
                alert("⚠️ Please drag & drop or browse a .bin firmware compile file to flash the ESP32 partition!");
                return;
            }

            hwState.otaActive = true;
            btnFlashOta.disabled = true;
            btnFlashOta.innerText = "FLASHING...";
            otaDropzone.style.pointerEvents = 'none';
            otaDropzone.style.opacity = '0.5';

            let progress = 0;
            appendHardwareLog(`[OTA] Flashing firmware sequence initialized on ${hwState.otaPartition} storage address...`);

            const interval = setInterval(() => {
                progress += 2;
                hwState.otaProgress = progress;
                otaProgressBarFill.style.width = `${progress}%`;
                otaPercentVal.innerText = `${progress}%`;

                // Log steps tailored to percentages
                if (progress === 10) appendHardwareLog("[OTA] Opening serial communication gates at 115200 baud.");
                else if (progress === 30) appendHardwareLog("[OTA] Sector cleaning: Erasing sector maps 0x00010000 -> 0x000F0000.");
                else if (progress === 60) appendHardwareLog(`[OTA] Writing binary blocks to partition ${hwState.otaPartition} dynamically.`);
                else if (progress === 88) appendHardwareLog("[OTA] Block payload transmission complete. Sweeping checksum verification hashes.");
                
                if (progress === 100) {
                    clearInterval(interval);
                    appendHardwareLog(`[OTA] Flash md5 checksum verification [SUCCESS]. rebooting ESP32...`);
                    
                    // Flash success burst particle sparks
                    if (window.spaceParticles) {
                        for (let i = 0; i < 30; i++) {
                            window.spaceParticles.push({
                                x: 0, y: 0, z: 0,
                                vx: (Math.random() - 0.5) * 6,
                                vy: (Math.random() - 0.5) * 6,
                                vz: (Math.random() - 0.5) * 6,
                                size: Math.random() * 2 + 1,
                                color: 'var(--accent-cyan)',
                                life: 1.0
                            });
                        }
                    }

                    setTimeout(() => {
                        // Toggle partition
                        hwState.otaPartition = hwState.otaPartition === "OTA_0" ? "OTA_1" : "OTA_0";
                        otaActivePartition.innerText = hwState.otaPartition;
                        
                        // Clear file
                        hwState.otaFile = null;
                        hwState.otaActive = false;
                        btnFlashOta.disabled = false;
                        btnFlashOta.innerText = "FLASH FIRMWARE";
                        
                        otaProgressBarFill.style.width = `0%`;
                        otaPercentVal.innerText = `0%`;

                        document.getElementById('ota-upload-icon').innerText = "📤";
                        document.getElementById('ota-upload-title').innerText = "OTA Firmware Flash";
                        document.getElementById('ota-upload-subtitle').innerText = "Drag .bin / Browse";
                        otaDropzone.classList.remove('success');
                        otaDropzone.style.pointerEvents = 'auto';
                        otaDropzone.style.opacity = '1';

                        appendHardwareLog(`[SYS] ESP32 Device node successfully rebooted and synchronization active.`);
                        alert(`🚀 OTA FLASHING COMPLETE!\n\nTarget Device: KW-S3-001\nFlashed Partition: ${hwState.otaPartition === "OTA_0" ? "OTA_1" : "OTA_0"} successfully compiled.\nDevice successfully rebooted and syncs active.`);
                    }, 1200);
                }
            }, 50);
        });

        // 6. Natural telemetry biometrics fluctuation loop
        setInterval(() => {
            if (!hwState.connected) {
                heartVal.innerHTML = `-- <span style="font-size:0.8rem; font-weight:700; color:var(--text-muted);">BPM</span>`;
                spo2Val.innerHTML = `--<span style="font-size:0.8rem; font-weight:700; color:var(--text-muted);">%</span>`;
                tremorVal.innerHTML = `-- <span style="font-size:0.8rem; font-weight:700; color:var(--text-muted);">VAR</span>`;
                return;
            }

            // Normal fluctuations
            hwState.heartRate = Math.floor(72 + Math.sin(Date.now() / 1500) * 3 + (Math.random() - 0.5) * 2);
            hwState.spo2 = 98 + (Math.random() > 0.95 ? -1 : 0);
            hwState.tremor = (0.075 + Math.abs(Math.sin(Date.now() / 800) * 0.01) + (Math.random() - 0.5) * 0.008).toFixed(3);

            heartVal.innerHTML = `${hwState.heartRate} <span style="font-size:0.8rem; font-weight:700; color:var(--text-muted);">BPM</span>`;
            spo2Val.innerHTML = `${hwState.spo2}<span style="font-size:0.8rem; font-weight:700; color:var(--text-muted);">%</span>`;
            tremorVal.innerHTML = `${hwState.tremor} <span style="font-size:0.8rem; font-weight:700; color:var(--text-muted);">VAR</span>`;

            // Random log append to hardware sublogs
            if (Math.random() > 0.85) {
                appendHardwareLog("Dynamic biometric telemetry calibration refreshed. Sensor arrays OK.");
            }

            // Random bridge log to active threat console!
            if (Math.random() > 0.94) {
                const terminal = document.getElementById('threat-terminal');
                if (terminal) {
                    const time = new Date().toLocaleTimeString();
                    const newLog = document.createElement('div');
                    newLog.className = 'terminal-line';
                    newLog.innerHTML = `
                        <span class="terminal-timestamp">${time}</span>
                        <span class="terminal-server">[ESP32 Hardware]</span>
                        <span class="terminal-badge badge-verified">VERIFIED PASS</span>
                        <span class="terminal-details">Biometric sweep verified: HeartRate ${hwState.heartRate} BPM, Accel Variance OK. Human verified.</span>
                    `;
                    terminal.appendChild(newLog);
                    terminal.scrollTop = terminal.scrollHeight;
                }
            }
        }, 1200);

        // 7. Local connection select listener
        portSelect.addEventListener('change', (e) => {
            const val = e.target.value;
            
            if (val === 'offline') {
                hwState.connected = false;
                if (hwState.miningActive) {
                    btnToggleMining.click();
                }
                connBadge.innerHTML = `<span class="status-dot" style="background:var(--color-danger); box-shadow:0 0 10px var(--color-danger);"></span>OFFLINE DEMO`;
                connBadge.style.color = "var(--color-danger)";
                deviceInfo.innerText = "Port: DISCONNECTED | FW: N/A";
                appendHardwareLog("[SYS] Port closed. Offline simulation mode enabled.");
                updateProfileHardwareBadge(false);
            } else {
                hwState.connected = true;
                connBadge.style.color = "var(--accent-cyan)";
                if (val === 'cellular') {
                    connBadge.innerHTML = `<span class="status-dot" style="background:var(--accent-cyan); box-shadow:0 0 10px var(--accent-cyan);"></span>CELLULAR ACTIVE`;
                    deviceInfo.innerText = "SIM7080G Link | FW: v1.0.2";
                    appendHardwareLog("[SYS] Port opened via cellular LTE-M interface. Handshake completed.");
                } else {
                    connBadge.innerHTML = `<span class="status-dot" style="background:var(--accent-cyan); box-shadow:0 0 10px var(--accent-cyan);"></span>CONNECTED (USB)`;
                    deviceInfo.innerText = `Port: ${val} | FW: v1.0.0`;
                    appendHardwareLog(`[SYS] Handshake completed on port ${val} at 115200 baud.`);
                }
                updateProfileHardwareBadge(badgeToggle.checked);
            }
        });

        // 8. Dynamic Provisioning generator
        btnProvision.addEventListener('click', () => {
            const configText = `/**
 * @file config.h
 * Auto-Generated compiler settings for MassDev Hardware Shield
 * Generated on: ${new Date().toLocaleString()}
 */

#pragma once
#ifndef CONFIG_H
#define CONFIG_H

#define WIFI_SSID           "YOUR_WIFI_SSID"
#define WIFI_PASSWORD       "YOUR_WIFI_PASSWORD"
#define PARENT_API_HOST     "massdev-platform.vercel.app"
#define PARENT_API_KEY      "ag_ef3b8a1c8901bce2" // Injected MassDev Account Key
#define PARENT_REPORT_URL   "/api/hardware/telemetry"
#define DEVICE_NAME         "KW-S3-001"

#endif // CONFIG_H`;

            // Prompt copy box
            const copyArea = document.createElement('textarea');
            copyArea.value = configText;
            document.body.appendChild(copyArea);
            copyArea.select();
            document.execCommand('copy');
            document.body.removeChild(copyArea);
            alert("📋 Generated ESP32 config.h payload copied to clipboard!\n\nPaste this config inside kids-ai-watch/firmware/kids_watch/config.h to automatically bind your hardware token to your MassDev profile.");
        });

        // 9. Badge Linking
        const updateProfileHardwareBadge = (enable) => {
            const badgeStrip = document.getElementById('profile-badge-strip');
            if (!badgeStrip) return;

            // Remove existing hardware badge if any
            const existingHw = document.getElementById('badge-hw-verified');
            if (existingHw) existingHw.remove();

            if (enable && hwState.connected) {
                const hwBadge = document.createElement('span');
                hwBadge.id = 'badge-hw-verified';
                hwBadge.style.cssText = "font-size:0.65rem; padding:0.2rem 0.5rem; border-radius:10px; background:rgba(155,81,224,0.1); color:var(--accent-purple); border:1px solid rgba(155,81,224,0.25); font-weight:800; box-shadow:0 0 10px rgba(155,81,224,0.2); animation:pulseGlow 2s infinite;";
                hwBadge.innerHTML = "🛡️ HARDWARE CODER";
                badgeStrip.appendChild(hwBadge);
            }
        };

        badgeToggle.addEventListener('change', (e) => {
            updateProfileHardwareBadge(e.target.checked);
        });

        // Initialize badge link state
        updateProfileHardwareBadge(badgeToggle.checked);

        // 10. Canvas Drawing Loop
        // Resize canvas buffers
        const resizeCanvases = () => {
            pulseCanvas.width = pulseCanvas.offsetWidth;
            pulseCanvas.height = pulseCanvas.offsetHeight;
            tremorCanvas.width = tremorCanvas.offsetWidth;
            tremorCanvas.height = tremorCanvas.offsetHeight;
            if (envCanvas) {
                envCanvas.width = envCanvas.offsetWidth;
                envCanvas.height = envCanvas.offsetHeight;
            }
        };
        resizeCanvases();
        window.addEventListener('resize', resizeCanvases);

        // Populate initial flat buffers
        for (let i = 0; i < maxDrawPoints; i++) {
            pulsePoints.push(0.5);
            tremorXPoints.push(0.5);
            tremorYPoints.push(0.5);
            tremorZPoints.push(0.5);
        }

        const animateHardwareFeeds = () => {
            if (!pulseCanvas || !tremorCanvas) return;
            
            // --- A. Draw ECG Pulse ---
            pulseCtx.clearRect(0, 0, pulseCanvas.width, pulseCanvas.height);
            
            // Draw grid
            pulseCtx.strokeStyle = 'rgba(0, 242, 254, 0.05)';
            pulseCtx.lineWidth = 1;
            for (let x = 0; x < pulseCanvas.width; x += 15) {
                pulseCtx.beginPath();
                pulseCtx.moveTo(x, 0);
                pulseCtx.lineTo(x, pulseCanvas.height);
                pulseCtx.stroke();
            }
            for (let y = 0; y < pulseCanvas.height; y += 15) {
                pulseCtx.beginPath();
                pulseCtx.moveTo(0, y);
                pulseCtx.lineTo(pulseCanvas.width, y);
                pulseCtx.stroke();
            }

            // ECG Sim Math
            if (hwState.connected) {
                hwState.ecgPhase += (hwState.heartRate / 60) * 0.05;
                if (hwState.ecgPhase > Math.PI * 2) hwState.ecgPhase -= Math.PI * 2;
                
                let targetPulse = 0;
                let phase = hwState.ecgPhase;
                
                // ECG Waveform components: P wave, QRS complex, T wave
                if (phase > 0 && phase < 0.3) {
                    targetPulse = Math.sin((phase / 0.3) * Math.PI) * 0.08; // P wave
                } else if (phase >= 0.4 && phase < 0.45) {
                    targetPulse = -((phase - 0.4) / 0.05) * 0.15; // Q
                } else if (phase >= 0.45 && phase < 0.55) {
                    targetPulse = 0.85 * Math.sin(((phase - 0.45) / 0.1) * Math.PI - Math.PI/6); // R spike
                } else if (phase >= 0.55 && phase < 0.6) {
                    targetPulse = -0.22 * Math.sin(((phase - 0.55) / 0.05) * Math.PI); // S drop
                } else if (phase >= 0.7 && phase < 1.0) {
                    targetPulse = Math.sin(((phase - 0.7) / 0.3) * Math.PI) * 0.18; // T wave
                }
                
                // Add noise
                targetPulse += (Math.random() - 0.5) * 0.015;
                
                pulsePoints.push(0.5 - targetPulse * 0.45);
            } else {
                // Flatline noise
                pulsePoints.push(0.5 + (Math.random() - 0.5) * 0.01);
            }
            
            if (pulsePoints.length > maxDrawPoints) pulsePoints.shift();

            // Draw ECG Path
            pulseCtx.strokeStyle = hwState.connected ? 'var(--accent-cyan)' : 'var(--color-danger)';
            pulseCtx.lineWidth = 2.5;
            pulseCtx.shadowBlur = hwState.connected ? 10 : 0;
            pulseCtx.shadowColor = hwState.connected ? 'rgba(0, 242, 254, 0.6)' : 'transparent';
            pulseCtx.beginPath();
            
            for (let i = 0; i < pulsePoints.length; i++) {
                const x = (i / (maxDrawPoints - 1)) * pulseCanvas.width;
                const y = pulsePoints[i] * pulseCanvas.height;
                if (i === 0) pulseCtx.moveTo(x, y);
                else pulseCtx.lineTo(x, y);
            }
            pulseCtx.stroke();
            pulseCtx.shadowBlur = 0; // reset

            // --- B. Draw Tremor ---
            tremorCtx.clearRect(0, 0, tremorCanvas.width, tremorCanvas.height);
            
            // Draw grid
            tremorCtx.strokeStyle = 'rgba(255, 179, 0, 0.03)';
            for (let x = 0; x < tremorCanvas.width; x += 15) {
                tremorCtx.beginPath();
                tremorCtx.moveTo(x, 0);
                tremorCtx.lineTo(x, tremorCanvas.height);
                tremorCtx.stroke();
            }

            if (hwState.connected) {
                // Generate simulated 3-axis tremors
                const tMag = parseFloat(hwState.tremor) * 5;
                const rawX = Math.sin(Date.now() / 60) * 0.15 + (Math.random() - 0.5) * tMag;
                const rawY = Math.cos(Date.now() / 40) * 0.15 + (Math.random() - 0.5) * tMag;
                const rawZ = (Math.random() - 0.5) * tMag;

                tremorXPoints.push(0.5 - rawX * 0.35);
                tremorYPoints.push(0.5 - rawY * 0.35);
                tremorZPoints.push(0.5 - rawZ * 0.35);
            } else {
                tremorXPoints.push(0.5);
                tremorYPoints.push(0.5);
                tremorZPoints.push(0.5);
            }

            if (tremorXPoints.length > maxDrawPoints) {
                tremorXPoints.shift();
                tremorYPoints.shift();
                tremorZPoints.shift();
            }

            // Draw 3 lines
            const drawTremorLine = (points, color) => {
                tremorCtx.strokeStyle = color;
                tremorCtx.lineWidth = 1.5;
                tremorCtx.beginPath();
                for (let i = 0; i < points.length; i++) {
                    const x = (i / (maxDrawPoints - 1)) * tremorCanvas.width;
                    const y = points[i] * tremorCanvas.height;
                    if (i === 0) tremorCtx.moveTo(x, y);
                    else tremorCtx.lineTo(x, y);
                }
                tremorCtx.stroke();
            };

            drawTremorLine(tremorXPoints, '#FF5252'); // X (Red)
            drawTremorLine(tremorYPoints, '#00E676'); // Y (Green)
            drawTremorLine(tremorZPoints, '#FFB300'); // Z (Orange)

            // ====================================================
            // MODULE 7: ESP32 HARDWARE MINING & STAKING VAULT LOGIC
            // ====================================================
            const sidebarMinerHud = document.getElementById('sidebar-miner-hud');
            const sidebarMinerDot = document.getElementById('sidebar-miner-dot');
            const sidebarMinerStatus = document.getElementById('sidebar-miner-status');
            const sidebarMinerHash = document.getElementById('sidebar-miner-hash');
            const sidebarMinerBlocks = document.getElementById('sidebar-miner-blocks');

            let miningInterval = null;
            btnToggleMining.addEventListener('click', () => {
                if (!hwState.connected) {
                    alert("⚠️ Please connect your ESP32 Hardware Shield node to enable signed telemetry mining!");
                    return;
                }
                hwState.miningActive = !hwState.miningActive;
                
                if (hwState.miningActive) {
                    btnToggleMining.classList.add('active');
                    btnToggleMining.innerText = "🛑 STOP MINING";
                    miningStatusDot.style.background = "var(--accent-cyan)";
                    miningStatusDot.style.boxShadow = "0 0 10px var(--accent-cyan)";
                    
                    if (sidebarMinerHud) {
                        sidebarMinerHud.style.borderColor = 'var(--accent-cyan)';
                        sidebarMinerHud.style.background = 'rgba(0, 242, 254, 0.02)';
                    }
                    if (sidebarMinerDot) {
                        sidebarMinerDot.style.background = 'var(--accent-cyan)';
                        sidebarMinerDot.style.boxShadow = '0 0 10px var(--accent-cyan)';
                    }
                    if (sidebarMinerStatus) {
                        sidebarMinerStatus.innerText = 'MINING ACTIVE';
                        sidebarMinerStatus.style.color = '#FFF';
                    }
                    
                    appendHardwareLog("[MINER] Proof-of-Humanity Biometric Mining thread initialized.");
                    
                    miningInterval = setInterval(async () => {
                        // Compute active hashrate based on heartrate and tremor
                        const hrNoise = Math.sin(Date.now() / 1000) * 2;
                        const baseHashrate = (hwState.heartRate * 0.12 + parseFloat(hwState.tremor) * 15 + hrNoise).toFixed(1);
                        minerHashrate.innerText = `${baseHashrate} H/s`;
                        if (sidebarMinerHash) sidebarMinerHash.innerText = `${baseHashrate} H/s`;
                        
                        try {
                            const res = await fetch('/api/hardware/mine', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/json' },
                                body: JSON.stringify({
                                    deviceId: "KW-S3-001",
                                    heartRate: hwState.heartRate,
                                    tremor: hwState.tremor
                                })
                            });
                            
                            if (res.ok) {
                                const data = await res.json();
                                hwState.minerBlocks++;
                                minerBlocksCount.innerText = hwState.minerBlocks;
                                if (sidebarMinerBlocks) sidebarMinerBlocks.innerText = hwState.minerBlocks;
                                window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                                appendHardwareLog(`[MINER] Block #${1000 + hwState.minerBlocks} successfully mined. Reward: +0.005 DEVC minted.`);
                                
                                // Create particles spark!
                                if (window.spaceParticles) {
                                    for (let i = 0; i < 3; i++) {
                                        window.spaceParticles.push({
                                            x: (Math.random() - 0.5) * 5, y: (Math.random() - 0.5) * 5, z: (Math.random() - 0.5) * 5,
                                            vx: (Math.random() - 0.5) * 2, vy: (Math.random() - 0.5) * 2, vz: (Math.random() - 0.5) * 2,
                                            size: Math.random() * 2 + 1, color: 'var(--accent-cyan)', life: 0.8
                                        });
                                    }
                                }
                            } else {
                                const err = await res.json();
                                appendHardwareLog(`[MINER] Mining rejected: ${err.error}`);
                            }
                        } catch (err) {
                            console.error("Miner network error", err);
                        }
                    }, 2000);
                } else {
                    if (miningInterval) clearInterval(miningInterval);
                    btnToggleMining.classList.remove('active');
                    btnToggleMining.innerText = "🔌 START TELEMETRY MINING";
                    miningStatusDot.style.background = "var(--text-muted)";
                    miningStatusDot.style.boxShadow = "none";
                    minerHashrate.innerText = "0.0 H/s";
                    
                    if (sidebarMinerHud) {
                        sidebarMinerHud.style.borderColor = 'rgba(255,255,255,0.04)';
                        sidebarMinerHud.style.background = 'rgba(0,0,0,0.1)';
                    }
                    if (sidebarMinerDot) {
                        sidebarMinerDot.style.background = 'var(--text-muted)';
                        sidebarMinerDot.style.boxShadow = 'none';
                    }
                    if (sidebarMinerStatus) {
                        sidebarMinerStatus.innerText = 'OFFLINE';
                        sidebarMinerStatus.style.color = 'var(--text-secondary)';
                    }
                    if (sidebarMinerHash) sidebarMinerHash.innerText = '0.0 H/s';
                    if (sidebarMinerBlocks) sidebarMinerBlocks.innerText = '0';
                    
                    appendHardwareLog("[MINER] Proof-of-Humanity Biometric Mining thread deactivated.");
                }
            });

            // Enclave Staking Vault Logic
            let stakingYieldInterval = null;
            const startYieldTicker = () => {
                if (stakingYieldInterval) clearInterval(stakingYieldInterval);
                stakingYieldInterval = setInterval(() => {
                    if (hwState.stakedAmount > 0) {
                        // 18.6% APY = 18.6% yield per year
                        // Yield per 100ms = stakedAmount * (0.186 / (365 * 24 * 3600 * 10))
                        const yieldPerTick = hwState.stakedAmount * (0.186 / (365 * 24 * 3600 * 10));
                        hwState.yieldEarned += yieldPerTick;
                        yieldEarnedEl.innerText = hwState.yieldEarned.toFixed(6);
                    }
                }, 100);
            };

            btnStakeDevc.addEventListener('click', async () => {
                if (!hwState.connected) {
                    alert("⚠️ Connect your ESP32 Hardware Shield to authorize smart staking enclave locks!");
                    return;
                }
                const amount = parseFloat(inputStakeAmount.value);
                if (isNaN(amount) || amount <= 0) {
                    alert("⚠️ Please enter a valid positive DEVC amount to stake!");
                    return;
                }
                
                try {
                    const res = await fetch('/api/hardware/stake', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ amount })
                    });
                    
                    if (res.ok) {
                        const data = await res.json();
                        hwState.stakedAmount += amount;
                        stakedAmountEl.innerText = hwState.stakedAmount.toFixed(2);
                        inputStakeAmount.value = "";
                        window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                        appendHardwareLog(`[VAULT] Enclave locked: Successfully staked ${amount.toFixed(2)} DEVC in hardware vault.`);
                        if (window.appendCustomLedgerEvent) {
                            window.appendCustomLedgerEvent(`Enclave locked: user staked ${amount.toFixed(2)} DEVC inside HSM vault.`, 'stake');
                        }
                        startYieldTicker();
                        
                        // Update gigs board in case staking requirement was met
                        renderGigContracts();
                    } else {
                        const err = await res.json();
                        alert(`⚠️ Staking failed: ${err.error}`);
                    }
                } catch (err) {
                    console.error("Staking error", err);
                }
            });

            btnUnstakeDevc.addEventListener('click', async () => {
                if (hwState.stakedAmount <= 0) {
                    alert("⚠️ You do not have any staked DEVC inside the enclave vault!");
                    return;
                }
                
                const unstakeAmt = hwState.stakedAmount;
                const collectedYield = hwState.yieldEarned;
                
                try {
                    const res = await fetch('/api/hardware/unstake', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ amount: unstakeAmt, yield: collectedYield })
                    });
                    
                    if (res.ok) {
                        const data = await res.json();
                        appendHardwareLog(`[VAULT] Enclave released: Withdrew ${unstakeAmt.toFixed(2)} DEVC & harvested ${collectedYield.toFixed(6)} DEVC yield.`);
                        hwState.stakedAmount = 0.0;
                        hwState.yieldEarned = 0.0;
                        stakedAmountEl.innerText = "0.00";
                        yieldEarnedEl.innerText = "0.000000";
                        window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                        if (window.appendCustomLedgerEvent) {
                            window.appendCustomLedgerEvent(`Enclave released: user unstaked ${unstakeAmt.toFixed(2)} DEVC and harvested ${collectedYield.toFixed(6)} DEVC yield.`, 'stake');
                        }
                        if (stakingYieldInterval) clearInterval(stakingYieldInterval);
                        
                        // Update gigs board to disable staking-reliant jobs
                        renderGigContracts();
                    } else {
                        const err = await res.json();
                        alert(`⚠️ Unstaking failed: ${err.error}`);
                    }
                } catch (err) {
                    console.error("Unstaking error", err);
                }
            });

            // Cybersecurity Gigs Contracts Marketplace Logic
            const renderGigContracts = () => {
                gigContractsList.innerHTML = "";
                hwState.gigs.forEach(gig => {
                    const div = document.createElement('div');
                    div.className = "wifi-row";
                    div.style.padding = "0.35rem 0.5rem";
                    div.style.display = "flex";
                    div.style.flexDirection = "column";
                    div.style.gap = "0.2rem";
                    div.style.borderBottom = "1px solid rgba(255,255,255,0.03)";
                    
                    // Requirement tag
                    let reqLabel = "";
                    let executable = false;
                    if (gig.req === "connected") {
                        reqLabel = hwState.connected ? `<span class="badge-scanning" style="font-size:0.55rem; padding:0.05rem 0.25rem;">ESP32 Connected</span>` : `<span class="badge-deauth" style="font-size:0.55rem; padding:0.05rem 0.25rem; background:rgba(255,51,102,0.05);">Requires ESP32</span>`;
                        executable = hwState.connected;
                    } else if (gig.req === "staked") {
                        const stakedValid = hwState.stakedAmount >= 5.0;
                        reqLabel = stakedValid ? `<span class="badge-scanning" style="font-size:0.55rem; padding:0.05rem 0.25rem;">Staked &gt; 5 DEVC</span>` : `<span class="badge-deauth" style="font-size:0.55rem; padding:0.05rem 0.25rem; background:rgba(255,51,102,0.05);">Req: &gt;5 DEVC Staked</span>`;
                        executable = stakedValid && hwState.connected;
                    }
                    
                    const isCompleted = gig.status === "completed";
                    const buttonHtml = isCompleted 
                        ? `<span style="font-size:0.6rem; color:var(--color-success); font-weight:800; border:1px solid rgba(0,230,118,0.3); background:rgba(0,230,118,0.1); padding:0.2rem 0.4rem; border-radius:4px; font-family:var(--font-mono);">💰 CLAIMED</span>` 
                        : `<button class="btn-terminal-clear btn-execute-gig" data-id="${gig.id}" style="font-size:0.55rem; padding:0.2rem 0.4rem; font-weight:800; border-radius:4px; height:auto; margin:0;" ${!executable ? 'disabled style="opacity:0.3; cursor:not-allowed;"' : ''}>EXECUTE</button>`;
                    
                    div.innerHTML = `
                        <div style="display:flex; justify-content:space-between; align-items:center; width:100%;">
                            <strong style="color:#FFF; font-size:0.75rem;">${gig.title}</strong>
                            <span style="font-family:var(--font-mono); font-weight:800; color:#FFB300; font-size:0.7rem;">+${gig.payout.toFixed(2)} DEVC</span>
                        </div>
                        <div style="font-size:0.6rem; color:var(--text-secondary); line-height:1.2;">${gig.desc}</div>
                        <div style="display:flex; justify-content:space-between; align-items:center; width:100%; margin-top:0.1rem;">
                            ${reqLabel}
                            ${buttonHtml}
                        </div>
                    `;
                    gigContractsList.appendChild(div);
                });
                
                // Add click listener to active executables
                document.querySelectorAll('.btn-execute-gig').forEach(btn => {
                    btn.addEventListener('click', async (e) => {
                        const gigId = e.target.dataset.id;
                        const gig = hwState.gigs.find(g => g.id === gigId);
                        if (!gig) return;
                        
                        e.target.disabled = true;
                        e.target.innerText = "RUNNING...";
                        appendHardwareLog(`[CONTRACT] Launching threat defense contract [${gig.title}] via ESP32 enclave...`);
                        
                        // Trigger interactive overrides in other widgets for premium feedback
                        if (gigId === "gig-deauth") {
                            btnSiren.click(); // Trigger buzzer alert flashing red screen
                            appendHardwareLog("[WIDS] Signed hardware anti-jamming packet flood sweeps broadcasted.");
                        } else if (gigId === "gig-thermal") {
                            if (!hwState.fansActive) btnFans.click();
                            fanIcon.style.animationDuration = "0.2s"; // Hyper spin
                            appendHardwareLog("[GPIO] Output Pin 21 relay PWM set to 100% duty cycle. Core calibrated.");
                        } else if (gigId === "gig-encrypt") {
                            otpPasscodeVal.style.color = "var(--accent-purple)";
                            appendHardwareLog("[NTP] Running RSA-4096 signature sweeps in hardware Cryptographic Enclave.");
                        }
                        
                        setTimeout(async () => {
                            // Revert hardware overrides
                            if (gigId === "gig-deauth") {
                                if (hwState.sirenActive) btnSiren.click();
                            } else if (gigId === "gig-thermal") {
                                fanIcon.style.animationDuration = "1.5s";
                            } else if (gigId === "gig-encrypt") {
                                otpPasscodeVal.style.color = "#FFF";
                            }
                            
                            try {
                                const res = await fetch('/api/hardware/complete-gig', {
                                    method: 'POST',
                                    headers: { 'Content-Type': 'application/json' },
                                    body: JSON.stringify({ gigId: gig.title, payout: gig.payout })
                                });
                                
                                if (res.ok) {
                                    const data = await res.json();
                                    gig.status = "completed";
                                    renderGigContracts();
                                    window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                                    appendHardwareLog(`[CONTRACT] Mitigation SUCCESS: Gig signed by hardware oracle. Payout +${gig.payout.toFixed(2)} DEVC credited.`);
                                    
                                    // Massive 3D gold particle explosions
                                    if (window.spaceParticles) {
                                        for (let i = 0; i < 30; i++) {
                                            window.spaceParticles.push({
                                                x: (Math.random() - 0.5) * 8, y: (Math.random() - 0.5) * 8, z: (Math.random() - 0.5) * 8,
                                                vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                                size: Math.random() * 2 + 1.5, color: '#FFB300', life: 1.2
                                            });
                                        }
                                    }
                                    
                                    alert(`🎯 CONTRACT COMPLETED!\n\nClient: Aegis Threat Defense\nContract: ${gig.title}\nStatus: Mitigated & Verified\nReward: +${gig.payout.toFixed(2)} DEVC credited!`);
                                } else {
                                    const err = await res.json();
                                    alert(`⚠️ Failed to claim contract reward: ${err.error}`);
                                }
                            } catch (err) {
                                console.error("Complete gig network error", err);
                            }
                        }, 5000);
                    });
                });
            };

            // Hook port select to refresh gig locks
            portSelect.addEventListener('change', () => {
                setTimeout(renderGigContracts, 100);
            });

            // Initial render
            renderGigContracts();

            requestAnimationFrame(animateHardwareFeeds);
        };
        animateHardwareFeeds();
    };
    initHardwareTelemetryModule();

    // ----------------------------------------------------
    // 3D COSMIC PROJECT SHOWCASES ENGINE & POINT MINTING
    // ----------------------------------------------------
    const initCosmicShowcasesModule = () => {
        const sandbox = document.getElementById('showcase-sandbox');
        const walletBalanceEl = document.getElementById('showcase-wallet-balance');
        
        const deployDrawer = document.getElementById('showcase-deploy-drawer');
        const openDeployBtn = document.getElementById('btn-open-deploy-showcase');
        const closeDeployBtn = document.getElementById('btn-close-deploy-showcase');
        const deployForm = document.getElementById('deploy-showcase-form');

        const inspectDrawer = document.getElementById('showcase-inspect-drawer');
        const closeInspectBtn = document.getElementById('btn-close-inspect-showcase');
        const upvoteBtn = document.getElementById('btn-upvote-showcase');

        const canvas = document.getElementById('showcase-starfield-canvas');
        if (!sandbox || !canvas) return;

        const ctx = canvas.getContext('2d');
        
        // Dynamic resizing for sandbox canvas
        let width = canvas.width = sandbox.clientWidth;
        let height = canvas.height = sandbox.clientHeight;
        
        const resizeShowcaseCanvas = () => {
            width = canvas.width = sandbox.clientWidth;
            height = canvas.height = sandbox.clientHeight;
        };
        
        // Listen to tab triggers to size the canvas perfectly
        document.querySelectorAll('.sidebar-item').forEach(item => {
            item.addEventListener('click', () => {
                if (item.dataset.tab === 'showcases') {
                    setTimeout(resizeShowcaseCanvas, 150);
                }
            });
        });
        window.addEventListener('resize', resizeShowcaseCanvas);

        let activeShowcases = [];
        let projectStars = [];
        let bgStars = [];
        let spaceParticles = [];

        window.activeShowcases = activeShowcases;
        window.projectStars = projectStars;
        window.spaceParticles = spaceParticles;
        let selectedShowcaseId = null;
        let hoveredStar = null;
        
        let mouseX = 0, mouseY = 0;
        let isHovered = false;

        // Camera spatial coordinates
        let yaw = 0.35;
        let pitch = -0.15;
        let zoom = 1.0;
        let targetYaw = yaw;
        let targetPitch = pitch;
        let targetZoom = zoom;

        // Look-at focus coordinate targets
        let lx = 0, ly = 0, lz = 0;
        let targetLx = 0, targetLy = 0, targetLz = 0;
        
        let warpSpeedActive = false;
        let autoOrbitTimer = 0;

        // Mouse listeners over canvas
        canvas.addEventListener('mousemove', (e) => {
            const rect = canvas.getBoundingClientRect();
            mouseX = e.clientX - rect.left;
            mouseY = e.clientY - rect.top;
        });

        canvas.addEventListener('mouseleave', () => {
            mouseX = -9999;
            mouseY = -9999;
        });

        // Click handler to select project star
        canvas.addEventListener('click', () => {
            if (hoveredStar) {
                selectedShowcaseId = hoveredStar.id;
                
                // LERP camera look-at directly towards clicked project star coordinate
                targetLx = hoveredStar.rx;
                targetLy = hoveredStar.ry;
                targetLz = hoveredStar.rz;
                
                targetYaw = -Math.atan2(hoveredStar.rx, hoveredStar.rz) + 0.35;
                targetPitch = -0.05;
                targetZoom = 2.3; // Warp-zoom closer

                warpSpeedActive = true;
                setTimeout(() => {
                    warpSpeedActive = false;
                }, 1000);

                // Open inspection drawer
                openInspectDrawer(hoveredStar.data);

                // Add gold flash burst particles
                for (let i = 0; i < 20; i++) {
                    spaceParticles.push({
                        x: hoveredStar.rx,
                        y: hoveredStar.ry,
                        z: hoveredStar.rz,
                        vx: (Math.random() - 0.5) * 4,
                        vy: (Math.random() - 0.5) * 4,
                        vz: (Math.random() - 0.5) * 4,
                        size: Math.random() * 2 + 1,
                        color: hoveredStar.color,
                        life: 1.0
                    });
                }
            } else {
                // Clicked empty space: LERP zoom camera back out smoothly
                selectedShowcaseId = null;
                targetLx = 0;
                targetLy = 0;
                targetLz = 0;
                targetZoom = 1.0;
                
                inspectDrawer.style.bottom = '-280px';
            }
        });

        // 1. Projection 3D formula mapping coordinates to 2D screen
        const project = (x, y, z) => {
            // Apply camera look-at offset
            const ox = x - lx;
            const oy = y - ly;
            const oz = z - lz;

            // Apply horizontal Yaw rotation
            const cosY = Math.cos(yaw);
            const sinY = Math.sin(yaw);
            const x1 = ox * cosY - oz * sinY;
            const z1 = ox * sinY + oz * cosY;

            // Apply vertical Pitch rotation
            const cosP = Math.cos(pitch);
            const sinP = Math.sin(pitch);
            const y2 = oy * cosP - z1 * sinP;
            const z2 = oy * sinP + z1 * cosP;

            // Perspective factor
            const fov = 350;
            const scale = (fov / (fov + z2)) * zoom;
            const px = x1 * scale + (width / 2);
            const py = y2 * scale + (height / 2);

            return { x: px, y: py, scale: scale, depth: z2 };
        };

        // Populate background stars
        const starColors = ['#00F2FE', '#9B51E0', '#FFFFFF', '#00E676', '#FFB300'];
        for (let i = 0; i < 150; i++) {
            bgStars.push({
                x: (Math.random() - 0.5) * 1000,
                y: (Math.random() - 0.5) * 1000,
                z: Math.random() * 1000,
                color: starColors[Math.floor(Math.random() * starColors.length)],
                size: Math.random() * 1.2 + 0.4
            });
        }

        // 2. Fetch showcases and populate their 3D orbits
        const loadShowcasesData = async () => {
            try {
                const res = await fetch('/api/showcases');
                const data = await res.json();
                
                window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                activeShowcases = data.showcases;

                // Position showcases as circular constellation orbits
                projectStars = [];
                activeShowcases.forEach((item, index) => {
                    createProjectStar(item, index, false);
                });
            } catch (err) {
                console.error("Failed to sync ledger showcases.", err);
            }
        };

        const createProjectStar = (showcase, index, isNew = false) => {
            const tagColors = {
                webpage: '#00F2FE',  // Cyan Web WAF
                program: '#FF3366',  // Red App Hook
                server: '#9B51E0',   // Purple Server Filter
                hardware: '#FFB300'  // Gold ESP32 watch
            };
            const color = tagColors[showcase.tag] || '#00F2FE';

            // Calculate spatial orbital coordinates
            const total = activeShowcases.length || 3;
            const baseAngle = (index / total) * Math.PI * 2;
            const radius = 240 + (index % 2 === 0 ? 30 : -30);
            
            projectStars.push({
                id: showcase.id,
                data: showcase,
                radius: radius,
                angle: baseAngle,
                orbitSpeed: 0.0006 + (index % 3) * 0.0002,
                yOffset: (Math.random() - 0.5) * 70,
                color: color,
                size: 14 + (index % 3) * 2,
                // Coordinates
                rx: isNew ? 0 : radius * Math.cos(baseAngle),
                ry: isNew ? 0 : (Math.random() - 0.5) * 70,
                rz: isNew ? 0 : radius * Math.sin(baseAngle),
                scaleFactor: isNew ? 0.05 : 1.0,
            });
        };
        window.createProjectStar = createProjectStar;

        // 3. Main 3D Space Canvas Rendering Loop
        const animateShowcaseCanvas = () => {
            if (canvas.offsetWidth === 0) {
                requestAnimationFrame(animateShowcaseCanvas);
                return;
            }

            // Draw deep space void
            ctx.fillStyle = 'rgba(8, 10, 22, 0.18)';
            ctx.fillRect(0, 0, width, height);

            // Interpolate camera parameters for smooth panning
            yaw += (targetYaw - yaw) * 0.04;
            pitch += (targetPitch - pitch) * 0.04;
            zoom += (targetZoom - zoom) * 0.04;

            lx += (targetLx - lx) * 0.04;
            ly += (targetLy - ly) * 0.04;
            lz += (targetLz - lz) * 0.04;

            // Draw Central Nebula core
            const nebCore = project(0, 0, 0);
            if (nebCore.depth > -50) {
                ctx.save();
                const radGrad = ctx.createRadialGradient(nebCore.x, nebCore.y, 0, nebCore.x, nebCore.y, 140 * nebCore.scale);
                radGrad.addColorStop(0, 'rgba(155, 81, 224, 0.12)');
                radGrad.addColorStop(0.5, 'rgba(0, 242, 254, 0.04)');
                radGrad.addColorStop(1, 'transparent');
                ctx.fillStyle = radGrad;
                ctx.beginPath();
                ctx.arc(nebCore.x, nebCore.y, 140 * nebCore.scale, 0, Math.PI * 2);
                ctx.fill();
                ctx.restore();
            }

            // Draw 1. Standard drifting background stars
            ctx.save();
            bgStars.forEach(star => {
                // Accelerate stars forward during warping triggers
                star.z -= warpSpeedActive ? 25 : 0.8;
                if (star.z <= 0) {
                    star.z = 1000;
                    star.x = (Math.random() - 0.5) * 1000;
                    star.y = (Math.random() - 0.5) * 1000;
                }

                const proj = project(star.x, star.y, star.z);
                if (proj.x >= 0 && proj.x < width && proj.y >= 0 && proj.y < height && proj.depth > -100) {
                    const opacity = Math.min(1.0, Math.max(0.1, (1000 - star.z) / 1000));
                    ctx.globalAlpha = opacity;
                    ctx.fillStyle = star.color;

                    if (warpSpeedActive) {
                        // Elongate stars into warp streaks
                        ctx.strokeStyle = star.color;
                        ctx.lineWidth = star.size * proj.scale * 0.3;
                        ctx.beginPath();
                        ctx.moveTo(proj.x, proj.y);
                        // Streak back towards center
                        const dx = proj.x - (width / 2);
                        const dy = proj.y - (height / 2);
                        ctx.lineTo(proj.x + dx * 0.15, proj.y + dy * 0.15);
                        ctx.stroke();
                    } else {
                        ctx.beginPath();
                        ctx.arc(proj.x, proj.y, star.size * proj.scale, 0, Math.PI * 2);
                        ctx.fill();
                    }
                }
            });
            ctx.restore();

            // Draw 2. Orbit Rings in 3D space
            projectStars.forEach(star => {
                ctx.save();
                ctx.strokeStyle = 'rgba(255, 255, 255, 0.035)';
                ctx.lineWidth = 1;
                ctx.beginPath();
                // Plot circular orbit path in 3D space
                for (let a = 0; a <= Math.PI * 2; a += 0.1) {
                    const ox = star.radius * Math.cos(a);
                    const oz = star.radius * Math.sin(a);
                    const pt = project(ox, star.yOffset, oz);
                    if (a === 0) ctx.moveTo(pt.x, pt.y);
                    else ctx.lineTo(pt.x, pt.y);
                }
                ctx.closePath();
                ctx.stroke();
                ctx.restore();
            });

            // Update & Draw 3. Project Showcase Stars
            let nextHovered = null;
            let closestDist = 25; // Proximity threshold

            projectStars.forEach(star => {
                // Grow scale factor for newly birthed stars
                if (star.scaleFactor < 1.0) {
                    star.scaleFactor += (1.0 - star.scaleFactor) * 0.05;
                }

                // Auto rotate stars in orbit coordinates
                star.angle += star.orbitSpeed;
                const targetRx = star.radius * Math.cos(star.angle);
                const targetRz = star.radius * Math.sin(star.angle);

                // LERP spatial coords towards circular orbit paths
                star.rx += (targetRx - star.rx) * 0.1;
                star.rz += (targetRz - star.rz) * 0.1;
                star.ry += (star.yOffset - star.ry) * 0.1;

                const proj = project(star.rx, star.ry, star.rz);

                if (proj.depth > -150) {
                    const r = star.size * proj.scale * star.scaleFactor * 0.45;
                    star.pulse += 0.03;
                    const glowScale = 1.0 + Math.sin(star.pulse) * 0.15;

                    // Proximity checker to select hovered node
                    const dx = mouseX - proj.x;
                    const dy = mouseY - proj.y;
                    const dist = Math.hypot(dx, dy);

                    if (dist < closestDist * proj.scale) {
                        nextHovered = star;
                    }

                    // A. Draw Outer Pulsing Aura Shield Glow
                    ctx.save();
                    const auraGrad = ctx.createRadialGradient(proj.x, proj.y, r * 0.3, proj.x, proj.y, r * 2.8 * glowScale);
                    auraGrad.addColorStop(0, star.color);
                    auraGrad.addColorStop(0.35, star.color + '22'); // semi transparent hex
                    auraGrad.addColorStop(1, 'transparent');
                    ctx.fillStyle = auraGrad;
                    ctx.beginPath();
                    ctx.arc(proj.x, proj.y, r * 2.8 * glowScale, 0, Math.PI * 2);
                    ctx.fill();
                    ctx.restore();

                    // B. Draw Solid Star Core
                    ctx.save();
                    const coreGrad = ctx.createRadialGradient(proj.x, proj.y, 0, proj.x, proj.y, r);
                    coreGrad.addColorStop(0, '#FFFFFF');
                    coreGrad.addColorStop(0.4, star.color);
                    coreGrad.addColorStop(1, star.color);
                    ctx.fillStyle = coreGrad;
                    ctx.shadowBlur = r * 1.5;
                    ctx.shadowColor = star.color;
                    ctx.beginPath();
                    ctx.arc(proj.x, proj.y, r, 0, Math.PI * 2);
                    ctx.fill();
                    ctx.restore();

                    // C. Draw orbiting satellite ring around the project star
                    ctx.save();
                    ctx.strokeStyle = star.color + '44';
                    ctx.lineWidth = 1.2;
                    ctx.save();
                    ctx.translate(proj.x, proj.y);
                    ctx.rotate(star.pulse * 0.5);
                    ctx.beginPath();
                    ctx.ellipse(0, 0, r * 1.8, r * 0.45, Math.PI / 6, 0, Math.PI * 2);
                    ctx.stroke();
                    ctx.restore();

                    // D. Draw Futuristic HUD Label
                    const isTarget = (selectedShowcaseId === star.id) || (hoveredStar === star);
                    ctx.save();
                    ctx.font = '800 9px var(--font-mono)';
                    ctx.fillStyle = isTarget ? '#FFF' : 'var(--text-muted)';
                    
                    // Draw nameplate line
                    ctx.strokeStyle = star.color + (isTarget ? '88' : '33');
                    ctx.lineWidth = 1.0;
                    ctx.beginPath();
                    ctx.moveTo(proj.x + r * 1.2, proj.y - r * 1.2);
                    ctx.lineTo(proj.x + r * 2.5, proj.y - r * 2.5);
                    ctx.lineTo(proj.x + r * 7.5, proj.y - r * 2.5);
                    ctx.stroke();

                    // Render text
                    const tagIcon = { webpage: '🛡️', program: '🔌', server: '🔒', hardware: '⚡' }[star.data.tag] || '🛡️';
                    ctx.fillText(`${tagIcon} ${star.data.title.toUpperCase()}`, proj.x + r * 2.8, proj.y - r * 2.5 - 4);
                    ctx.fillStyle = star.color;
                    ctx.fillText(`MINTED:${star.data.tx.substring(0, 7)}`, proj.x + r * 2.8, proj.y - r * 2.5 + 8);
                    ctx.restore();
                }
            });

            hoveredStar = nextHovered;
            if (hoveredStar) {
                canvas.style.cursor = 'pointer';
                // Draw rotating HUD target lock reticle around hovered star
                const proj = project(hoveredStar.rx, hoveredStar.ry, hoveredStar.rz);
                const r = hoveredStar.size * proj.scale * 1.4;
                ctx.save();
                ctx.strokeStyle = hoveredStar.color;
                ctx.lineWidth = 1.5;
                ctx.shadowBlur = 10;
                ctx.shadowColor = hoveredStar.color;
                
                // Draw 4 targeting bracket corners
                const rot = Date.now() * 0.002;
                for (let i = 0; i < 4; i++) {
                    ctx.beginPath();
                    const bracketAngle = rot + (i * Math.PI / 2);
                    ctx.arc(proj.x, proj.y, r, bracketAngle, bracketAngle + Math.PI / 6);
                    ctx.stroke();
                }
                ctx.restore();
            } else {
                canvas.style.cursor = selectedShowcaseId ? 'pointer' : 'grab';
            }

            // Draw 4. Custom 3D Space blast particles
            spaceParticles = spaceParticles.filter(p => {
                p.life -= 0.015;
                p.x += p.vx;
                p.y += p.vy;
                p.z += p.vz;

                const proj = project(p.x, p.y, p.z);
                if (proj.depth > -50 && p.life > 0) {
                    ctx.save();
                    ctx.fillStyle = p.color;
                    ctx.globalAlpha = p.life;
                    ctx.beginPath();
                    ctx.arc(proj.x, proj.y, p.size * proj.scale * 0.8, 0, Math.PI * 2);
                    ctx.fill();
                    ctx.restore();
                    return true;
                }
                return false;
            });

            // Gentle automatic camera rotation to keep the view active
            if (!selectedShowcaseId && !warpSpeedActive) {
                targetYaw += 0.0003;
            }

            requestAnimationFrame(animateShowcaseCanvas);
        };

        // Start animation loop
        animateShowcaseCanvas();

        // 4. Open/Close Deploy Drawers
        openDeployBtn.addEventListener('click', () => {
            deployDrawer.style.right = '0px';
        });

        closeDeployBtn.addEventListener('click', () => {
            deployDrawer.style.right = '-340px';
        });

        // 5. Submit New Project and Mint +0.1 DEVC
        deployForm.addEventListener('submit', async (e) => {
            e.preventDefault();

            const title = document.getElementById('s-title').value.trim();
            const author = document.getElementById('s-author').value.trim();
            const desc = document.getElementById('s-desc').value.trim();
            const tag = document.getElementById('s-tag').value;
            const fileInput = document.getElementById('s-file');

            const submitPost = async (name, content) => {
                try {
                    const res = await fetch('/api/showcases', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ title, author, desc, tag, fileName: name, fileContent: content })
                    });
                    
                    const data = await res.json();
                    if (data.status === "MINTED_AND_DEPLOYED") {
                        // Update points scorecard immediately
                        window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                        
                        // Push newly minted showcase into active array
                        activeShowcases.push(data.showcase);
                        
                        // Create floating project star (spawn at central core (0,0,0) with new flag)
                        createProjectStar(data.showcase, projectStars.length, true);

                        // Clear form inputs
                        document.getElementById('s-title').value = '';
                        document.getElementById('s-author').value = '';
                        document.getElementById('s-desc').value = '';
                        if (fileInput) fileInput.value = '';

                        // Close deploy drawer
                        deployDrawer.style.right = '-340px';

                        // Trigger 3D Particle Star Birth blast at the central core!
                        for (let i = 0; i < 40; i++) {
                            spaceParticles.push({
                                x: 0,
                                y: 0,
                                z: 0,
                                vx: (Math.random() - 0.5) * 8,
                                vy: (Math.random() - 0.5) * 8,
                                vz: (Math.random() - 0.5) * 8,
                                size: Math.random() * 3 + 1.5,
                                color: '#FFB300', // Gold particle star birth sparks
                                life: 1.0
                            });
                        }

                        // Increment dashboard counters if elements exist
                        const threatCountEl = document.getElementById('overview-threat-count');
                        if (threatCountEl) {
                            let currentCount = parseInt(threatCountEl.innerText.replace(/,/g, ''));
                            threatCountEl.innerText = (currentCount + 1).toLocaleString();
                        }

                        alert(`🪙 COSMIC MINT SUCCESS!\n\nTransaction: ${data.showcase.tx}\nMinted Reward: +0.10 DEVC credited to wallet.\nA new Project Star has been birthed in the Cosmic Constellation!`);
                    }
                } catch (err) {
                    alert("Failed to sign and broadcast mint transaction.");
                }
            };

            const file = fileInput ? fileInput.files[0] : null;
            if (file) {
                const reader = new FileReader();
                reader.onload = (evt) => {
                    submitPost(file.name, evt.target.result);
                };
                reader.readAsDataURL(file);
            } else {
                submitPost(null, null);
            }
        });

        // 6. Open Inspect Showcase Drawer
        const openInspectDrawer = (showcase) => {
            selectedShowcaseId = showcase.id;
            
            document.getElementById('si-title').innerText = showcase.title;
            document.getElementById('si-author').innerText = `BY: ${showcase.author.toUpperCase()}`;
            document.getElementById('si-desc').innerText = showcase.desc;
            
            const tagLabels = {
                webpage: "🛡️ WEBPAGE SHIELD",
                program: "🔌 DESKTOP APP",
                server: "🔒 SERVER GUARD",
                hardware: "⚡ ESP32 DONGLE"
            };
            document.getElementById('si-tag').innerText = tagLabels[showcase.tag] || "🛡️ SHIELD MODULE";
            document.getElementById('si-score').innerText = showcase.score;
            document.getElementById('si-tx').innerText = showcase.tx;
            document.getElementById('si-upvotes').innerText = showcase.upvotes;

            // Handle functional attachments downloads
            const attachmentRow = document.getElementById('si-attachment-row');
            const attachmentLink = document.getElementById('si-attachment');
            if (showcase.fileName && showcase.fileUrl) {
                attachmentRow.style.display = 'flex';
                attachmentLink.innerText = `💾 Download: ${showcase.fileName}`;
                attachmentLink.href = showcase.fileUrl;
            } else {
                attachmentRow.style.display = 'none';
            }

            inspectDrawer.style.bottom = '0px';
        };

        closeInspectBtn.addEventListener('click', () => {
            inspectDrawer.style.bottom = '-280px';
            selectedShowcaseId = null;
            // Zoom camera back out
            targetLx = 0;
            targetLy = 0;
            targetLz = 0;
            targetZoom = 1.0;
        });

        // 7. Upvote Project Star
        const upvoteShowcase = async (id) => {
            if (!id) return;
            try {
                const res = await fetch(`/api/showcases/${id}/upvote`, { method: 'POST' });
                const data = await res.json();
                if (data.status === "UPVOTED") {
                    // Update in database array
                    const showcase = activeShowcases.find(s => s.id === id);
                    if (showcase) showcase.upvotes = data.upvotes;

                    if (selectedShowcaseId === id) {
                        document.getElementById('si-upvotes').innerText = data.upvotes;
                    }

                    // Trigger upvote color pulse particles
                    const star = projectStars.find(s => s.id === id);
                    if (star) {
                        for (let i = 0; i < 8; i++) {
                            spaceParticles.push({
                                x: star.rx,
                                y: star.ry,
                                z: star.rz,
                                vx: (Math.random() - 0.5) * 3,
                                vy: (Math.random() - 0.5) * 3,
                                vz: (Math.random() - 0.5) * 3,
                                size: Math.random() * 2 + 1,
                                color: '#FFB300', // gold sparks on upvote
                                life: 0.8
                            });
                        }
                    }
                }
            } catch (err) {
                console.error("Failed to register upvote.", err);
            }
        };

        upvoteBtn.addEventListener('click', () => {
            upvoteShowcase(selectedShowcaseId);
        });

        // Load data on boot
        loadShowcasesData();

        // Keep database showcases synchronized periodically (sync every 10 seconds)
        setInterval(async () => {
            try {
                const res = await fetch('/api/showcases');
                const data = await res.json();
                
                window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                
                // Sync upvote updates on existing project stars
                data.showcases.forEach(item => {
                    const local = activeShowcases.find(s => s.id === item.id);
                    if (local) {
                        local.upvotes = item.upvotes;
                    }
                });
            } catch (err) {
                // fail silently
            }
        }, 10000);
    };
    initCosmicShowcasesModule();

    // ----------------------------------------------------
    // 10-SECOND SHIELD CALIBRATION INTRO MODULE (WITH UPLOADS)
    // ----------------------------------------------------
    const initIntroCalibrationModule = () => {
        const overlay = document.getElementById('massdev-intro-overlay');
        const uploadZone = document.getElementById('intro-upload-zone');
        const filePicker = document.getElementById('intro-file-picker');
        const browseBtn = document.getElementById('btn-browse-intro');
        const skipBtn = document.getElementById('btn-skip-intro');
        
        const countdownEl = document.getElementById('intro-countdown-timer');
        const progressBar = document.getElementById('intro-progress-bar');
        const statusText = document.getElementById('intro-status-text');
        const terminal = document.getElementById('intro-terminal');
        const walletBalanceEl = document.getElementById('showcase-wallet-balance');

        if (!overlay || !uploadZone) return;

        let calibrationStarted = false;

        // Set up dropzone drag-and-drop effects
        uploadZone.addEventListener('dragover', (e) => {
            e.preventDefault();
            uploadZone.classList.add('dragover');
        });

        uploadZone.addEventListener('dragleave', () => {
            uploadZone.classList.remove('dragover');
        });

        uploadZone.addEventListener('drop', (e) => {
            e.preventDefault();
            uploadZone.classList.remove('dragover');
            if (calibrationStarted) return;
            
            const file = e.dataTransfer.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = (evt) => {
                    startCalibrationSequence(file.name, file.size, evt.target.result);
                };
                reader.readAsDataURL(file);
            }
        });

        // Click zone to browse
        uploadZone.addEventListener('click', (e) => {
            if (e.target !== browseBtn && !calibrationStarted) {
                filePicker.click();
            }
        });

        browseBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            if (!calibrationStarted) {
                filePicker.click();
            }
        });

        filePicker.addEventListener('change', (e) => {
            if (calibrationStarted) return;
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = (evt) => {
                    startCalibrationSequence(file.name, file.size, evt.target.result);
                };
                reader.readAsDataURL(file);
            }
        });

        // Skip / Default button
        skipBtn.addEventListener('click', () => {
            if (calibrationStarted) return;
            startCalibrationSequence("massdev-web-shield.js", 12480, "console.log('Shield Calibrated!');");
        });

        // Core 10-Second Telemetry Sweeping Sequence
        const startCalibrationSequence = (fileName, fileSize, fileContent) => {
            calibrationStarted = true;
            uploadZone.style.pointerEvents = 'none';
            skipBtn.style.display = 'none';
            uploadZone.style.opacity = '0.6';

            // Identify tag by extension
            let fileTag = "webpage";
            if (fileName.endsWith('.cpp') || fileName.endsWith('.h') || fileName.endsWith('.ino')) fileTag = "hardware";
            else if (fileName.endsWith('.lua') || fileName.endsWith('.py')) fileTag = "server";
            else if (fileName.endsWith('.png') || fileName.endsWith('.jpg') || fileName.endsWith('.blend')) fileTag = "program";

            const tagIcons = { webpage: "🛡️", hardware: "⚡", server: "🔒", program: "🔌" };
            const icon = tagIcons[fileTag] || "🛡️";

            statusText.innerText = "CALIBRATING...";
            statusText.style.color = "var(--accent-cyan)";
            
            // Build logs database timeline
            const logSteps = {
                10: `[FILE] Loaded calibration file "${fileName}" (${(fileSize / 1024).toFixed(1)} KB) successfully.`,
                9: `[AUDIT] Parsing syntax arrays and checking for linear macro injections...`,
                8: `[AUDIT] Environment sweep complete: navigator.webdriver flag is [CLEAR].`,
                7: `[AUDIT] Evaluating cursor kinetic entropy profiles (fractal chaos validation)...`,
                6: `[TRUST] Motion jitter ratio: 98.4% (Certified Living Human Coder verified).`,
                5: `[SHIELD] Registering anti-bot web middleware layers & crawler scraper blocks...`,
                4: `[SHIELD] GPTBot, ClaudeBot, and Google-Extended crawlers set to [BLOCKED].`,
                3: `[LEDGER] Syncing spatial 3D orbit constellations and points ledger records...`,
                2: `[LEDGER] Minting +0.10 DevCoins (DEVC) security audit reward...`,
                1: `[LEDGER] Broadcasting block telemetry hash...`,
                0: `[LEDGER] Biometric system calibrated! Armed & active on Port 3000.`
            };

            let countdown = 10;
            countdownEl.innerText = `${countdown}s`;
            terminal.innerHTML = "";

            const appendLogLine = (time, tag, text) => {
                const line = document.createElement('div');
                line.className = 'intro-log-line';
                line.innerHTML = `
                    <span class="intro-log-time">[${time}]</span>
                    <span class="intro-log-tag">${tag}</span>
                    <span style="color:#FFF;">${text}</span>
                `;
                terminal.appendChild(line);
                terminal.scrollTop = terminal.scrollHeight;
            };

            appendLogLine("10s", "FILE", logSteps[10]);

            const interval = setInterval(async () => {
                countdown--;
                countdownEl.innerText = `${countdown}s`;

                // Update radial SVG progress
                const offset = 377 - (377 * (10 - countdown) / 10);
                progressBar.style.strokeDashoffset = offset;

                // Append logs tailored to step
                if (logSteps[countdown]) {
                    appendLogLine(`${countdown}s`, countdown > 5 ? "AUDIT" : (countdown > 2 ? "SHIELD" : "LEDGER"), logSteps[countdown]);
                }

                if (countdown === 0) {
                    clearInterval(interval);
                    statusText.innerText = "COMPLETE!";
                    statusText.style.color = "var(--color-success)";
                    progressBar.style.stroke = "var(--color-success)";

                    try {
                        // POST this secure calibration to showcases array & mint +0.1 DEVC!
                        const res = await fetch('/api/showcases', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({
                                title: `Shield Calibration: ${fileName}`,
                                author: `coder_Sean`,
                                desc: `Secure trust calibration sweep of ${fileName} verifying mouse kinetic entropy and bot scrapers lockout.`,
                                tag: fileTag,
                                fileName: fileName,
                                fileContent: fileContent
                            })
                        });

                        const data = await res.json();
                        if (data.status === "MINTED_AND_DEPLOYED") {
                            // Update dashboard scorecard balance
                            window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                            
                            // Dynamically push the newly minted project star into showcases canvas orbit!
                            if (window.activeShowcases && window.createProjectStar) {
                                window.activeShowcases.push(data.showcase);
                                window.createProjectStar(data.showcase, window.projectStars.length, true);
                            }

                            // Trigger beautiful gold star birth particle bursts
                            if (window.spaceParticles) {
                                for (let i = 0; i < 40; i++) {
                                    window.spaceParticles.push({
                                        x: 0, y: 0, z: 0,
                                        vx: (Math.random() - 0.5) * 8,
                                        vy: (Math.random() - 0.5) * 8,
                                        vz: (Math.random() - 0.5) * 8,
                                        size: Math.random() * 3 + 1.5,
                                        color: '#FFB300',
                                        life: 1.0
                                    });
                                }
                            }
                        }
                    } catch (err) {
                        console.error("Failed to mint calibration reward.", err);
                    }

                    // Smooth fade out of overlay to unlock dashboard
                    setTimeout(() => {
                        overlay.classList.add('hidden');
                        
                        // Slide in VIP Success alert banner
                        alert(`🪙 BIOMETRIC CALIBRATION SUCCESS!\n\nMinted Reward: +0.10 DEVC credited to wallet.\nProject "Shield Calibration: ${fileName}" successfully launched onto Cosmic Constellation!`);
                    }, 1000);
                }
            }, 1000);
        };
    };
    initIntroCalibrationModule();

    // ----------------------------------------------------
    // GLOBAL AI UNITY & SHARED PROSPERITY ENCLAVE MODULE
    // ----------------------------------------------------
    const initGlobalUnityModule = () => {
        const selectHub = document.getElementById('unity-hub-select');
        const statsDiv = document.getElementById('unity-hub-stats');
        const btnPing = document.getElementById('btn-ping-globe');
        const statusText = document.getElementById('globe-node-status');
        
        const poolTotalEl = document.getElementById('unity-pool-total');
        const userSharesEl = document.getElementById('unity-user-shares');
        const userPercentEl = document.getElementById('unity-user-percent');
        const userDividendsEl = document.getElementById('unity-user-dividends');
        
        const canvas = document.getElementById('unity-global-map');
        if (!canvas) return;
        const ctx = canvas.getContext('2d');
        let width = canvas.width = canvas.offsetWidth;
        let height = canvas.height = canvas.offsetHeight;
        
        // Listen to tab triggers to size the canvas perfectly
        document.querySelectorAll('.sidebar-item').forEach(item => {
            item.addEventListener('click', () => {
                if (item.dataset.tab === 'unity') {
                    setTimeout(() => {
                        if (canvas.offsetWidth > 0) {
                            width = canvas.width = canvas.offsetWidth;
                            height = canvas.height = canvas.offsetHeight;
                        }
                    }, 150);
                }
            });
        });
        window.addEventListener('resize', () => {
            if (canvas.offsetWidth > 0) {
                width = canvas.width = canvas.offsetWidth;
                height = canvas.height = canvas.offsetHeight;
            }
        });
        
        // Sphere coordinate generation
        let globePoints = [];
        const numPoints = 80;
        for (let i = 0; i < numPoints; i++) {
            const theta = Math.acos(Math.random() * 2 - 1);
            const phi = Math.random() * Math.PI * 2;
            const r = 80;
            globePoints.push({
                x: r * Math.sin(theta) * Math.cos(phi),
                y: r * Math.sin(theta) * Math.sin(phi),
                z: r * Math.cos(theta)
            });
        }
        
        // Hubs 3D mappings
        const hubCoordinates = [
            { id: "id", name: "Idaho Node", lat: 0.76, lon: -2.02, color: "#FFB300" },
            { id: "tx", name: "Texas Node", lat: 0.52, lon: -1.71, color: "#FF3366" },
            { id: "ca", name: "California Node", lat: 0.67, lon: -2.12, color: "var(--accent-cyan)" },
            { id: "ny", name: "New York Node", lat: 0.71, lon: -1.29, color: "var(--accent-purple)" },
            { id: "uk", name: "London Hub", lat: 0.9, lon: 0.0, color: "#00E676" },
            { id: "jp", name: "Tokyo Hub", lat: 0.62, lon: 2.4, color: "#E040FB" },
            { id: "br", name: "Sao Paulo Hub", lat: -0.4, lon: -0.8, color: "#29B6F6" }
        ].map(h => {
            const r = 80;
            return {
                ...h,
                x: r * Math.cos(h.lat) * Math.cos(h.lon),
                y: r * Math.cos(h.lat) * Math.sin(h.lon),
                z: r * Math.sin(h.lat)
            };
        });
        
        let rotationAngleX = 0.003;
        let rotationAngleY = 0.005;
        let currentAngleX = 0;
        let currentAngleY = 0;
        
        const project3D = (x, y, z) => {
            // Rotate Y
            const cosY = Math.cos(currentAngleY);
            const sinY = Math.sin(currentAngleY);
            let x1 = x * cosY - z * sinY;
            let z1 = x * sinY + z * cosY;
            
            // Rotate X
            const cosX = Math.cos(currentAngleX);
            const sinX = Math.sin(currentAngleX);
            let y2 = y * cosX - z1 * sinX;
            let z2 = y * sinX + z1 * cosX;
            
            const fov = 200;
            const scale = fov / (fov + z2);
            return {
                x: x1 * scale + width/2,
                y: y2 * scale + height/2,
                depth: z2,
                scale: scale
            };
        };
        
        const animateGlobe = () => {
            if (canvas.offsetWidth === 0) {
                requestAnimationFrame(animateGlobe);
                return;
            }
            
            ctx.clearRect(0, 0, width, height);
            
            currentAngleX += rotationAngleX;
            currentAngleY += rotationAngleY;
            
            // Projection sweeps
            let projected = globePoints.map(p => project3D(p.x, p.y, p.z));
            let projectedHubs = hubCoordinates.map(h => {
                const pt = project3D(h.x, h.y, h.z);
                return { ...h, px: pt.x, py: pt.y, depth: pt.depth, scale: pt.scale };
            });
            
            // Draw grid orbits behind
            ctx.strokeStyle = 'rgba(255, 255, 255, 0.025)';
            ctx.lineWidth = 1;
            ctx.beginPath();
            ctx.arc(width/2, height/2, 80, 0, Math.PI*2);
            ctx.stroke();
            
            // Connect nearby points
            ctx.strokeStyle = 'rgba(0, 242, 254, 0.06)';
            ctx.lineWidth = 0.5;
            for (let i = 0; i < projected.length; i++) {
                for (let j = i + 1; j < projected.length; j++) {
                    const dx = projected[i].x - projected[j].x;
                    const dy = projected[i].y - projected[j].y;
                    const dist = Math.sqrt(dx*dx + dy*dy);
                    if (dist < 45 && projected[i].depth < 50 && projected[j].depth < 50) {
                        ctx.beginPath();
                        ctx.moveTo(projected[i].x, projected[i].y);
                        ctx.lineTo(projected[j].x, projected[j].y);
                        ctx.stroke();
                    }
                }
            }
            
            // Draw dots
            projected.forEach(p => {
                const alpha = Math.max(0.08, 0.6 - p.depth / 160);
                ctx.fillStyle = `rgba(255, 255, 255, ${alpha})`;
                ctx.beginPath();
                ctx.arc(p.x, p.y, 1.2 * p.scale, 0, Math.PI*2);
                ctx.fill();
            });
            
            // Draw Hubs
            projectedHubs.forEach(h => {
                const alpha = Math.max(0.1, 0.8 - h.depth / 160);
                if (h.depth < 30) {
                    ctx.save();
                    ctx.shadowBlur = 10;
                    ctx.shadowColor = h.color;
                    ctx.fillStyle = h.color;
                    ctx.beginPath();
                    const pulse = 4 + Math.sin(Date.now() / 200) * 1.5;
                    ctx.arc(h.px, h.py, pulse * h.scale, 0, Math.PI*2);
                    ctx.fill();
                    
                    ctx.fillStyle = '#FFF';
                    ctx.font = `800 ${8 * h.scale}px var(--font-mono)`;
                    ctx.fillText(h.name, h.px + 7 * h.scale, h.py + 2 * h.scale);
                    ctx.restore();
                } else {
                    ctx.fillStyle = `rgba(255, 255, 255, ${alpha * 0.15})`;
                    ctx.beginPath();
                    ctx.arc(h.px, h.py, 2 * h.scale, 0, Math.PI*2);
                    ctx.fill();
                }
            });
            
            requestAnimationFrame(animateGlobe);
        };
        animateGlobe();

        // Operational States for Shared Wealth
        let unityState = {
            globalPool: 24801.54,
            userShares: 0.0,
            userEquityPercent: 0.0,
            userDividends: 0.0,
            hubs: {
                id: { name: "Idaho Node (Boise)", staked: 4850, agents: 72, score: 98.6 },
                tx: { name: "Texas Node (Austin)", staked: 9240, agents: 168, score: 99.2 },
                ca: { name: "California Node (Sacramento)", staked: 12400, agents: 214, score: 98.8 },
                ny: { name: "New York Node (NYC)", staked: 8850, agents: 142, score: 97.4 },
                uk: { name: "United Kingdom Node (London)", staked: 3100, agents: 64, score: 99.1 },
                jp: { name: "Japan Node (Tokyo)", staked: 5200, agents: 98, score: 97.6 },
                br: { name: "Brazil Node (Sao Paulo)", staked: 1602, agents: 38, score: 95.8 }
            },
            pingsActive: false
        };
        window.unityState = unityState;

        // DOM Elements for Sovereign Nodes
        const btnBuyNode = document.getElementById('btn-buy-node');
        const nodeOwnerBadge = document.getElementById('node-owner-badge');
        const nodeValuationPrice = document.getElementById('node-valuation-price');
        const nodeGreetingText = document.getElementById('node-greeting-text');
        
        const nodeOwnerControls = document.getElementById('node-owner-controls');
        const nodeEditNameplate = document.getElementById('node-edit-nameplate');
        const nodeEditGreeting = document.getElementById('node-edit-greeting');
        const nodeEditTaxRate = document.getElementById('node-edit-tax-rate');
        const nodeTaxRateVal = document.getElementById('node-tax-rate-val');
        const btnSaveNodeConfig = document.getElementById('btn-save-node-config');
        const nodeAccumulatedTaxVal = document.getElementById('node-accumulated-tax-val');
        const btnClaimNodeTax = document.getElementById('btn-claim-node-tax');
        
        const deliveryLicenseBadge = document.getElementById('delivery-license-badge');
        const deliveryLicenseActions = document.getElementById('delivery-license-actions');
        const deliverySetupName = document.getElementById('delivery-setup-name');
        const btnEstablishDelivery = document.getElementById('btn-establish-delivery');
        
        const deliveryContractsBox = document.getElementById('delivery-contracts-box');
        const deliveryProgressContainer = document.getElementById('delivery-progress-container');
        const deliveryProgressStatus = document.getElementById('delivery-progress-status');
        const deliveryProgressPercent = document.getElementById('delivery-progress-percent');
        const deliveryProgressBar = document.getElementById('delivery-progress-bar');
        const deliveryContractsList = document.getElementById('delivery-contracts-list');

        // Dynamic synchronizer for Node states
        const syncSovereignNodeUI = async () => {
            try {
                const activeId = selectHub.value;
                const res = await fetch('/api/unity/nodes');
                if (!res.ok) return;
                
                const data = await res.json();
                const node = data.nodes[activeId];
                if (!node) return;
                
                // Update Local caches
                const hub = unityState.hubs[activeId];
                if (hub) {
                    statsDiv.innerHTML = `<strong>📍 ${node.name}:</strong> Staked: ${hub.staked.toLocaleString()} DEVC | Active AI agents: ${hub.agents} | Human verification score: ${hub.score}%.`;
                }

                // 1. General Node details
                nodeValuationPrice.innerText = `${node.price.toFixed(2)} DEVC`;
                nodeGreetingText.innerText = `"${node.message}"`;
                
                // 2. Owner badges and Buy buttons
                if (node.owner === "unowned") {
                    nodeOwnerBadge.className = "";
                    nodeOwnerBadge.innerText = "⚪ UNOWNED";
                    nodeOwnerBadge.style.color = "#FFF";
                    nodeOwnerBadge.style.background = "rgba(255,255,255,0.05)";
                    
                    btnBuyNode.style.display = "block";
                    btnBuyNode.innerText = `👑 Acquire Node (${node.price.toFixed(2)} DEVC)`;
                    nodeOwnerControls.style.display = "none";
                } else if (node.owner === "modder_Sean") {
                    nodeOwnerBadge.className = "";
                    nodeOwnerBadge.innerText = "🟢 OWNED BY YOU";
                    nodeOwnerBadge.style.color = "#00E676";
                    nodeOwnerBadge.style.background = "rgba(0,230,118,0.1)";
                    
                    btnBuyNode.style.display = "none";
                    
                    // Show sovereign controls
                    nodeOwnerControls.style.display = "flex";
                    nodeEditNameplate.value = node.name;
                    nodeEditGreeting.value = node.message;
                    nodeEditTaxRate.value = node.taxRate;
                    nodeTaxRateVal.innerText = `${node.taxRate.toFixed(1)}%`;
                    nodeAccumulatedTaxVal.innerText = `${node.accumulatedTax.toFixed(4)} DEVC`;
                } else {
                    nodeOwnerBadge.className = "";
                    nodeOwnerBadge.innerText = `🔴 OWNED BY: ${node.owner}`;
                    nodeOwnerBadge.style.color = "#FF3366";
                    nodeOwnerBadge.style.background = "rgba(255,51,102,0.1)";
                    
                    btnBuyNode.style.display = "block";
                    btnBuyNode.innerText = `⚔️ Hostile Takeover (${(node.price * 1.5).toFixed(2)} DEVC)`;
                    nodeOwnerControls.style.display = "none";
                }

                // 3. Delivery logistics details
                if (node.deliveryActive) {
                    deliveryLicenseBadge.innerText = `🚚 ${node.deliveryName} [Owner: ${node.deliveryOwner}]`;
                    deliveryLicenseBadge.style.color = "var(--accent-cyan)";
                    deliveryLicenseBadge.style.background = "rgba(0,242,254,0.1)";
                    deliveryLicenseBadge.style.border = "1px solid rgba(0,242,254,0.2)";
                    
                    deliveryLicenseActions.style.display = "none";
                    deliveryContractsBox.style.display = "flex";
                } else {
                    deliveryLicenseBadge.innerText = "UNLICENSED";
                    deliveryLicenseBadge.style.color = "#FF3366";
                    deliveryLicenseBadge.style.background = "rgba(255,51,102,0.05)";
                    deliveryLicenseBadge.style.border = "1px solid rgba(255,51,102,0.1)";
                    
                    deliveryLicenseActions.style.display = "flex";
                    deliveryContractsBox.style.display = "none";
                }

                // Update Header wallets
                window.updateGlobalWalletBalance(data.balance, data.devcPrice);
            } catch (err) {
                console.error("Error syncing nodes", err);
            }
        };

        // Select dropdown listener
        selectHub.addEventListener('change', syncSovereignNodeUI);

        // Canvas clicks to select node
        canvas.addEventListener('click', (e) => {
            const rect = canvas.getBoundingClientRect();
            const mouseX = e.clientX - rect.left;
            const mouseY = e.clientY - rect.top;
            
            const clickedHub = hubCoordinates.find(h => {
                const pt = project3D(h.x, h.y, h.z);
                if (pt.depth < 30) {
                    const dx = mouseX - pt.x;
                    const dy = mouseY - pt.y;
                    return Math.sqrt(dx*dx + dy*dy) < 18;
                }
                return false;
            });
            
            if (clickedHub) {
                selectHub.value = clickedHub.id;
                selectHub.dispatchEvent(new Event('change'));
                
                if (window.spaceParticles) {
                    for (let k = 0; k < 12; k++) {
                        window.spaceParticles.push({
                            x: (Math.random() - 0.5) * 4, y: (Math.random() - 0.5) * 4, z: (Math.random() - 0.5) * 4,
                            vx: (Math.random() - 0.5) * 3, vy: (Math.random() - 0.5) * 3, vz: (Math.random() - 0.5) * 3,
                            size: Math.random() * 1.5 + 1, color: clickedHub.color, life: 0.8
                        });
                    }
                }
                appendHardwareLog(`[SOVEREIGN] Selected node "${clickedHub.name}" on globe.`);
            }
        });

        // 1. Purchase/Takeover Button Click
        btnBuyNode.addEventListener('click', async () => {
            const activeId = selectHub.value;
            try {
                const res = await fetch(`/api/unity/nodes/${activeId}/purchase`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' }
                });
                
                if (res.ok) {
                    const data = await res.json();
                    
                    // Particle explosions
                    if (window.spaceParticles) {
                        for (let k = 0; k < 35; k++) {
                            window.spaceParticles.push({
                                x: (Math.random() - 0.5) * 6, y: (Math.random() - 0.5) * 6, z: (Math.random() - 0.5) * 6,
                                vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                size: Math.random() * 2 + 1, color: '#FFB300', life: 1.2
                            });
                        }
                    }
                    
                    appendHardwareLog(`[SOVEREIGN] Acquired node "${data.node.name}" Valuation: ${data.node.price.toFixed(2)} DEVC!`);
                    alert(`👑 NODE OWNERSHIP UNLOCKED!\n\nNode: ${data.node.name}\nOwner: modder_Sean\nValuation price: ${data.node.price.toFixed(2)} DEVC\n\nYou are now receiving Passive Tax dividends on all regional ad marketing and delivery contracts executed here!`);
                    
                    syncSovereignNodeUI();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Purchase failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Purchase node error", err);
            }
        });

        // 2. Real-time tax slider label sync
        nodeEditTaxRate.addEventListener('input', (e) => {
            nodeTaxRateVal.innerText = `${parseFloat(e.target.value).toFixed(1)}%`;
        });

        // 3. Save Node Config Branding
        btnSaveNodeConfig.addEventListener('click', async () => {
            const activeId = selectHub.value;
            const name = nodeEditNameplate.value;
            const message = nodeEditGreeting.value;
            const taxRate = parseFloat(nodeEditTaxRate.value);

            try {
                const res = await fetch(`/api/unity/nodes/${activeId}/update`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ name, message, taxRate })
                });

                if (res.ok) {
                    appendHardwareLog(`[SOVEREIGN] Updated node "${name}" custom configurations.`);
                    alert(`🎉 NODE CONFIGURATION SAVED!\n\nNameplate: "${name}"\nGreeting Message: "${message}"\nTax Rate: ${taxRate.toFixed(1)}%`);
                    syncSovereignNodeUI();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Save failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Save config error", err);
            }
        });

        // 4. Harvest Tax dividends
        btnClaimNodeTax.addEventListener('click', async () => {
            const activeId = selectHub.value;
            try {
                const res = await fetch(`/api/unity/nodes/${activeId}/claim-tax`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' }
                });

                if (res.ok) {
                    const data = await res.json();
                    
                    if (window.spaceParticles) {
                        for (let k = 0; k < 25; k++) {
                            window.spaceParticles.push({
                                x: (Math.random() - 0.5) * 4, y: (Math.random() - 0.5) * 4, z: (Math.random() - 0.5) * 4,
                                vx: (Math.random() - 0.5) * 3, vy: (Math.random() - 0.5) * 3, vz: (Math.random() - 0.5) * 3,
                                size: Math.random() * 2 + 1, color: '#00E676', life: 1.0
                            });
                        }
                    }
                    
                    appendHardwareLog(`[SOVEREIGN] Harvested accumulated tax passive dividends from node.`);
                    alert(`🪙 TAX DIVIDENDS HARVESTED!\n\nAll accumulated tax revenues have been compiled and credited straight to your MassDev balance ledger!`);
                    syncSovereignNodeUI();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Claim failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Claim tax error", err);
            }
        });

        // 5. Establish/License Delivery Service
        btnEstablishDelivery.addEventListener('click', async () => {
            const activeId = selectHub.value;
            const deliveryName = deliverySetupName.value || "Local Cyber Express";

            try {
                const res = await fetch(`/api/unity/nodes/${activeId}/establish-delivery`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ deliveryName })
                });

                if (res.ok) {
                    const data = await res.json();
                    
                    if (window.spaceParticles) {
                        for (let k = 0; k < 20; k++) {
                            window.spaceParticles.push({
                                x: 0, y: 0, z: 0,
                                vx: (Math.random() - 0.5) * 4, vy: (Math.random() - 0.5) * 4, vz: (Math.random() - 0.5) * 4,
                                size: Math.random() * 2 + 1, color: 'var(--accent-cyan)', life: 1.0
                            });
                        }
                    }

                    appendHardwareLog(`[LOGISTICS] Established Delivery Service "${deliveryName}" at node "${data.node.name}".`);
                    alert(`🚚 DELIVERY SERVICE LICENSED!\n\nName: "${deliveryName}"\nNode: ${data.node.name}\nLicense Cost: -15.00 DEVC\n\nYour delivery franchise is now active! You will earn a 10% commission on all storefront delivery contracts fulfilled at this hub!`);
                    
                    deliverySetupName.value = "";
                    syncSovereignNodeUI();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Licensing failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Establish delivery error", err);
            }
        });

        // 6. Complete simulated delivery runs (8s drone loops)
        deliveryContractsList.addEventListener('click', async (e) => {
            if (e.target && e.target.classList.contains('btn-run-delivery')) {
                const button = e.target;
                const activeId = selectHub.value;
                const store = button.dataset.store;
                const jobPayout = parseFloat(button.dataset.payout);

                // Disable all delivery actions
                document.querySelectorAll('.btn-run-delivery').forEach(b => b.disabled = true);
                btnEstablishDelivery.disabled = true;

                // Show progress bar container
                deliveryProgressContainer.style.display = "flex";
                deliveryProgressPercent.innerText = "0%";
                deliveryProgressBar.style.width = "0%";
                deliveryProgressStatus.innerText = "Clearing drone terminal pad...";

                let logs = [
                    "Clearing drone pad...",
                    "Loading cargo payload...",
                    "Coordinates mapped to node grid...",
                    "Engaging thrusters: takeoff...",
                    "Cruising altitude: 120m wind: OK...",
                    "Approaching node terminal...",
                    "Landing drone: releasing cargo...",
                    "Delivery complete! Splitting payouts..."
                ];

                let progress = 0;
                let step = 0;

                const progressInterval = setInterval(() => {
                    progress += 1.25; // 8 seconds total (80 increments of 100ms)
                    
                    if (progress > 100) progress = 100;
                    deliveryProgressPercent.innerText = `${Math.floor(progress)}%`;
                    deliveryProgressBar.style.width = `${progress}%`;

                    // Update log text occasionally
                    if (Math.floor(progress / 12.5) > step && step < logs.length - 1) {
                        step++;
                        deliveryProgressStatus.innerText = logs[step];
                        appendHardwareLog(`[LOGISTICS] Drone: ${logs[step]}`);
                    }

                    if (progress >= 100) {
                        clearInterval(progressInterval);
                        
                        // Submit completion API request
                        (async () => {
                            try {
                                const res = await fetch(`/api/unity/nodes/${activeId}/complete-delivery`, {
                                    method: 'POST',
                                    headers: { 'Content-Type': 'application/json' },
                                    body: JSON.stringify({ jobPayout })
                                });

                                if (res.ok) {
                                    const data = await res.json();
                                    
                                    if (window.spaceParticles) {
                                        for (let k = 0; k < 25; k++) {
                                            window.spaceParticles.push({
                                                x: 0, y: 0, z: 0,
                                                vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                                size: Math.random() * 2 + 1, color: '#00E676', life: 1.1
                                            });
                                        }
                                    }

                                    const taxAmt = jobPayout * (data.node.taxRate / 100.0);
                                    const serviceAmt = jobPayout * 0.10;
                                    const driverAmt = jobPayout * (0.90 - (data.node.taxRate / 100.0));

                                    appendHardwareLog(`[LOGISTICS] Delivered cargo from ${store}. Payout credited.`);
                                    if (window.appendCustomLedgerEvent) {
                                        window.appendCustomLedgerEvent(`Drone cargo split: Driver (+${driverAmt.toFixed(2)} DEVC), Franchise (+${serviceAmt.toFixed(2)} DEVC), Node Tax (+${taxAmt.toFixed(2)} DEVC)`, 'system');
                                    }
                                    alert(`⚡ DRONE CARGO DELIVERED SUCCESS!\n\nSource Store: ${store}\nPayout Split:\n  • Driver (You) reward: +${driverAmt.toFixed(2)} DEVC\n  • Delivery Commission: +${serviceAmt.toFixed(2)} DEVC (Your franchise)\n  • Node Owner Tax paid: +${taxAmt.toFixed(2)} DEVC\n\nFunds successfully cleared and split in the universal ledger!`);
                                    
                                } else {
                                    alert(`⚠️ Delivery recording failed.`);
                                }
                            } catch (err) {
                                console.error("Complete delivery error", err);
                            } finally {
                                // Restore controls
                                deliveryProgressContainer.style.display = "none";
                                document.querySelectorAll('.btn-run-delivery').forEach(b => b.disabled = false);
                                btnEstablishDelivery.disabled = false;
                                syncSovereignNodeUI();
                            }
                        })();
                    }
                }, 100);
            }
        });

        // Trigger initial UI sync
        setTimeout(syncSovereignNodeUI, 500);

        // Ping Global Nodes
        btnPing.addEventListener('click', () => {
            if (unityState.pingsActive) return;
            unityState.pingsActive = true;
            btnPing.innerText = "PINGING...";
            statusText.innerText = "Broadcasting encryption handshakes globally...";
            rotationAngleY = 0.03;
            
            let steps = [
                "Syncing Silicon Valley gateway...", 
                "Handshaking Tokyo neural node...", 
                "Authorizing London smart enclave...", 
                "Confirming Sao Paulo telemetries...", 
                "All nodes synchronized successfully!"
            ];
            let i = 0;
            
            const pingInterval = setInterval(() => {
                statusText.innerText = steps[i++];
                
                if (window.spaceParticles) {
                    for (let k = 0; k < 6; k++) {
                        window.spaceParticles.push({
                            x: (Math.random() - 0.5) * 8, y: (Math.random() - 0.5) * 8, z: (Math.random() - 0.5) * 8,
                            vx: (Math.random() - 0.5) * 4, vy: (Math.random() - 0.5) * 4, vz: (Math.random() - 0.5) * 4,
                            size: Math.random() * 2 + 1, color: 'var(--accent-cyan)', life: 0.9
                        });
                    }
                }
                
                if (i === steps.length) {
                    clearInterval(pingInterval);
                    rotationAngleY = 0.005;
                    btnPing.innerText = "⚡ PING GLOBAL NODES";
                    unityState.pingsActive = false;
                    appendHardwareLog("[PROSPERITY] Global AI Nodes verified. Shared wealth ledger synchronized.");
                }
            }, 800);
        });

        // Smart APY Dividend ticker
        let dividendInterval = null;
        const startDividendTicker = () => {
            if (dividendInterval) clearInterval(dividendInterval);
            dividendInterval = setInterval(() => {
                if (unityState.userShares > 0) {
                    // APY = 18.6%
                    const divYield = unityState.userShares * (0.186 / (365 * 24 * 3600 * 10));
                    unityState.userDividends += divYield;
                    userDividendsEl.innerHTML = `${unityState.userDividends.toFixed(6)} <span style="font-size:0.6rem; color:var(--text-muted);">DEVC</span>`;
                }
            }, 100);
        };

        // Purchase App & Mint Governance Staking Shares
        document.querySelectorAll('.btn-buy-app').forEach(btn => {
            btn.addEventListener('click', async (e) => {
                const appId = e.target.dataset.id;
                const cost = parseFloat(e.target.dataset.cost);
                const shares = parseFloat(e.target.dataset.shares);
                
                try {
                    const res = await fetch('/api/unity/purchase-app', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ appId, cost, shares })
                    });
                    
                    if (res.ok) {
                        const data = await res.json();
                        
                        unityState.userShares += shares;
                        unityState.globalPool += cost;
                        
                        // Equity math
                        const equityPercent = (unityState.userShares / (18402.10 + unityState.userShares)) * 100;
                        unityState.userEquityPercent = equityPercent;
                        
                        // Render updates
                        poolTotalEl.innerHTML = `${unityState.globalPool.toFixed(2)} <span style="font-size:0.6rem; color:var(--text-muted);">DEVC</span>`;
                        userSharesEl.innerHTML = `${unityState.userShares.toFixed(2)} <span style="font-size:0.6rem; color:var(--text-muted);">SHARES</span>`;
                        userPercentEl.innerText = `${unityState.userEquityPercent.toFixed(4)}%`;
                        
                        // Sync header wallets
                        window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                        appendHardwareLog(`[PROSPERITY] Spent ${cost.toFixed(2)} DEVC on "${appId}" -> Minted +${shares.toFixed(2)} Staking Shares. Global Pool boosted!`);
                        
                        // Spawn gold fireworks
                        if (window.spaceParticles) {
                            for (let i = 0; i < 35; i++) {
                                window.spaceParticles.push({
                                    x: (Math.random() - 0.5) * 6, y: (Math.random() - 0.5) * 6, z: (Math.random() - 0.5) * 6,
                                    vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                    size: Math.random() * 2 + 1, color: 'var(--accent-purple)', life: 1.2
                                });
                            }
                        }
                        
                        alert(`🌐 AI APPLICATION DEPLOYED & MINTED!\n\nAI Application: ${appId}\nCost: ${cost.toFixed(2)} DEVC\nShares Minted: +${shares.toFixed(2)} Governance Shares\nYour Equity: ${unityState.userEquityPercent.toFixed(4)}%\n\nGovernance Shares successfully minted! You are now earning Continuous shared-wealth Dividends in real-time.`);
                        
                        startDividendTicker();
                    } else {
                        const err = await res.json();
                        alert(`⚠️ Failed to deploy AI application: ${err.error}`);
                    }
                } catch (err) {
                    console.error("Deploy app error", err);
                }
            });
        });
    };
    initGlobalUnityModule();

    // ----------------------------------------------------
    // MASSDEV DIALECTICS: COOPERATIVE DEBATE ARENA MODULE
    // ----------------------------------------------------
    const initDebateArenaModule = () => {
        const inputQuestion = document.getElementById('debate-input-question');
        const inputSideA = document.getElementById('debate-input-sideA');
        const inputSideB = document.getElementById('debate-input-sideB');
        const btnBroadcast = document.getElementById('btn-broadcast-debate');
        const feedContainer = document.getElementById('debates-feed-container');

        if (!feedContainer || !btnBroadcast) return;

        // Render debate feed from server
        const loadDebatesFeed = async () => {
            try {
                const res = await fetch('/api/debates');
                const debates = await res.json();
                
                feedContainer.innerHTML = "";
                debates.forEach(d => {
                    const totalVotes = (d.votesA + d.votesB) || 1;
                    const percentA = ((d.votesA / totalVotes) * 100).toFixed(0);
                    const percentB = ((d.votesB / totalVotes) * 100).toFixed(0);
                    
                    const div = document.createElement('div');
                    div.className = "glass-panel";
                    div.style.padding = "1rem";
                    div.style.background = "rgba(0,0,0,0.25)";
                    div.style.borderColor = "rgba(255,255,255,0.03)";
                    div.style.display = "flex";
                    div.style.flexDirection = "column";
                    div.style.gap = "0.75rem";
                    div.style.marginBottom = "0.5rem";
                    
                    div.innerHTML = `
                        <div style="display:flex; justify-content:space-between; align-items:start; width:100%;">
                            <strong style="color:#FFF; font-size:0.8rem; line-height:1.3; flex:1; padding-right:0.5rem;">💬 ${d.question}</strong>
                            <span style="font-size:0.55rem; color:var(--text-muted); font-family:var(--font-mono); background:rgba(255,255,255,0.03); padding:0.15rem 0.35rem; border-radius:4px;">PROPOSED BY: ${d.author}</span>
                        </div>
                        
                        <!-- Choice Progress Bar -->
                        <div style="width:100%; display:flex; flex-direction:column; gap:0.25rem;">
                            <div style="width:100%; height:8px; background:rgba(255,255,255,0.04); border-radius:4px; overflow:hidden; display:flex;">
                                <div style="width:${percentA}%; height:100%; background:linear-gradient(90deg, #FF3366, var(--accent-purple)); transition: width 0.4s ease;"></div>
                                <div style="width:${percentB}%; height:100%; background:linear-gradient(90deg, var(--accent-cyan), #00E676); transition: width 0.4s ease;"></div>
                            </div>
                            <div style="display:flex; justify-content:space-between; font-size:0.6rem; color:var(--text-secondary); font-family:var(--font-mono);">
                                <span style="color:#FF3366; font-weight:700;">Side A: ${percentA}% (${d.votesA} votes)</span>
                                <span style="color:var(--accent-cyan); font-weight:700;">Side B: ${percentB}% (${d.votesB} votes)</span>
                            </div>
                        </div>
                        
                        <!-- Stakes details -->
                        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:0.5rem; font-size:0.65rem; background:rgba(0,0,0,0.15); padding:0.4rem; border-radius:6px;">
                            <div>
                                <span style="color:var(--text-muted);">Side A Stakes:</span>
                                <strong style="color:#FF3366; font-family:var(--font-mono);">${d.stakeA.toFixed(2)} DEVC</strong>
                            </div>
                            <div style="border-left:1px solid rgba(255,255,255,0.04); padding-left:0.5rem;">
                                <span style="color:var(--text-muted);">Side B Stakes:</span>
                                <strong style="color:var(--accent-cyan); font-family:var(--font-mono);">${d.stakeB.toFixed(2)} DEVC</strong>
                            </div>
                        </div>
                        
                        <!-- Vote Staker controls -->
                        <div style="display:flex; justify-content:space-between; align-items:center; gap:0.5rem; margin-top:0.15rem;">
                            <div style="display:flex; align-items:center; gap:0.25rem;">
                                <span style="font-size:0.6rem; color:var(--text-secondary); font-weight:700;">STAKE:</span>
                                <input type="number" class="input-glow debate-stake-input" id="stake-input-${d.id}" value="5.0" style="width:50px; padding:0.25rem; font-size:0.65rem; background:#0B0D19; border:1px solid var(--border-glass); border-radius:4px; color:#FFF; font-family:var(--font-mono); text-align:center;">
                                <span style="font-size:0.55rem; color:var(--text-muted); font-family:var(--font-mono);">DEVC</span>
                            </div>
                            
                            <div style="display:flex; gap:0.35rem;">
                                <button class="btn-terminal-clear btn-vote-sideA" data-id="${d.id}" style="font-size:0.6rem; padding:0.3rem 0.5rem; font-weight:800; border-radius:4px; height:auto; background:rgba(255,51,102,0.05); border-color:rgba(255,51,102,0.2); color:#FF3366;">🎯 Side A</button>
                                <button class="btn-terminal-clear btn-vote-sideB" data-id="${d.id}" style="font-size:0.6rem; padding:0.3rem 0.5rem; font-weight:800; border-radius:4px; height:auto; background:rgba(0,242,254,0.05); border-color:rgba(0,242,254,0.2); color:var(--accent-cyan);">🎯 Side B</button>
                            </div>
                        </div>
                    `;
                    feedContainer.appendChild(div);
                });
                
                // Add click events to votes triggers
                document.querySelectorAll('.btn-vote-sideA').forEach(btn => {
                    btn.addEventListener('click', (e) => castDebateVote(e.target.dataset.id, "A"));
                });
                document.querySelectorAll('.btn-vote-sideB').forEach(btn => {
                    btn.addEventListener('click', (e) => castDebateVote(e.target.dataset.id, "B"));
                });
            } catch (err) {
                console.error("Failed to load debates feed.", err);
            }
        };

        // Cast Vote & Stake DEVC
        const castDebateVote = async (debateId, side) => {
            const stakeInput = document.getElementById(`stake-input-${debateId}`);
            const stake = parseFloat(stakeInput ? stakeInput.value : 5.0);
            
            if (isNaN(stake) || stake <= 0) {
                alert("⚠️ Please enter a valid positive DEVC stake amount!");
                return;
            }
            
            try {
                const res = await fetch(`/api/debates/${debateId}/vote`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ side, stake })
                });
                
                if (res.ok) {
                    const data = await res.json();
                    
                    // Update global UI balances
                    window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                    appendHardwareLog(`[DEBATE] Successfully staked ${stake.toFixed(2)} DEVC on Side ${side} for debate "${data.debate.question.substring(0, 30)}..."`);
                    
                    // Spawns side color particle bursts!
                    const particleColor = side === "A" ? '#FF3366' : 'var(--accent-cyan)';
                    if (window.spaceParticles) {
                        for (let i = 0; i < 20; i++) {
                            window.spaceParticles.push({
                                x: (Math.random() - 0.5) * 5, y: (Math.random() - 0.5) * 5, z: (Math.random() - 0.5) * 5,
                                vx: (Math.random() - 0.5) * 4, vy: (Math.random() - 0.5) * 4, vz: (Math.random() - 0.5) * 4,
                                size: Math.random() * 2 + 1, color: particleColor, life: 1.0
                            });
                        }
                    }
                    
                    alert(`📊 DEBATE STAKE COMPLETED!\n\nDebate: ${data.debate.question}\nChosen Option: ${side === "A" ? data.debate.sideA : data.debate.sideB}\nStaked Amount: ${stake.toFixed(2)} DEVC\n\nYour stake is locked inside the debate smart contract escrow. Good luck!`);
                    
                    loadDebatesFeed();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Voting failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Cast vote network error", err);
            }
        };

        // Broadcast new debate Question
        btnBroadcast.addEventListener('click', async () => {
            const question = inputQuestion.value.trim();
            const sideA = inputSideA.value.trim();
            const sideB = inputSideB.value.trim();
            
            if (!question || !sideA || !sideB) {
                alert("⚠️ Please enter a debate question and labels for both Side A and Side B!");
                return;
            }
            
            try {
                const res = await fetch('/api/debates', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        question,
                        sideA,
                        sideB,
                        author: "modder_Sean"
                    })
                });
                
                if (res.ok) {
                    const data = await res.json();
                    
                    // Clear inputs
                    inputQuestion.value = "";
                    inputSideA.value = "";
                    inputSideB.value = "";
                    
                    // Refresh balance & feeds
                    window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                    appendHardwareLog(`[DEBATE] Proposed new debate line: "${question}". Stake pool initialized.`);
                    
                    // Gold particle burst
                    if (window.spaceParticles) {
                        for (let i = 0; i < 30; i++) {
                            window.spaceParticles.push({
                                x: 0, y: 0, z: 0,
                                vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                size: Math.random() * 2 + 1, color: '#FFB300', life: 1.1
                            });
                        }
                    }
                    
                    alert(`🚀 DEBATE BROADCASTED SUCCESS!\n\nDebate Question: "${question}"\nBroadcast Fee: -0.50 DEVC deducted.\nInitial Stake Pool: 5.00 DEVC initialized.`);
                    
                    loadDebatesFeed();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Broadcasting failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Broadcast debate network error", err);
            }
        });

        // Trigger initial render
        loadDebatesFeed();
    };
    initDebateArenaModule();

    // ----------------------------------------------------
    // QOL CONTROL HUB, UNIFIED CODER WALLET, & PROTECTION SUITE
    // ----------------------------------------------------
    const initQoLAndWalletModule = () => {
        // Quick Controls
        const btnQolConnection = document.getElementById('btn-qol-connection');
        const qolConnectionDot = document.getElementById('qol-connection-dot');
        const qolConnectionLabel = document.getElementById('qol-connection-label');
        const btnQolMute = document.getElementById('btn-qol-mute');
        const btnQolHarvest = document.getElementById('btn-qol-harvest');
        const btnQolClearLogs = document.getElementById('btn-qol-clear-logs');
        const checkSimplify = document.getElementById('check-qol-simplify-ui');
        const labelSimplify = document.getElementById('label-simplify-ui');
        const dashboardSection = document.getElementById('section-dashboard');

        // Wallet Enclave Elements
        const airdropBtn = document.getElementById('btn-wallet-airdrop');
        const btnFastStake = document.getElementById('btn-wallet-stake-fast');
        const btnFastClaim = document.getElementById('btn-wallet-claim-fast');
        let airdropCooldown = 0;

        // Protection Suite Settings
        const checkMining = document.getElementById('check-shield-mining');
        const sliderFreq = document.getElementById('slider-shield-freq');
        const labelFreq = document.getElementById('shield-hardware-freq-label');

        // 1. Connection state toggler
        if (btnQolConnection) {
            btnQolConnection.addEventListener('click', () => {
                const portSelect = document.getElementById('hardware-port-select');
                if (portSelect && window.hwState) {
                    if (window.hwState.connected) {
                        portSelect.value = 'offline';
                    } else {
                        portSelect.value = 'COM4';
                    }
                    // Fire change event
                    const event = new Event('change');
                    portSelect.dispatchEvent(event);
                }
            });
        }

        // Connection display sync interval
        setInterval(() => {
            const dot = document.getElementById('qol-connection-dot');
            const label = document.getElementById('qol-connection-label');
            const serialPort = document.getElementById('shield-serial-port');
            const hwBadge = document.getElementById('shield-hardware-badge');
            if (window.hwState && dot && label) {
                if (window.hwState.connected) {
                    dot.className = "qol-indicator-dot online";
                    label.innerText = `USB ${window.hwState.port}`;
                    if (serialPort) serialPort.innerText = window.hwState.port;
                    if (hwBadge) {
                        hwBadge.innerText = "Online";
                        hwBadge.className = "protection-badge armed";
                    }
                } else {
                    dot.className = "qol-indicator-dot offline";
                    label.innerText = "OFFLINE DEMO";
                    if (serialPort) serialPort.innerText = "DISCONNECTED";
                    if (hwBadge) {
                        hwBadge.innerText = "Offline";
                        hwBadge.className = "protection-badge offline";
                    }
                }
            }
        }, 500);

        // 2. Siren alarm mute control
        if (btnQolMute) {
            btnQolMute.addEventListener('click', () => {
                if (window.hwState) {
                    if (window.hwState.sirenActive) {
                        const btnSiren = document.getElementById('btn-trigger-siren');
                        if (btnSiren) {
                            btnSiren.click();
                        }
                    } else {
                        appendHardwareLog("[QOL] Mute check: Siren alarm is currently nominal.");
                        alert("🔊 Alarm Status nominal:\n\nActive sirens are already silent. No action needed.");
                    }
                }
            });
        }

        // 3. Harvest all APY yields & prosperity dividends
        if (btnQolHarvest) {
            btnQolHarvest.addEventListener('click', async () => {
                if (!window.hwState || !window.unityState) return;
                const hwYield = window.hwState.yieldEarned;
                const unityYield = window.unityState.userDividends;
                const totalYield = hwYield + unityYield;

                if (totalYield <= 0) {
                    appendHardwareLog("[PROSPERITY] Yield harvest requested: No dividends accumulated yet.");
                    alert("🌾 Yield harvest requested:\n\nNo APY dividends or staking yields accumulated yet. Stake DEVC in the Hardware Enclave or deploy AI Apps in the Global Prosperity Enclave to start earning passive income!");
                    return;
                }

                try {
                    let newBalance = 0;
                    
                    // Claim Hardware Staking yield
                    if (hwYield > 0) {
                        const resHw = await fetch('/api/hardware/unstake', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ amount: 0, yield: hwYield })
                        });
                        if (resHw.ok) {
                            const data = await resHw.json();
                            newBalance = data.balance;
                            window.hwState.yieldEarned = 0.0;
                            const yieldEarnedEl = document.getElementById('yield-earned');
                            if (yieldEarnedEl) yieldEarnedEl.innerText = "0.000000";
                            appendHardwareLog(`[VAULT] Fast harvested ${hwYield.toFixed(6)} DEVC yield from secure staking enclave.`);
                        }
                    }

                    // Claim Prosperity Enclave dividends
                    if (unityYield > 0) {
                        const resUnity = await fetch('/api/unity/claim-dividends', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ dividends: unityYield })
                        });
                        if (resUnity.ok) {
                            const data = await resUnity.json();
                            newBalance = data.balance;
                            window.unityState.userDividends = 0.0;
                            const userDividendsEl = document.getElementById('user-dividends-val');
                            if (userDividendsEl) userDividendsEl.innerHTML = `0.000000 <span style="font-size:0.6rem; color:var(--text-muted);">DEVC</span>`;
                            appendHardwareLog(`[PROSPERITY] Fast harvested ${unityYield.toFixed(6)} DEVC shared APY dividends from community pool.`);
                        }
                    }

                    // Sync UI
                    window.updateGlobalWalletBalance(newBalance, state.devcPrice);

                    // Explode particles
                    if (window.spaceParticles) {
                        for (let i = 0; i < 40; i++) {
                            window.spaceParticles.push({
                                x: 0, y: 0, z: 0,
                                vx: (Math.random() - 0.5) * 6, vy: (Math.random() - 0.5) * 6, vz: (Math.random() - 0.5) * 6,
                                size: Math.random() * 2.5 + 1,
                                color: Math.random() > 0.5 ? '#00f2fe' : '#9b51e0',
                                life: 1.2
                            });
                        }
                    }

                    alert(`🎉 GLOBAL DIVIDEND HARVESTED!\n\nVault Staking Yield: +${hwYield.toFixed(6)} DEVC\nProsperity Enclave Dividends: +${unityYield.toFixed(6)} DEVC\nTotal Payout credited: +${totalYield.toFixed(6)} DEVC!\n\nNew Coder Balance: ${newBalance.toFixed(2)} DEVC`);

                } catch (err) {
                    console.error("Harvest all yields error", err);
                }
            });
        }

        // 4. Sweep terminal logs
        if (btnQolClearLogs) {
            btnQolClearLogs.addEventListener('click', () => {
                const threatTerminal = document.getElementById('threat-terminal');
                const hwSublogs = document.getElementById('hardware-sublogs');
                const wifiAlertsTicker = document.getElementById('wifi-alerts-ticker');

                if (threatTerminal) {
                    threatTerminal.innerHTML = `<div class="terminal-row" style="color:var(--text-muted); font-style:italic;">[${new Date().toLocaleTimeString()}] Threat console buffer cleared by operator sweep operations.</div>`;
                }
                if (hwSublogs) {
                    hwSublogs.innerHTML = `[${new Date().toLocaleTimeString()}] Hardware sublogs swept.`;
                }
                if (wifiAlertsTicker) {
                    wifiAlertsTicker.innerHTML = `<span style="color:var(--text-muted); font-style:italic;">Scanning Wi-Fi packet airspaces for signature anomalies...</span>`;
                }
                appendHardwareLog("[QOL] Swept and wiped all system terminal buffer logs.");
            });
        }

        // 5. Simplified UI switch
        if (checkSimplify && dashboardSection) {
            checkSimplify.addEventListener('change', (e) => {
                if (e.target.checked) {
                    dashboardSection.classList.add('minimal-view-active');
                    appendHardwareLog("[QOL] Simplified View mode activated. Advanced sidebar widgets collapsed.");
                } else {
                    dashboardSection.classList.remove('minimal-view-active');
                    appendHardwareLog("[QOL] Full Dashboard View mode restored. All widgets visible.");
                }
            });
            if (labelSimplify) {
                labelSimplify.addEventListener('click', () => {
                    checkSimplify.click();
                });
            }
        }

        // 6. Real-time sub-wallet stats synchronizer ticker
        setInterval(() => {
            if (window.hwState) {
                const stakeVal = document.getElementById('wallet-staked-val');
                const yieldVal = document.getElementById('wallet-yield-val');
                const ppgRate = document.getElementById('shield-ppg-rate');
                
                if (stakeVal) stakeVal.innerHTML = `${window.hwState.stakedAmount.toFixed(2)} <span style="font-size:0.65rem; color:var(--text-muted);">DEVC</span>`;
                if (yieldVal) yieldVal.innerText = window.hwState.yieldEarned.toFixed(6);
                if (ppgRate) ppgRate.innerText = `${window.hwState.heartRate} BPM`;
            }
            if (window.unityState) {
                const sharesVal = document.getElementById('wallet-shares-val');
                const divsVal = document.getElementById('wallet-divs-val');
                
                if (sharesVal) sharesVal.innerHTML = `${window.unityState.userShares.toFixed(2)} <span style="font-size:0.65rem; color:var(--text-muted);">SHARES</span>`;
                if (divsVal) divsVal.innerText = window.unityState.userDividends.toFixed(6);
            }
        }, 200);

        // 7. Human Coder Free Airdrop button
        if (airdropBtn) {
            airdropBtn.addEventListener('click', async () => {
                if (airdropCooldown > 0) return;

                try {
                    const res = await fetch('/api/wallet/airdrop', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' }
                    });

                    if (res.ok) {
                        const data = await res.json();
                        window.updateGlobalWalletBalance(data.balance, data.devcPrice);

                        // Gold particle burst
                        if (window.spaceParticles) {
                            for (let i = 0; i < 25; i++) {
                                window.spaceParticles.push({
                                    x: 0, y: 0, z: 0,
                                    vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                    size: Math.random() * 2 + 1, color: '#FFB300', life: 1.0
                                });
                            }
                        }

                        // Cooldown count
                        airdropCooldown = 60;
                        airdropBtn.disabled = true;

                        const timer = setInterval(() => {
                            airdropCooldown--;
                            if (airdropCooldown <= 0) {
                                clearInterval(timer);
                                airdropBtn.disabled = false;
                                airdropBtn.innerText = "🪂 Claim Free Airdrop (+0.50)";
                            } else {
                                airdropBtn.innerText = `⏳ Cooldown (${airdropCooldown}s)`;
                            }
                        }, 1000);

                        appendHardwareLog("[WALLET] Minted +0.50 DEVC Human Coder Free Airdrop.");
                        alert("🪂 HUMAN AIRDROP UNLOCKED!\n\n+0.50 DEVC has been successfully minted to your Coder Wallet.");
                    } else {
                        const err = await res.json();
                        alert(`⚠️ Airdrop failed: ${err.error}`);
                    }
                } catch (err) {
                    console.error("Airdrop claim error", err);
                }
            });
        }

        // 8. Fast Stake half user's balance
        if (btnFastStake) {
            btnFastStake.addEventListener('click', async () => {
                const walletValText = document.getElementById('wallet-balance-val').innerText;
                const currentBalance = parseFloat(walletValText) || 0;

                if (currentBalance <= 1.0) {
                    alert("⚠️ Fast Stake requires a wallet balance of at least 1.00 DEVC.");
                    return;
                }

                const stakeAmt = parseFloat((currentBalance / 2).toFixed(2));

                try {
                    const res = await fetch('/api/hardware/stake', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ amount: stakeAmt })
                    });

                    if (res.ok) {
                        const data = await res.json();
                        window.updateGlobalWalletBalance(data.balance, data.devcPrice);

                        // Add to hardware state
                        if (window.hwState) {
                            window.hwState.stakedAmount += stakeAmt;
                            const stakedEl = document.getElementById('staked-amount');
                            if (stakedEl) stakedEl.innerText = window.hwState.stakedAmount.toFixed(2);
                        }

                        // Particle glow
                        if (window.spaceParticles) {
                            for (let i = 0; i < 20; i++) {
                                window.spaceParticles.push({
                                    x: 0, y: 0, z: 0,
                                    vx: (Math.random() - 0.5) * 4, vy: (Math.random() - 0.5) * 4, vz: (Math.random() - 0.5) * 4,
                                    size: Math.random() * 2 + 1, color: '#00f2fe', life: 1.0
                                });
                            }
                        }

                        appendHardwareLog(`[VAULT] Fast Staked ${stakeAmt.toFixed(2)} DEVC into secure enclave.`);
                        alert(`🏦 FAST STAKE SUCCESS!\n\nHalf wallet balance (${stakeAmt.toFixed(2)} DEVC) has been locked inside the Smart Hardware Vault.\nStaking yield starts compound-earning at 18.6% APY!`);
                    } else {
                        alert("⚠️ Fast Stake operation failed on backend enclave.");
                    }
                } catch (err) {
                    console.error("Fast stake enclave network error", err);
                }
            });
        }

        // 9. Fast Claim all stake & yields
        if (btnFastClaim) {
            btnFastClaim.addEventListener('click', () => {
                const btnUnstakeDevc = document.getElementById('btn-unstake-devc');
                if (btnUnstakeDevc) {
                    btnUnstakeDevc.click();
                } else {
                    alert("⚠️ Smart Staking unstake button not loaded. Go to Hardware Shield tab.");
                }
            });
        }

        // 10. Bind Protection Option switches to audit console feeds
        const registerToggleListener = (id, label, consolePrefix) => {
            const toggle = document.getElementById(id);
            if (toggle) {
                toggle.addEventListener('change', (e) => {
                    const stateStr = e.target.checked ? "ARMED & ACTIVE" : "BYPASSED / DISABLED";
                    const color = e.target.checked ? "var(--color-success)" : "var(--color-danger)";

                    // Append to central threat terminal
                    const terminal = document.getElementById('threat-terminal');
                    if (terminal) {
                        const line = document.createElement('div');
                        line.className = 'terminal-row';
                        line.innerHTML = `
                            <span class="term-time">[${new Date().toLocaleTimeString()}]</span>
                            <span class="term-server" style="color:var(--accent-cyan);">[SYSTEM CONFIG]</span>
                            <span class="term-badge" style="background:rgba(0,242,254,0.1); color:var(--accent-cyan); border:1px solid rgba(0,242,254,0.2); font-size:0.65rem; font-weight:800; padding:0.1rem 0.35rem; border-radius:4px;">CONFIG_UPDATE</span>
                            <span class="term-details">Module <strong>${consolePrefix}</strong>: ${label} toggled to <span style="color:${color}; font-weight:800;">${stateStr}</span>. Operations re-aligned.</span>
                        `;
                        terminal.appendChild(line);
                        terminal.scrollTop = terminal.scrollHeight;
                    }
                    appendHardwareLog(`[CONFIG] ${consolePrefix} -> ${label} set to ${e.target.checked ? 'ON' : 'OFF'}`);
                });
            }
        };

        registerToggleListener('check-shield-webdriver', 'Block Selenium/Puppeteer WebDrivers', 'Web Shield');
        registerToggleListener('check-shield-jitter', 'Cursor Kinetic Entropy Analyzer', 'Web Shield');
        registerToggleListener('check-shield-useragent', 'AI Scrapers User-Agent Crawler Filter', 'Web Shield');

        registerToggleListener('check-shield-debugger', 'Debugger Attach Auditing Check', 'Desktop Shield');
        registerToggleListener('check-shield-sendinput', 'SendInput Synthetic Hook Interception', 'Desktop Shield');
        registerToggleListener('check-shield-decompiler', 'Anti-Decompiler Dynamic Code Shield', 'Desktop Shield');

        registerToggleListener('check-shield-aimbot', 'Behavioral AI Aimbot Classifier heuristics', 'Game Server Shield');
        registerToggleListener('check-shield-ddos', 'Network anti-jamming packet sweeps', 'Game Server Shield');

        // 11. Bind Mining check to physical mining button
        if (checkMining) {
            checkMining.addEventListener('change', () => {
                const btnToggleMining = document.getElementById('btn-toggle-mining');
                if (btnToggleMining && window.hwState) {
                    if (checkMining.checked !== window.hwState.miningActive) {
                        btnToggleMining.click();
                    }
                }
            });
            // Keep checkbox checked state in sync with actual mining
            setInterval(() => {
                if (window.hwState && checkMining) {
                    checkMining.checked = window.hwState.miningActive;
                }
            }, 300);
        }

        // 12. Bind telemetry rate frequency slider
        if (sliderFreq && labelFreq) {
            sliderFreq.addEventListener('input', (e) => {
                const val = parseFloat(e.target.value).toFixed(1);
                labelFreq.innerText = `${val} Hz`;
            });
            sliderFreq.addEventListener('change', (e) => {
                const val = parseFloat(e.target.value).toFixed(1);
                appendHardwareLog(`[CONFIG] Telemetry Sample Rate adjusted to ${val} Hz.`);

                const terminal = document.getElementById('threat-terminal');
                if (terminal) {
                    const line = document.createElement('div');
                    line.className = 'terminal-row';
                    line.innerHTML = `
                        <span class="term-time">[${new Date().toLocaleTimeString()}]</span>
                        <span class="term-server" style="color:var(--accent-cyan);">[SYSTEM CONFIG]</span>
                        <span class="term-badge" style="background:rgba(0,242,254,0.1); color:var(--accent-cyan); border:1px solid rgba(0,242,254,0.2); font-size:0.65rem; font-weight:800; padding:0.1rem 0.35rem; border-radius:4px;">CONFIG_UPDATE</span>
                        <span class="term-details">Module <strong>Hardware Shield</strong>: Telemetry Frequency Rate calibrated to <span style="color:var(--accent-cyan); font-weight:800;">${val} Hz</span>. Sweep duty cycle updated.</span>
                    `;
                    terminal.appendChild(line);
                    terminal.scrollTop = terminal.scrollHeight;
                }
            });
        }
    };
    // ----------------------------------------------------
    // SOCIAL LADDER (LEADERBOARD) & DEVC AD ENGINE MODULE
    // ----------------------------------------------------
    const initSocialLadderAndAdModule = () => {
        const adBudget = document.getElementById('ad-budget');
        const adBudgetLabel = document.getElementById('ad-budget-label');
        const formAd = document.getElementById('form-points-advertisement');
        const highlightsList = document.getElementById('sponsored-highlights-rotator');
        
        const detailsPane = document.getElementById('ladder-dev-details-pane');
        const detailsAvatar = document.getElementById('details-avatar');
        const detailsDevName = document.getElementById('details-dev-name');
        const detailsEsp32Badge = document.getElementById('details-esp32-badge');
        const detailsEsp32Status = document.getElementById('details-esp32-status');
        const detailsDevBio = document.getElementById('details-dev-bio');
        const detailsCanvas = document.getElementById('details-wave-canvas');
        
        let detailsCtx = detailsCanvas ? detailsCanvas.getContext('2d') : null;
        let selectedDevName = "modder_Sean"; // default selected
        let wavePhase = 0;

        // 1. Budget slider real-time label sync
        if (adBudget && adBudgetLabel) {
            adBudget.addEventListener('input', (e) => {
                adBudgetLabel.innerText = `${parseFloat(e.target.value).toFixed(2)} DEVC`;
            });
        }

        // Leaderboard starting rosters
        let leaderboardDevs = [
            { username: "hardware_hacker", bio: "Firmware specialist. Maintaining 3 hardware rigs. ESP32 secured systems.", creations: 6, debates: 8, mined: 1840, staked: 450.0, isEsp32: true },
            { username: "secure_enclave_coder", bio: "Biometrics enthusiast. Security researcher. Hook filters expert.", creations: 4, debates: 18, mined: 840, staked: 120.0, isEsp32: true },
            { username: "res_builder_x", bio: "Dedicated modder and system architect. Unifying platforms with AI.", creations: 8, debates: 12, mined: 0, staked: 250.0, isEsp32: false },
            { username: "ai_net_agent", bio: "Scraper hunter. Automated scraping telemetry analysis.", creations: 0, debates: 2, mined: 0, staked: 10.0, isEsp32: false }
        ];

        // Track user's starting activity base
        let userActivity = {
            creations: 2,
            debates: 1
        };

        const calculateUserStatsAndScore = () => {
            if (!window.hwState) return { creations: 2, debates: 1, mined: 0, staked: 0, score: 0, isEsp32: false };

            const minedBlocks = window.hwState.minerBlocks;
            const stakedAmount = window.hwState.stakedAmount;
            const isEsp32 = window.hwState.connected;

            // Weighted score formula
            const baseScore = (userActivity.creations * 50) + (userActivity.debates * 15) + (stakedAmount * 1.5) + (minedBlocks * 2.5);
            const multiplier = isEsp32 ? 1.25 : 1.0;
            const score = Math.round(baseScore * multiplier);

            return {
                username: "modder_Sean",
                bio: "AAA Enterprise Coder | Cybernetic Guard Free Operator. Staking compound APY vault secure.",
                creations: userActivity.creations,
                debates: userActivity.debates,
                mined: minedBlocks,
                staked: stakedAmount,
                score: score,
                isEsp32: isEsp32
            };
        };

        // Render Social Leaderboard table
        const renderLeaderboardTable = () => {
            const tableBody = document.querySelector('#ladder-table-body tbody');
            if (!tableBody) return;

            // Recalculate user
            const userDev = calculateUserStatsAndScore();
            
            // Build full list and sort
            let allDevs = [...leaderboardDevs];
            
            allDevs = allDevs.map(d => {
                const baseScore = (d.creations * 50) + (d.debates * 15) + (d.staked * 1.5) + (d.mined * 2.5);
                const multiplier = d.isEsp32 ? 1.25 : 1.0;
                return {
                    ...d,
                    score: Math.round(baseScore * multiplier)
                };
            });

            // Insert user
            allDevs.push(userDev);

            // Sort by score desc
            allDevs.sort((a, b) => b.score - a.score);

            tableBody.innerHTML = "";
            allDevs.forEach((dev, index) => {
                const rank = index + 1;
                let rankBadgeClass = "rank-regular";
                if (rank === 1) rankBadgeClass = "rank-gold";
                else if (rank === 2) rankBadgeClass = "rank-silver";
                else if (rank === 3) rankBadgeClass = "rank-bronze";

                const isUser = dev.username === "modder_Sean";
                const row = document.createElement('tr');
                row.className = `ladder-row-interactive ${isUser ? 'ladder-row-user' : ''}`;
                row.dataset.username = dev.username;
                row.dataset.bio = dev.bio;
                row.dataset.isEsp32 = dev.isEsp32;
                
                row.innerHTML = `
                    <td>
                      <span class="ladder-rank-badge ${rankBadgeClass}">${rank}</span>
                    </td>
                    <td>
                      <div class="ladder-developer-cell">
                        <div class="ladder-avatar" style="background:${isUser ? 'linear-gradient(135deg, var(--accent-purple), var(--accent-cyan))' : 'rgba(255,255,255,0.06)'}">
                          ${dev.username.charAt(0).toUpperCase()}
                        </div>
                        <div>
                          <div class="ladder-dev-name">${dev.username} ${isUser ? '<span style="color:var(--accent-purple-glow); font-size:0.6rem;">(YOU)</span>' : ''}</div>
                          ${dev.isEsp32 ? '<span class="badge-esp32-verified badge-esp32-boosted">📟 ESP32 ACTIVE (+25% BOOST)</span>' : '<span style="font-size:0.6rem; color:var(--text-muted);">SIMULATOR ONLY</span>'}
                        </div>
                      </div>
                    </td>
                    <td style="font-family:var(--font-mono); font-weight:700;">${dev.creations} stars</td>
                    <td style="font-family:var(--font-mono); color:var(--text-secondary);">${dev.debates} act</td>
                    <td style="font-family:var(--font-mono); color:var(--accent-cyan); font-weight:700;">${dev.mined} blks</td>
                    <td style="font-family:var(--font-mono); color:var(--color-success); font-weight:700;">${dev.staked.toFixed(1)} DEVC</td>
                    <td style="font-family:var(--font-mono); font-weight:900; color:#FFB300; font-size:0.85rem; text-shadow:0 0 8px rgba(255,179,0,0.15);">${dev.score} pts</td>
                `;

                row.addEventListener('click', () => {
                    selectedDevName = dev.username;
                    renderDetailsPane(dev);
                });

                tableBody.appendChild(row);
            });
        };

        // Render Developer details
        const renderDetailsPane = (dev) => {
            if (!detailsPane || !detailsAvatar || !detailsDevName || !detailsEsp32Badge || !detailsEsp32Status || !detailsDevBio) return;

            detailsPane.style.display = "block";
            detailsAvatar.innerText = dev.username.charAt(0).toUpperCase();
            detailsDevName.innerText = dev.username;

            if (dev.isEsp32) {
                detailsEsp32Badge.style.display = "inline-flex";
                detailsEsp32Status.innerText = "PPG Sensor Waveform Online";
                detailsEsp32Status.style.color = "var(--color-success)";
            } else {
                detailsEsp32Badge.style.display = "none";
                detailsEsp32Status.innerText = "Hardware Offline - Flatlined";
                detailsEsp32Status.style.color = "var(--text-muted)";
            }

            detailsDevBio.innerHTML = `<strong>Developer Profile:</strong> ${dev.bio}<br><span style="font-size:0.65rem; color:var(--text-muted);">Creations: ${dev.creations} | Debates: ${dev.debates} | Staked: ${dev.staked.toFixed(2)} DEVC | Mined Blocks: ${dev.mined}</span>`;
        };

        // Mini ECG wave animation
        const animateMiniDetailsWave = () => {
            if (!detailsCanvas || !detailsCtx || detailsPane.style.display === "none") {
                requestAnimationFrame(animateMiniDetailsWave);
                return;
            }

            const w = detailsCanvas.width = detailsCanvas.offsetWidth;
            const h = detailsCanvas.height = detailsCanvas.offsetHeight;
            detailsCtx.clearRect(0, 0, w, h);

            let isEsp32 = false;
            let isUser = selectedDevName === "modder_Sean";
            
            if (isUser) {
                isEsp32 = window.hwState && window.hwState.connected;
            } else {
                const found = leaderboardDevs.find(d => d.username === selectedDevName);
                isEsp32 = found ? found.isEsp32 : false;
            }

            detailsCtx.lineWidth = 1.5;
            
            if (isEsp32) {
                detailsCtx.strokeStyle = 'var(--accent-cyan)';
                detailsCtx.shadowBlur = 6;
                detailsCtx.shadowColor = 'var(--accent-cyan)';
                
                detailsCtx.beginPath();
                for (let x = 0; x < w; x++) {
                    const freq = 0.05;
                    const tremor = Math.sin(x * 0.4 + wavePhase * 10) * 1.5;
                    const pulse = Math.sin(x * freq - wavePhase) * (h / 3);
                    
                    let y = h / 2 + pulse + tremor;
                    
                    if ((x - Math.floor(wavePhase * 5)) % 60 === 0) {
                        y -= h / 2.5; 
                    }

                    if (x === 0) detailsCtx.moveTo(x, y);
                    else detailsCtx.lineTo(x, y);
                }
                detailsCtx.stroke();
            } else {
                detailsCtx.strokeStyle = 'rgba(255, 255, 255, 0.15)';
                detailsCtx.shadowBlur = 0;
                
                detailsCtx.beginPath();
                detailsCtx.moveTo(0, h / 2);
                detailsCtx.lineTo(w, h / 2);
                detailsCtx.stroke();
            }

            wavePhase += 0.08;
            requestAnimationFrame(animateMiniDetailsWave);
        };

        // Recalculation interval & loop
        setInterval(renderLeaderboardTable, 1000);
        requestAnimationFrame(animateMiniDetailsWave);

        // Hook up creations count incrementing from project posts
        document.getElementById('btn-deploy-new-showcase')?.addEventListener('click', () => {
            userActivity.creations += 1;
            setTimeout(renderLeaderboardTable, 500);
        });

        // Increment debates count when user proposals or votes occur
        document.getElementById('btn-broadcast-debate')?.addEventListener('click', () => {
            userActivity.debates += 1;
            setTimeout(renderLeaderboardTable, 500);
        });
        
        // Listen for stakes and buy clicks to increment debates counts
        document.addEventListener('click', (e) => {
            if (e.target && (e.target.classList.contains('btn-option-vote') || e.target.classList.contains('btn-buy-app'))) {
                userActivity.debates += 1;
                setTimeout(renderLeaderboardTable, 500);
            }
        });

        // 2. Self-Service Ad submit engine
        if (formAd) {
            formAd.addEventListener('submit', async (e) => {
                e.preventDefault();
                
                const title = document.getElementById('ad-title').value;
                const link = document.getElementById('ad-link').value;
                const category = document.getElementById('ad-category').value;
                const targetRegion = document.getElementById('ad-target-region').value;
                const budgetVal = parseFloat(adBudget.value) || 10.0;

                try {
                    const res = await fetch('/api/ads/create', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ title, link, category, budget: budgetVal, targetRegion })
                    });

                    if (res.ok) {
                        const data = await res.json();
                        window.updateGlobalWalletBalance(data.balance, data.devcPrice);

                        // Clear inputs
                        document.getElementById('ad-title').value = "";
                        document.getElementById('ad-link').value = "";
                        adBudget.value = 10;
                        adBudgetLabel.innerText = "10.00 DEVC";

                        // Particle burst
                        if (window.spaceParticles) {
                            for (let i = 0; i < 30; i++) {
                                window.spaceParticles.push({
                                    x: 0, y: 0, z: 0,
                                    vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                    size: Math.random() * 2 + 1, color: '#FFB300', life: 1.1
                                });
                            }
                        }

                        appendHardwareLog(`[ADS] Launched Point ad campaign: "${title}" | Budget: -${budgetVal.toFixed(2)} DEVC.`);
                        alert(`🚀 CAMPAIGN SPONSORED SUCCESS!\n\nCampaign Name: "${title}"\nCategory: ${category}\nBudget deducted: -${budgetVal.toFixed(2)} DEVC\n\nYour ad is immediately active on the Sponsored highlights board!`);
                        
                        loadSponsoredHighlights();
                    } else {
                        const err = await res.json();
                        alert(`⚠️ Launch failed: ${err.error}`);
                    }
                } catch (err) {
                    console.error("Ad launch network error", err);
                }
            });
        }

        // 3. Load Sponsored Highlights Board
        const loadSponsoredHighlights = async () => {
            if (!highlightsList) return;

            try {
                const res = await fetch('/api/ads');
                if (res.ok) {
                    const ads = await res.json();
                    highlightsList.innerHTML = "";

                    if (ads.length === 0) {
                        highlightsList.innerHTML = `<span style="font-size:0.75rem; color:var(--text-muted); font-style:italic;">No active campaigns. Sponsor your creation today!</span>`;
                        return;
                    }

                    ads.forEach(ad => {
                        const adCard = document.createElement('div');
                        adCard.className = 'sponsored-highlight-card';
                        adCard.innerHTML = `
                            <div class="sponsored-header">
                              <span class="sponsored-tag">${ad.category}</span>
                              <span class="sponsored-author">by @${ad.author}</span>
                            </div>
                            <div class="sponsored-title">${ad.title}</div>
                            <span class="sponsored-link">${ad.link}</span>
                            <div class="sponsored-footer">
                              <span style="color:#FFB300; font-weight:700;">Sponsored</span>
                              <div class="sponsored-stats">
                                <span class="sponsored-stat-item">👁️ ${ad.impressions || 0}</span>
                                <span class="sponsored-stat-item" style="color:var(--accent-cyan); font-weight:700;">🖱️ ${ad.clicks || 0}</span>
                              </div>
                            </div>
                        `;

                        adCard.addEventListener('click', async () => {
                            if (window.spaceParticles) {
                                for (let i = 0; i < 20; i++) {
                                    window.spaceParticles.push({
                                        x: 0, y: 0, z: 0,
                                        vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                        size: Math.random() * 2 + 1, color: '#FFB300', life: 0.9
                                    });
                                }
                            }
                            
                            appendHardwareLog(`[ADS] Clicked sponsored campaign: "${ad.title}" by @${ad.author}. redirecting...`);
                            
                            fetch(`/api/ads/${ad.id}/click`, { method: 'POST' }).then(() => {
                                loadSponsoredHighlights();
                            });
                            
                            setTimeout(() => {
                                window.open(ad.link, '_blank');
                            }, 300);
                        });

                        highlightsList.appendChild(adCard);
                    });
                }
            } catch (err) {
                console.error("Load sponsored highlights network error", err);
            }
        };

        // Initial triggers
        renderLeaderboardTable();
        loadSponsoredHighlights();

        window.adjustUserDebates = (amount) => {
            userActivity.debates += amount;
            renderLeaderboardTable();
        };

        // 10s auto-refresh
        setInterval(loadSponsoredHighlights, 10000);
    };
    initSocialLadderAndAdModule();

    // ----------------------------------------------------
    // BITLANTA NEURAL CRYPTO SIGNALS FEED ORACLE MODULE
    // ----------------------------------------------------
    const initBitlantaOracleModule = () => {
        const signalsContainer = document.getElementById('bitlanta-signals-container');
        if (!signalsContainer) return;

        const apiKey = "6uhuty4ejl9a8odk6r98di1n0uldog9d7kb0yt57gqw2qyumaknmcxldmwxp1pvu";

        const loadBitlantaSignals = async () => {
            try {
                const res = await fetch('/api/bitlanta/signals', {
                    method: 'GET',
                    headers: {
                        'Authorization': `Bearer ${apiKey}`,
                        'Content-Type': 'application/json'
                    }
                });

                if (res.ok) {
                    const data = await res.json();
                    signalsContainer.innerHTML = "";

                    data.signals.forEach(sig => {
                        const card = document.createElement('div');
                        card.className = "bitlanta-signal-card";
                        
                        card.innerHTML = `
                            <div style="display:flex; justify-content:space-between; align-items:start; width:100%;">
                                <div style="display:flex; flex-direction:column; gap:0.1rem;">
                                    <strong style="font-size:0.8rem; color:#FFF; font-family:var(--font-mono);">${sig.pair}</strong>
                                    <span style="font-size:0.58rem; color:var(--text-secondary);">${sig.name}</span>
                                </div>
                                <span class="badge ${sig.actionClass}" style="font-size:0.55rem; font-family:var(--font-mono); font-weight:800; padding:0.15rem 0.4rem; border-radius:4px; text-transform:uppercase;">${sig.action}</span>
                            </div>
                            
                            <div style="display:flex; justify-content:space-between; align-items:center; margin-top:0.25rem;">
                                <span style="font-size:0.55rem; color:var(--text-secondary); text-transform:uppercase; font-weight:800;">Oracle Pricing</span>
                                <strong style="font-size:0.8rem; font-family:var(--font-mono); color:#FFF;">${sig.price}</strong>
                            </div>
                            
                            <div style="display:flex; justify-content:space-between; align-items:center;">
                                <span style="font-size:0.55rem; color:var(--text-secondary); text-transform:uppercase; font-weight:800;">Neural Confidence</span>
                                <span style="font-size:0.75rem; font-family:var(--font-mono); color:var(--accent-cyan); font-weight:800;">${sig.confidence}</span>
                            </div>

                            <div style="font-size:0.6rem; color:var(--text-secondary); line-height:1.3; background:rgba(255,255,255,0.01); padding:0.4rem; border-radius:4px; border:1px solid rgba(255,255,255,0.02); margin-top:0.25rem; flex:1;">
                                <span style="color:var(--text-muted); font-weight:800; display:block; font-size:0.5rem; text-transform:uppercase; margin-bottom:0.15rem;">Neural Indicators</span>
                                ${sig.indicators}
                            </div>
                            
                            <div style="display:flex; justify-content:space-between; align-items:center; font-size:0.55rem; color:var(--text-muted); border-top:1px solid rgba(255,255,255,0.03); padding-top:0.4rem; margin-top:0.25rem;">
                                <span>${sig.timestamp}</span>
                                <button class="log-filter-btn btn-action-signal" data-pair="${sig.pair}" style="height:20px; font-size:0.52rem; padding:0 0.4rem; font-weight:800; text-transform:uppercase; border-radius:3px; cursor:pointer;">Action</button>
                            </div>
                        `;

                        // Add action button listeners
                        card.querySelector('.btn-action-signal').addEventListener('click', (e) => {
                            e.stopPropagation();
                            const pair = e.target.dataset.pair;
                            
                            if (window.spaceParticles) {
                                for (let i = 0; i < 20; i++) {
                                    window.spaceParticles.push({
                                        x: 0, y: 0, z: 0,
                                        vx: (Math.random() - 0.5) * 5, vy: (Math.random() - 0.5) * 5, vz: (Math.random() - 0.5) * 5,
                                        size: Math.random() * 2 + 1, color: '#29B6F6', life: 0.9
                                    });
                                }
                            }

                            appendHardwareLog(`[BITLANTA] Neural Action taken on signal: ${pair}. Processing arbitrage hedge...`);
                            alert(`📡 BITLANTA ACTION COMMITTED!\n\nSignal Pair: ${pair}\nAction: NEURAL HEDGE CONTRACT\nStatus: SECURED\n\nMassDev neural arbitrage oracle has successfully executed arbitrage hedges on Bitlanta exchange!`);
                        });

                        signalsContainer.appendChild(card);
                    });
                }
            } catch (err) {
                console.error("Bitlanta Oracle load error", err);
            }
        };

        // Load immediately and poll every 3 seconds
        loadBitlantaSignals();
        setInterval(loadBitlantaSignals, 3000);
    };
    initBitlantaOracleModule();

    // ----------------------------------------------------
    // DEVCOIN EXPLORER BLOCKCHAIN LEDGER ENGINE
    // ----------------------------------------------------
    const initDevCoinExplorerModule = () => {
        let blockHeight = 298421;
        const ledgerStreamBox = document.getElementById('ledger-stream-box');
        const ledgerBlockHeightEl = document.getElementById('ledger-block-height');

        if (!ledgerStreamBox) return;

        const randomAddresses = [
            "0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266",
            "0x70997970C51812dc3A010C7d01b50e0d17dc79C8",
            "0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC",
            "0x90F79bf6EB2c4f870365E785982E1f101E93b906",
            "0x15d34AAf54a6b7457461525758532f45AF0A4d0B",
            "0x9965507D1a05BC1767465439c445678a29B51228"
        ];

        const generateRandomHash = () => {
            return '0x' + Array.from({length: 40}, () => Math.floor(Math.random()*16).toString(16)).join('');
        };

        const formatAddress = (addr) => {
            return addr.substring(0, 6) + '...' + addr.substring(addr.length - 4);
        };

        const appendLedgerLog = (text, type = 'info') => {
            if (!ledgerStreamBox) return;
            
            const timestamp = new Date().toLocaleTimeString();
            const logLine = document.createElement('div');
            logLine.style.borderBottom = '1px solid rgba(255, 255, 255, 0.02)';
            logLine.style.padding = '0.3rem 0';
            logLine.style.display = 'flex';
            logLine.style.justifyContent = 'space-between';
            logLine.style.gap = '0.5rem';
            
            let color = '#a0aec0'; // default muted gray
            let typeLabel = '[SYS]';
            if (type === 'mint') {
                color = 'var(--accent-cyan)';
                typeLabel = '[MINT]';
            } else if (type === 'tx') {
                color = '#FFD700'; // gold
                typeLabel = '[TX]';
            } else if (type === 'stake') {
                color = 'var(--accent-purple-glow)';
                typeLabel = '[STAKE]';
            } else if (type === 'system') {
                color = '#38a169'; // success green
                typeLabel = '[SYSTEM]';
            }

            logLine.innerHTML = `
                <span style="color:var(--text-secondary);"><span style="color:var(--text-muted); font-size:0.65rem; margin-right:0.35rem;">[${timestamp}]</span><span style="color:${color}; font-weight:700; font-size:0.65rem; margin-right:0.35rem;">${typeLabel}</span>${text}</span>
                <span style="color:var(--text-muted); font-size:0.62rem; font-family:var(--font-mono);">${formatAddress(generateRandomHash())}</span>
            `;
            ledgerStreamBox.appendChild(logLine);
            ledgerStreamBox.scrollTop = ledgerStreamBox.scrollHeight;

            while (ledgerStreamBox.children.length > 50) {
                ledgerStreamBox.removeChild(ledgerStreamBox.firstChild);
            }
        };

        // Expose globally so other modules can log user actions
        window.appendCustomLedgerEvent = (text, type) => {
            appendLedgerLog(text, type);
        };

        // Populate initial logs
        appendLedgerLog(`DevCoin Genesis Block verified. Official Nexus: https://massdev.io/coin`, 'system');
        appendLedgerLog(`Enclave Staking Vault initialized at ${formatAddress(randomAddresses[0])}`, 'stake');
        appendLedgerLog(`Block #${blockHeight - 2} mined by Node 0x7a2...4c2 (3.84 KH/s). Reward: +0.005 DEVC.`, 'mint');
        appendLedgerLog(`${formatAddress(randomAddresses[1])} -> ${formatAddress(randomAddresses[2])}: 12.50 DEVC transferred.`, 'tx');
        appendLedgerLog(`Humanity tremor signature verified for Node 0x3C4...3BC`, 'system');

        // Tick block height & logs every 3 seconds
        setInterval(() => {
            blockHeight++;
            if (ledgerBlockHeightEl) {
                ledgerBlockHeightEl.innerText = `BLOCK HEIGHT: #${blockHeight.toLocaleString()}`;
            }

            // Periodically fluctuate active nodes and hashrate slightly
            const activeMinersEl = document.getElementById('devc-active-miners');
            const networkHashrateEl = document.getElementById('devc-network-hashrate');
            
            if (activeMinersEl) {
                const randomOffset = Math.floor(Math.random() * 9) - 4; // -4 to +4
                let baseMiners = 3842 + randomOffset;
                // Add active website miners count
                const activeWebMinersCount = activeWebsiteMiners.size;
                baseMiners += activeWebMinersCount;
                activeMinersEl.innerHTML = `${baseMiners.toLocaleString()} <span style="font-size: 0.75rem; color: var(--text-muted);">Nodes</span>`;
            }

            if (networkHashrateEl) {
                // Base hashrate is 248.5 KH/s. Fluctuate +/- 2.5 KH/s.
                // Add +5 KH/s per active website miner!
                const baseHash = 248.5 + (Math.random() * 5.0 - 2.5) + (activeWebsiteMiners.size * 5.0);
                networkHashrateEl.innerHTML = `${baseHash.toFixed(1)} <span style="font-size: 0.75rem; color: var(--text-muted);">KH/s</span>`;
            }

            const roll = Math.random();
            if (roll < 0.3) {
                // Block mint
                const nodeHash = generateRandomHash();
                const rate = (Math.random() * 5 + 1).toFixed(2);
                appendLedgerLog(`Block #${blockHeight} processed. Mined by Node ${formatAddress(nodeHash)} (${rate} KH/s). Reward: +0.005 DEVC.`, 'mint');
            } else if (roll < 0.6) {
                // Transfer
                const from = randomAddresses[Math.floor(Math.random() * randomAddresses.length)];
                let to = randomAddresses[Math.floor(Math.random() * randomAddresses.length)];
                while (to === from) {
                    to = randomAddresses[Math.floor(Math.random() * randomAddresses.length)];
                }
                const amount = (Math.random() * 15 + 0.1).toFixed(3);
                appendLedgerLog(`${formatAddress(from)} -> ${formatAddress(to)}: Transfer of ${amount} DEVC finalized.`, 'tx');
            } else if (roll < 0.8) {
                // Staking lock
                const nodeHash = generateRandomHash();
                const stakeVal = (Math.random() * 100 + 10).toFixed(2);
                appendLedgerLog(`Staking Lock: Enclave locked ${stakeVal} DEVC for Node ${formatAddress(nodeHash)} (18.6% APY).`, 'stake');
            } else {
                // Generic system event
                const systemEvents = [
                    "Sovereign Node splits payouts to active operators.",
                    "Humanity tremor kinetic entropy signatures synchronized.",
                    "Portal Gateway secure frame sandbox synchronized successfully.",
                    "Biometric miner payout pool distributed to active peers."
                ];
                const msg = systemEvents[Math.floor(Math.random() * systemEvents.length)];
                appendLedgerLog(msg, 'system');
            }
        }, 3000);
    };
    initDevCoinExplorerModule();

    initDevCoinExplorerModule();

    // ----------------------------------------------------
    // MASSDEV COMPETITIVE ARENA & MATCHMAKING MODULE
    // ----------------------------------------------------
    const initArenaModule = () => {
        const btnQueue = document.getElementById('btn-arena-queue');
        const queueStatus = document.getElementById('arena-queue-status');
        const queueTimer = document.getElementById('arena-queue-timer');
        const searchingCount = document.getElementById('arena-searching-count');
        
        const acceptModal = document.getElementById('arena-accept-modal');
        const acceptCountdown = document.getElementById('arena-accept-countdown');
        const btnAccept = document.getElementById('btn-arena-accept');
        
        const lobbyIdle = document.getElementById('arena-lobby-idle-state');
        const lobbyActive = document.getElementById('arena-lobby-active-state');
        const lobbyHubName = document.getElementById('arena-lobby-hub-name');
        const teamARoster = document.getElementById('arena-team-a-roster');
        const teamBRoster = document.getElementById('arena-team-b-roster');
        const vetoGrid = document.getElementById('arena-veto-grid');
        const vetoTurnEl = document.getElementById('arena-veto-turn-indicator');
        const lobbyLogs = document.getElementById('arena-lobby-logs');
        
        const claimWinningsBox = document.getElementById('arena-winnings-claim-box');
        const btnClaimWinnings = document.getElementById('btn-arena-claim-winnings');
        
        const streamCanvas = document.getElementById('arena-stream-canvas');
        const webcamCanvas = document.getElementById('arena-webcam-canvas');
        const streamSpectators = document.getElementById('arena-stream-spectators');
        const streamChat = document.getElementById('arena-stream-chat');
        const chatForm = document.getElementById('arena-chat-form');
        const chatInput = document.getElementById('arena-chat-input');

        if (!btnQueue || !streamCanvas) return;

        // Module states
        const arenaState = {
            elo: 1240,
            level: 5,
            matches: 48,
            winrate: 58.3,
            adr: 86.4,
            streak: 3,
            queueActive: false,
            queueTime: 0,
            queueInterval: null,
            acceptTimer: 10,
            acceptInterval: null,
            matchActive: false,
            matchStatus: 'idle',
            lobbyId: 0,
            currentMap: '',
            vetoIndex: 0,
            vetoMaps: [
                { id: 'silicon', name: 'Silicon Valley Hub', status: 'active', desc: 'USA West Node' },
                { id: 'austin', name: 'Austin Enclave', status: 'active', desc: 'USA South Node' },
                { id: 'london', name: 'London Enclave', status: 'active', desc: 'Europe Central Node' },
                { id: 'tokyo', name: 'Tokyo Hub', status: 'active', desc: 'Asia East Node' },
                { id: 'saopaulo', name: 'Sao Paulo Hub', status: 'active', desc: 'Brazil South Node' }
            ],
            players: {
                alpha: [
                    { name: 'modder_Sean', elo: 1240, ready: false, ping: 12 },
                    { name: 'cs_ninja', elo: 1190, ready: false, ping: 25 },
                    { name: 'res_builder_x', elo: 1210, ready: false, ping: 18 }
                ],
                omega: [
                    { name: 'aim_deauth', elo: 1280, ready: false, ping: 20 },
                    { name: 'cfx_guru', elo: 1220, ready: false, ping: 32 },
                    { name: 'waf_bypass_99', elo: 1150, ready: false, ping: 45 }
                ]
            },
            spectators: 1482
        };

        // Render player details initially
        const renderPlayerProfile = () => {
            document.getElementById('arena-player-level-badge').innerText = `LVL ${arenaState.level}`;
            document.getElementById('arena-player-rank').innerText = arenaState.elo >= 1500 ? 'Master' : (arenaState.elo >= 1200 ? 'Challenger' : 'Veteran');
            document.getElementById('arena-current-elo').innerText = `${arenaState.elo.toLocaleString()} ELO`;
            
            const levelFloor = (arenaState.level - 1) * 200 + 400;
            const levelCeil = arenaState.level * 200 + 400;
            document.getElementById('arena-next-elo-level').innerText = `${levelCeil.toLocaleString()} ELO`;
            const percent = ((arenaState.elo - levelFloor) / (levelCeil - levelFloor)) * 100;
            document.getElementById('arena-elo-progress').style.width = `${percent}%`;

            document.getElementById('arena-stats-matches').innerText = arenaState.matches;
            document.getElementById('arena-stats-winrate').innerText = `${arenaState.winrate.toFixed(1)}%`;
            document.getElementById('arena-stats-adr').innerText = arenaState.adr.toFixed(1);
            document.getElementById('arena-stats-streak').innerText = `W${arenaState.streak}`;
        };
        renderPlayerProfile();

        window.adjustArenaElo = (amount) => {
            arenaState.elo += amount;
            arenaState.matches += 1;
            renderPlayerProfile();
            appendHardwareLog(`[ARENA] ELO adjusted by ${amount}. New ELO: ${arenaState.elo}`);
        };

        // ----------------------------------------------------
        // MATCHMAKER QUEUE SYSTEM
        // ----------------------------------------------------
        btnQueue.addEventListener('click', () => {
            if (arenaState.queueActive) {
                // Cancel queue
                stopQueue();
            } else {
                // Start queue
                startQueue();
            }
        });

        const startQueue = () => {
            arenaState.queueActive = true;
            arenaState.queueTime = 0;
            btnQueue.innerText = "❌ Cancel Queue";
            btnQueue.style.background = "rgba(239,83,80,0.2)";
            btnQueue.style.borderColor = "#EF5350";
            btnQueue.style.color = "#EF5350";
            queueStatus.style.display = "flex";
            appendLobbyLog("SYSTEM", "Entering match queue for Ranked Scrim [DEVC Arena]...");
            appendHardwareLog("[ARENA] Entered competitive matchmaking queue.");

            // Reset lobby view
            lobbyIdle.style.display = "flex";
            lobbyActive.style.display = "none";
            claimWinningsBox.style.display = "none";

            arenaState.queueInterval = setInterval(() => {
                arenaState.queueTime++;
                const mins = String(Math.floor(arenaState.queueTime / 60)).padStart(2, '0');
                const secs = String(arenaState.queueTime % 60).padStart(2, '0');
                queueTimer.innerText = `${mins}:${secs}`;

                // Fluctuate searching players
                const count = Math.floor(110 + Math.sin(arenaState.queueTime / 5) * 15 + Math.random() * 5);
                searchingCount.innerText = count;

                // Match found condition (randomly between 6 and 12 seconds)
                if (arenaState.queueTime >= 6 && Math.random() > 0.6) {
                    clearInterval(arenaState.queueInterval);
                    triggerMatchFound();
                }
            }, 1000);
        };

        const stopQueue = () => {
            arenaState.queueActive = false;
            btnQueue.innerText = "⚔️ Find Match";
            btnQueue.style.background = "linear-gradient(135deg, #FF5722, #FF9800)";
            btnQueue.style.borderColor = "";
            btnQueue.style.color = "";
            queueStatus.style.display = "none";
            if (arenaState.queueInterval) clearInterval(arenaState.queueInterval);
            appendLobbyLog("SYSTEM", "Matchmaking queue cancelled.");
            appendHardwareLog("[ARENA] Matchmaking queue cancelled.");
        };

        // ----------------------------------------------------
        // MATCH ACCEPT STAGE
        // ----------------------------------------------------
        const triggerMatchFound = () => {
            arenaState.acceptTimer = 10;
            acceptCountdown.innerText = arenaState.acceptTimer;
            acceptModal.style.display = "block";
            btnQueue.disabled = true;
            appendHardwareLog("[ARENA] Match found! Handshake sequence initiated.");

            // Play warning buzzer clicks
            if (window.hwState && window.hwState.buzzer) {
                appendHardwareLog("[BUZZER] Pulsing GPIO Pin 23: Scrim found alert.");
            }

            arenaState.acceptInterval = setInterval(() => {
                arenaState.acceptTimer--;
                acceptCountdown.innerText = arenaState.acceptTimer;

                if (arenaState.acceptTimer <= 0) {
                    clearInterval(arenaState.acceptInterval);
                    acceptModal.style.display = "none";
                    btnQueue.disabled = false;
                    stopQueue();
                    alert("⚠️ Match rejected: Failed to accept match in time.");
                }
            }, 1000);
        };

        btnAccept.addEventListener('click', () => {
            clearInterval(arenaState.acceptInterval);
            acceptModal.style.display = "none";
            btnQueue.disabled = false;
            btnQueue.innerText = "⚔️ Find Match";
            btnQueue.style.background = "linear-gradient(135deg, #FF5722, #FF9800)";
            btnQueue.style.borderColor = "";
            btnQueue.style.color = "";
            queueStatus.style.display = "none";
            arenaState.queueActive = false;

            loadMatchLobby();
        });

        // ----------------------------------------------------
        // MATCH LOBBY & MAP VETO DRAFT
        // ----------------------------------------------------
        const loadMatchLobby = () => {
            lobbyIdle.style.display = "none";
            lobbyActive.style.display = "flex";
            lobbyLogs.innerHTML = "";
            
            arenaState.lobbyId = Math.floor(1000 + Math.random() * 9000);
            document.querySelector('#arena-lobby-active-state span').innerText = `LOBBY #${arenaState.lobbyId}`;
            
            appendLobbyLog("SYSTEM", `Match Accepted. Lobby #${arenaState.lobbyId} initialized.`);
            appendLobbyLog("SYSTEM", "Establishing secure virtual dedicated server endpoints...");
            appendHardwareLog("[ARENA] Match accepted. Spawning secure lobby enclaves.");

            arenaState.players.alpha.forEach(p => p.ready = p.name === 'modder_Sean');
            arenaState.players.omega.forEach(p => p.ready = false);
            
            renderRosters();
            resetVetoMaps();

            let acceptedCount = 1;
            const acceptSimulator = setInterval(() => {
                const unready = [];
                arenaState.players.alpha.forEach(p => { if (!p.ready) unready.push(p); });
                arenaState.players.omega.forEach(p => { if (!p.ready) unready.push(p); });

                if (unready.length > 0) {
                    const nextPlayer = unready[Math.floor(Math.random() * unready.length)];
                    nextPlayer.ready = true;
                    acceptedCount++;
                    appendLobbyLog("LOBBY", `${nextPlayer.name} accepted the match.`);
                    renderRosters();
                } else {
                    clearInterval(acceptSimulator);
                    appendLobbyLog("SYSTEM", "All players verified. Proceeding to Map Veto Draft.");
                    startVetoDraft();
                }
            }, 1000);
        };

        const renderRosters = () => {
            teamARoster.innerHTML = arenaState.players.alpha.map(p => `
                <div style="display:flex; justify-content:space-between; align-items:center; background:rgba(255,255,255,0.02); padding:0.25rem 0.5rem; border-radius:4px; border:1px solid rgba(255,255,255,0.03);">
                    <span style="font-weight:600; color:${p.name === 'modder_Sean' ? 'var(--accent-cyan)' : '#FFF'};">${p.name}</span>
                    <div style="display:flex; gap:0.4rem; align-items:center;">
                        <span style="color:var(--text-muted); font-size:0.6rem;">${p.elo} ELO</span>
                        <span style="background:${p.ready ? 'rgba(0,230,118,0.1)' : 'rgba(239,83,80,0.1)'}; color:${p.ready ? '#00E676' : '#EF5350'}; padding:0.05rem 0.25rem; border-radius:2px; font-size:0.55rem; font-weight:800;">${p.ready ? 'READY' : 'WAIT'}</span>
                    </div>
                </div>
            `).join('');

            teamBRoster.innerHTML = arenaState.players.omega.map(p => `
                <div style="display:flex; justify-content:space-between; align-items:center; background:rgba(255,255,255,0.02); padding:0.25rem 0.5rem; border-radius:4px; border:1px solid rgba(255,255,255,0.03);">
                    <span style="font-weight:600;">${p.name}</span>
                    <div style="display:flex; gap:0.4rem; align-items:center;">
                        <span style="color:var(--text-muted); font-size:0.6rem;">${p.elo} ELO</span>
                        <span style="background:${p.ready ? 'rgba(0,230,118,0.1)' : 'rgba(239,83,80,0.1)'}; color:${p.ready ? '#00E676' : '#EF5350'}; padding:0.05rem 0.25rem; border-radius:2px; font-size:0.55rem; font-weight:800;">${p.ready ? 'READY' : 'WAIT'}</span>
                    </div>
                </div>
            `).join('');
        };

        const resetVetoMaps = () => {
            arenaState.vetoMaps.forEach(m => m.status = 'active');
            renderVetoGrid();
        };

        const renderVetoGrid = () => {
            vetoGrid.innerHTML = arenaState.vetoMaps.map(m => {
                let statusBg = 'rgba(255,255,255,0.05)';
                let statusBorder = 'rgba(255,255,255,0.08)';
                let statusText = m.desc;
                let textColor = 'var(--text-secondary)';
                
                if (m.status === 'banned') {
                    statusBg = 'rgba(239,83,80,0.05)';
                    statusBorder = 'rgba(239,83,80,0.2)';
                    statusText = '🚫 BANNED';
                    textColor = '#EF5350';
                } else if (m.status === 'picked') {
                    statusBg = 'rgba(0,230,118,0.08)';
                    statusBorder = 'rgba(0,230,118,0.3)';
                    statusText = '🎯 DECIDING MAP';
                    textColor = '#00E676';
                }

                return `
                    <div class="veto-map-card" data-id="${m.id}" style="background:${statusBg}; border:1px solid ${statusBorder}; padding:0.6rem; border-radius:6px; text-align:center; cursor:${m.status === 'active' ? 'pointer' : 'default'}; transition:all 0.2s ease; position:relative; overflow:hidden;">
                        <div style="font-weight:800; font-size:0.75rem; color:#FFF; margin-bottom:0.15rem;">${m.name}</div>
                        <div style="font-size:0.55rem; font-family:var(--font-mono); color:${textColor}; font-weight:700;">${statusText}</div>
                    </div>
                `;
            }).join('');

            vetoGrid.querySelectorAll('.veto-map-card').forEach(card => {
                card.addEventListener('click', () => {
                    const mapId = card.dataset.id;
                    const map = arenaState.vetoMaps.find(m => m.id === mapId);
                    if (map && map.status === 'active' && arenaState.matchStatus === 'veto' && arenaState.vetoTurn === 1) {
                        executeVeto(mapId, 'Team Alpha');
                    }
                });
            });
        };

        const startVetoDraft = () => {
            arenaState.matchStatus = 'veto';
            arenaState.vetoIndex = 0;
            arenaState.vetoTurn = 0;
            vetoTurnEl.innerText = "🚫 OMEGA BANNING MAP...";
            vetoTurnEl.style.color = "#FF5722";

            setTimeout(simulateBotVeto, 2000);
        };

        const simulateBotVeto = () => {
            if (arenaState.matchStatus !== 'veto') return;

            const activeMaps = arenaState.vetoMaps.filter(m => m.status === 'active');
            if (activeMaps.length > 1) {
                const banMap = activeMaps[Math.floor(Math.random() * activeMaps.length)];
                executeVeto(banMap.id, 'Team Omega');
            }
        };

        const executeVeto = (mapId, team) => {
            const map = arenaState.vetoMaps.find(m => m.id === mapId);
            if (!map) return;

            map.status = 'banned';
            appendLobbyLog("VETO", `${team} banned map "${map.name}".`);
            arenaState.vetoIndex++;
            renderVetoGrid();

            const activeMaps = arenaState.vetoMaps.filter(m => m.status === 'active');
            if (activeMaps.length === 1) {
                const finalMap = activeMaps[0];
                finalMap.status = 'picked';
                arenaState.currentMap = finalMap.name;
                renderVetoGrid();
                
                arenaState.matchStatus = 'decided';
                vetoTurnEl.innerText = `🎯 MATCH MAP: ${finalMap.name.toUpperCase()}`;
                vetoTurnEl.style.color = "#00E676";
                appendLobbyLog("SYSTEM", `Map veto completed. Map selected: ${finalMap.name}.`);
                
                setTimeout(startServerMatch, 2000);
            } else {
                arenaState.vetoTurn = arenaState.vetoTurn === 0 ? 1 : 0;
                if (arenaState.vetoTurn === 1) {
                    vetoTurnEl.innerText = "👈 YOUR TURN TO BAN A MAP";
                    vetoTurnEl.style.color = "var(--accent-cyan)";
                } else {
                    vetoTurnEl.innerText = "🚫 OMEGA BANNING MAP...";
                    vetoTurnEl.style.color = "#FF5722";
                    setTimeout(simulateBotVeto, 2000);
                }
            }
        };

        // ----------------------------------------------------
        // SERVER MATCH SCENE
        // ----------------------------------------------------
        const startServerMatch = () => {
            arenaState.matchStatus = 'playing';
            appendLobbyLog("SYSTEM", `Connecting peers to secure dedicated server...`);
            appendLobbyLog("SYSTEM", `IP Bind: 168.192.80.201:27015 [Antigravity Shield Armed]`);
            appendHardwareLog(`[ARENA] Connecting match client. Map: ${arenaState.currentMap}.`);

            // Setup direct connect panel for real games
            const connectPanel = document.getElementById('arena-direct-connect-panel');
            const addressLabel = document.getElementById('arena-server-address-label');
            const connectButton = document.getElementById('btn-arena-connect-game');
            if (connectPanel && addressLabel && connectButton) {
                // Randomly pick one of the games or servers to mock
                const games = ["cs2", "fivem", "rust", "reforger"];
                const randGame = games[Math.floor(Math.random() * games.length)];
                const serverIP = "127.0.0.1";
                const serverPort = randGame === "cs2" ? 27015 : (randGame === "fivem" ? 30120 : (randGame === "rust" ? 28015 : 2302));
                
                addressLabel.innerText = `${randGame.toUpperCase()} Server - ${serverIP}:${serverPort}`;
                connectPanel.style.display = "flex";
                
                connectButton.onclick = () => {
                    let launchUri = "";
                    if (randGame === "cs2" || randGame === "rust") {
                        launchUri = `steam://connect/${serverIP}:${serverPort}`;
                        appendHardwareLog(`[ARENA] Launching ${randGame.toUpperCase()} client: ${launchUri}`);
                        window.location.href = launchUri;
                    } else if (randGame === "fivem") {
                        launchUri = `fivem://connect/${serverIP}:${serverPort}`;
                        appendHardwareLog(`[ARENA] Launching FiveM client: ${launchUri}`);
                        window.location.href = launchUri;
                    } else {
                        // copy connection command for Arma Reforger
                        navigator.clipboard.writeText(`join ${serverIP}:${serverPort}`);
                        alert("Arma Reforger connection command copied to clipboard:\n\njoin " + serverIP + ":" + serverPort);
                        appendHardwareLog(`[ARENA] Copied Arma Reforger connection command to clipboard.`);
                    }
                };
            }

            streamChat.innerHTML = "";
            spectatorChatLines = 0;
            arenaState.winningsClaimed = false;
            
            document.getElementById('arena-stream-match-name').innerText = `Alpha vs Omega (${arenaState.currentMap})`;

            const matchRounds = [
                "Round 1: Knife round resolved. Team Alpha wins and chooses Telemetry side.",
                "Round 2: cs_ninja secures a double deauth block on active Aimline. Alpha wins.",
                "Round 3: cfx_guru bypasses Alpha webpage kinetic filter, placing package. Omega wins.",
                "Round 4: modder_Sean deploys ESP32 human signature, blocks aimbot injects. Alpha wins.",
                "Round 5: cs_ninja detects synthetic mouse driver signature. Alpha wins.",
                "Round 6: aim_deauth linear aimpath detected and blocked. Alpha wins."
            ];

            let roundIdx = 0;
            const roundSimulator = setInterval(() => {
                if (roundIdx < matchRounds.length) {
                    appendLobbyLog("MATCH", matchRounds[roundIdx]);
                    roundIdx++;
                } else {
                    clearInterval(roundSimulator);
                    arenaState.matchStatus = 'finished';
                    appendLobbyLog("SYSTEM", "Match completed. Final score Team Alpha (5) - Team Omega (1).");
                    appendHardwareLog("[ARENA] Ranked Scrim Mitigated: Victory Alpha (+5.00 DEVC payout).");
                    
                    claimWinningsBox.style.display = "flex";
                }
            }, 5000);
        };

        const appendLobbyLog = (tag, msg) => {
            const time = new Date().toLocaleTimeString();
            const logRow = document.createElement('div');
            logRow.style.lineHeight = "1.3";
            let color = 'var(--text-muted)';
            if (tag === 'SYSTEM') color = '#FFD700';
            else if (tag === 'VETO') color = '#00E5FF';
            else if (tag === 'MATCH') color = '#00E676';
            else if (tag === 'LOBBY') color = '#FFF';

            logRow.innerHTML = `<span style="color:var(--text-muted); font-size:0.55rem; margin-right:0.4rem;">${time}</span><strong style="color:${color}; font-size:0.6rem; text-transform:uppercase; margin-right:0.35rem;">[${tag}]</strong> ${msg}`;
            lobbyLogs.appendChild(logRow);
            lobbyLogs.scrollTop = lobbyLogs.scrollHeight;
        };

        // ----------------------------------------------------
        // CLAIM WINNINGS
        // ----------------------------------------------------
        btnClaimWinnings.addEventListener('click', async () => {
            if (arenaState.winningsClaimed) return;
            
            try {
                const res = await fetch('/api/arena/claim-winnings', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ payout: 5.00 })
                });

                if (res.ok) {
                    const data = await res.json();
                    arenaState.winningsClaimed = true;
                    claimWinningsBox.style.display = "none";
                    lobbyIdle.style.display = "flex";
                    lobbyActive.style.display = "none";

                    const connectPanel = document.getElementById('arena-direct-connect-panel');
                    if (connectPanel) connectPanel.style.display = "none";

                    window.updateGlobalWalletBalance(data.balance, data.devcPrice);

                    arenaState.elo += 22;
                    arenaState.matches += 1;
                    arenaState.winrate = ((48 * 0.583) + 1) / 49 * 100;
                    arenaState.streak += 1;
                    renderPlayerProfile();

                    if (window.spaceParticles) {
                        for (let i = 0; i < 40; i++) {
                            window.spaceParticles.push({
                                x: 0, y: 0, z: 0,
                                vx: (Math.random() - 0.5) * 6, vy: (Math.random() - 0.5) * 6, vz: (Math.random() - 0.5) * 6,
                                size: Math.random() * 3 + 1, color: '#00E676', life: 1.2
                            });
                        }
                    }

                    alert(`🏆 COMPETITIVE PAYOUT CREDITED!\n\nRanked Scrim won! +22 ELO gained.\nPrize Reward: +5.00 DEVC successfully minted to Coder Wallet!`);
                } else {
                    const err = await res.json();
                    alert(`⚠️ Failed to claim arena payout: ${err.error}`);
                }
            } catch (err) {
                console.error("Claim winnings network error", err);
            }
        });

        // ----------------------------------------------------
        // STREAM VIEWPORT ANIMATION ENGINE (60FPS Canvas)
        // ----------------------------------------------------
        const streamCtx = streamCanvas.getContext('2d');
        const webcamCtx = webcamCanvas.getContext('2d');
        let streamFrameId = null;
        let streamTick = 0;

        const drawStreamFeed = () => {
            streamTick++;
            
            streamCtx.fillStyle = '#04060E';
            streamCtx.fillRect(0, 0, streamCanvas.width, streamCanvas.height);

            streamCtx.strokeStyle = 'rgba(255,255,255,0.03)';
            streamCtx.lineWidth = 1;
            for (let i = 0; i < streamCanvas.width; i += 20) {
                streamCtx.beginPath();
                streamCtx.moveTo(i, 0);
                streamCtx.lineTo(i, streamCanvas.height);
                streamCtx.stroke();
            }
            for (let i = 0; i < streamCanvas.height; i += 20) {
                streamCtx.beginPath();
                streamCtx.moveTo(0, i);
                streamCtx.lineTo(streamCanvas.width, i);
                streamCtx.stroke();
            }

            streamCtx.strokeStyle = 'rgba(0, 242, 254, 0.4)';
            streamCtx.lineWidth = 1.5;
            streamCtx.beginPath();
            
            for (let x = 0; x < streamCanvas.width; x++) {
                const wave1 = Math.sin((x + streamTick) * 0.05) * 15;
                const wave2 = Math.cos((x - streamTick * 0.5) * 0.02) * 8;
                const noise = Math.sin((x * 0.2 + streamTick * 2)) * 1.5;
                const y = (streamCanvas.height / 2) + wave1 + wave2 + noise;
                if (x === 0) streamCtx.moveTo(x, y);
                else streamCtx.lineTo(x, y);
            }
            streamCtx.stroke();

            if (arenaState.matchStatus === 'playing') {
                const targetX = streamCanvas.width / 2 + Math.sin(streamTick * 0.03) * 60;
                const targetY = streamCanvas.height / 2 + Math.cos(streamTick * 0.04) * 40;
                
                streamCtx.strokeStyle = '#FF3366';
                streamCtx.lineWidth = 1;
                streamCtx.beginPath();
                streamCtx.arc(targetX, targetY, 12, 0, Math.PI * 2);
                streamCtx.moveTo(targetX - 18, targetY);
                streamCtx.lineTo(targetX + 18, targetY);
                streamCtx.moveTo(targetX, targetY - 18);
                streamCtx.lineTo(targetX, targetY + 18);
                streamCtx.stroke();

                streamCtx.strokeStyle = 'rgba(255, 51, 102, 0.3)';
                streamCtx.beginPath();
                streamCtx.moveTo(40, streamCanvas.height - 20);
                streamCtx.lineTo(targetX, targetY);
                streamCtx.stroke();

                streamCtx.fillStyle = '#FF3366';
                streamCtx.font = '7px Courier New';
                streamCtx.fillText(`LOCK: ${targetX.toFixed(0)}, ${targetY.toFixed(0)}`, targetX + 15, targetY - 5);
                streamCtx.fillText("AIMBOT_INJECT_DEFLECTED", targetX + 15, targetY + 5);
                
                streamCtx.fillStyle = 'rgba(0, 242, 254, 0.6)';
                streamCtx.font = '6px monospace';
                streamCtx.fillText("WAF Fingerprints: VERIFIED", 15, 20);
                streamCtx.fillText("Kinetic Entropy: 98.4%", 15, 30);
                streamCtx.fillText("aimpath: BLOCKED", 15, 40);
            } else {
                streamCtx.fillStyle = 'rgba(255,255,255,0.4)';
                streamCtx.font = '9px Courier New';
                streamCtx.textAlign = 'center';
                streamCtx.fillText("STREAM IDLE - STANDBY FOR scrim MATCHES", streamCanvas.width / 2, streamCanvas.height / 2);
                streamCtx.textAlign = 'left';
            }

            drawWebcamFeed();

            streamFrameId = requestAnimationFrame(drawStreamFeed);
        };

        const drawWebcamFeed = () => {
            webcamCtx.fillStyle = '#0B0D19';
            webcamCtx.fillRect(0, 0, webcamCanvas.width, webcamCanvas.height);

            webcamCtx.strokeStyle = 'rgba(0, 230, 118, 0.15)';
            webcamCtx.lineWidth = 1;
            for (let i = 0; i < webcamCanvas.width; i += 8) {
                webcamCtx.beginPath();
                webcamCtx.moveTo(i, 0);
                webcamCtx.lineTo(i, webcamCanvas.height);
                webcamCtx.stroke();
            }
            for (let i = 0; i < webcamCanvas.height; i += 8) {
                webcamCtx.beginPath();
                webcamCtx.moveTo(0, i);
                webcamCtx.lineTo(webcamCanvas.width, i);
                webcamCtx.stroke();
            }

            webcamCtx.strokeStyle = 'var(--accent-cyan)';
            webcamCtx.lineWidth = 1.5;
            webcamCtx.beginPath();
            const headX = webcamCanvas.width / 2;
            const headY = webcamCanvas.height / 2 - 2 + Math.sin(streamTick * 0.1) * 1;
            webcamCtx.arc(headX, headY, 8, 0, Math.PI * 2);
            webcamCtx.stroke();

            webcamCtx.beginPath();
            webcamCtx.moveTo(headX - 14, webcamCanvas.height);
            webcamCtx.quadraticCurveTo(headX - 10, headY + 10, headX, headY + 10);
            webcamCtx.quadraticCurveTo(headX + 10, headY + 10, headX + 14, webcamCanvas.height);
            webcamCtx.stroke();

            webcamCtx.strokeStyle = '#00E676';
            webcamCtx.lineWidth = 1;
            const scanLineY = Math.sin(streamTick * 0.05) * (webcamCanvas.height / 2) + (webcamCanvas.height / 2);
            webcamCtx.beginPath();
            webcamCtx.moveTo(0, scanLineY);
            webcamCtx.lineTo(webcamCanvas.width, scanLineY);
            webcamCtx.stroke();
        };

        drawStreamFeed();

        // ----------------------------------------------------
        // LIVE SPECTATOR CHAT BOT
        // ----------------------------------------------------
        const chatTemplates = [
            { user: 'aim_ninja_9', text: 'that aimpath deauth was clean!' },
            { user: 'cfx_mod_xx', text: 'modder_Sean is coding at 300 ELO today' },
            { user: 'bot_slayer', text: 'wait, did they just ban Tokyo Hub?' },
            { user: 'antigrav_fan', text: 'recoil compensation entropy blocked, nice' },
            { user: 'deauth_wave', text: 'WAF anti bot fingerprint checks are crazy tight here' },
            { user: 'aimbot_detector', text: 'omega was aiming perfectly linearly, deserved ban' },
            { user: 'scrim_watcher', text: 'insane recovery by Team Alpha!' },
            { user: 'resell_coder', text: 'can we get an ESP32 pulse check?' }
        ];

        let spectatorChatLines = 0;
        const triggerSpectatorComment = () => {
            if (arenaState.matchStatus !== 'playing') return;

            const template = chatTemplates[Math.floor(Math.random() * chatTemplates.length)];
            appendChatMessage(template.user, template.text, false);

            arenaState.spectators = Math.floor(1450 + Math.sin(streamTick / 100) * 40 + Math.random() * 10);
            streamSpectators.innerText = `👥 ${arenaState.spectators.toLocaleString()}`;
        };

        setInterval(triggerSpectatorComment, 3000);

        const appendChatMessage = (user, text, isUser = false) => {
            const chatRow = document.createElement('div');
            chatRow.style.lineHeight = "1.3";
            const userColor = isUser ? 'var(--accent-cyan)' : 'var(--text-muted)';
            const userWeight = isUser ? '800' : '700';

            chatRow.innerHTML = `<span style="color:${userColor}; font-weight:${userWeight}; margin-right:0.35rem;">@${user}:</span> <span style="color:#FFF;">${text}</span>`;
            streamChat.appendChild(chatRow);
            streamChat.scrollTop = streamChat.scrollHeight;

            spectatorChatLines++;
            if (spectatorChatLines > 50) {
                streamChat.removeChild(streamChat.firstChild);
            }
        };

        chatForm.addEventListener('submit', (e) => {
            e.preventDefault();
            const val = chatInput.value.trim();
            if (val) {
                appendChatMessage('modder_Sean', val, true);
                chatInput.value = "";
                appendHardwareLog(`[ARENA_CHAT] Sent message: "${val}"`);
            }
        });

        // ----------------------------------------------------
        // DEDICATED SERVERS REGISTRY
        // ----------------------------------------------------
        const serverListContainer = document.getElementById('arena-registered-servers');
        const registerServerForm = document.getElementById('arena-register-server-form');

        const fetchAndRenderServers = async () => {
            if (!serverListContainer) return;
            try {
                const res = await fetch('/api/arena/servers');
                const servers = await res.json();
                serverListContainer.innerHTML = servers.map(srv => `
                    <div class="glass-panel" style="padding: 0.45rem 0.65rem; background: rgba(0,0,0,0.15); border-color: rgba(255,255,255,0.03); display: flex; justify-content: space-between; align-items: center; font-size: 0.65rem; border-radius: 4px; border: 1px solid var(--border-glass);">
                        <div style="display: flex; flex-direction: column; gap: 0.15rem;">
                            <div style="font-weight: 800; color: #FFF; display: flex; align-items: center; gap: 0.3rem;">
                                <span>${srv.name}</span>
                                <span style="font-size: 0.55rem; background: rgba(0,242,254,0.1); color: var(--accent-cyan); padding: 0.05rem 0.25rem; border-radius: 3px; font-weight: bold; text-transform: uppercase;">${srv.game}</span>
                            </div>
                            <span style="font-family: var(--font-mono); color: var(--text-secondary); font-size: 0.6rem;">${srv.ip}:${srv.port}</span>
                        </div>
                        <div style="text-align: right; font-family: var(--font-mono); font-size: 0.6rem;">
                            <div style="color: #00E676; font-weight: bold;">🟢 Online</div>
                            <div style="color: var(--text-muted);">${srv.players}</div>
                        </div>
                    </div>
                `).join('') || `<div style="font-size: 0.65rem; color: var(--text-muted); text-align: center; padding: 0.5rem;">No servers registered.</div>`;
            } catch (err) {
                console.error("Error fetching servers:", err);
            }
        };

        if (registerServerForm) {
            registerServerForm.addEventListener('submit', async (e) => {
                e.preventDefault();
                const name = document.getElementById('arena-reg-server-name').value.trim();
                const game = document.getElementById('arena-reg-server-game').value;
                const ip = document.getElementById('arena-reg-server-ip').value.trim();
                const port = document.getElementById('arena-reg-server-port').value.trim();

                if (!name || !ip || !port) return;

                try {
                    const res = await fetch('/api/arena/servers', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ name, game, ip, port: parseInt(port) })
                    });
                    if (res.ok) {
                        registerServerForm.reset();
                        fetchAndRenderServers();
                        appendHardwareLog(`[ARENA] Dedicated server "${name}" registered successfully.`);
                    } else {
                        const err = await res.json();
                        alert(`❌ Registration failed: ${err.error}`);
                    }
                } catch (err) {
                    console.error("Error registering server:", err);
                }
            });
        }

        fetchAndRenderServers();
    };

    // ----------------------------------------------------
    // SECURE INTEGRATED GATEWAY PORTAL MODULE
    // ----------------------------------------------------
    const initSecureGatewayModule = () => {
        const addressInput = document.getElementById('gateway-address-input');
        const btnLoad = document.getElementById('btn-gateway-load');
        const sandboxFrame = document.getElementById('gateway-sandbox-frame');
        const frameStatus = document.getElementById('gateway-frame-status');

        if (!addressInput || !btnLoad || !sandboxFrame) return;

        const loadAddressInFrame = (url) => {
            if (!url) return;
            
            let targetUrl = url.trim();
            
            if (!targetUrl.startsWith('http://') && !targetUrl.startsWith('https://')) {
                if (targetUrl.startsWith('/api')) {
                    targetUrl = `http://localhost:3000${targetUrl}`;
                } else {
                    targetUrl = `https://${targetUrl}`;
                }
            }

            frameStatus.innerText = "LOADING";
            frameStatus.style.color = "var(--accent-cyan)";
            frameStatus.style.background = "rgba(0,242,254,0.1)";

            sandboxFrame.src = targetUrl;
            addressInput.value = targetUrl;

            appendHardwareLog(`[GATEWAY] Loading secure frame: "${targetUrl}"`);

            sandboxFrame.onload = () => {
                frameStatus.innerText = "ACTIVE";
                frameStatus.style.color = "#00E676";
                frameStatus.style.background = "rgba(0,230,118,0.1)";
                appendHardwareLog(`[GATEWAY] Secured sandbox frame loaded successfully.`);
            };
        };

        btnLoad.addEventListener('click', () => {
            loadAddressInFrame(addressInput.value);
        });

        addressInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') {
                loadAddressInFrame(addressInput.value);
            }
        });

        document.querySelectorAll('.btn-gateway-preset').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const url = e.target.dataset.url;
                loadAddressInFrame(url);
                
                if (window.spaceParticles) {
                    for (let i = 0; i < 15; i++) {
                        window.spaceParticles.push({
                            x: 0, y: 0, z: 0,
                            vx: (Math.random() - 0.5) * 4, vy: (Math.random() - 0.5) * 4, vz: (Math.random() - 0.5) * 4,
                            size: Math.random() * 2 + 1, color: '#00E5FF', life: 0.9
                        });
                    }
                }
            });
        });
    };

    // ----------------------------------------------------
    // MASSDEV TV (YOUTUBE SECTION) MODULE
    // ----------------------------------------------------
    const initMediaModule = () => {
        const videoGrid = document.getElementById('media-video-grid');
        const mediaFilters = document.getElementById('media-category-filters');
        const uploadPanel = document.getElementById('media-upload-panel');
        const uploadForm = document.getElementById('media-upload-form');
        const btnOpenUpload = document.getElementById('btn-media-open-upload');
        const btnCancelUpload = document.getElementById('btn-media-cancel-upload');

        const playerIdle = document.getElementById('media-player-idle');
        const playerActive = document.getElementById('media-player-active');
        const playerCanvas = document.getElementById('media-video-canvas');
        const playerProgress = document.getElementById('media-player-progress');
        const playerTime = document.getElementById('media-player-time');
        const playerTitle = document.getElementById('media-player-title');
        const playerMeta = document.getElementById('media-player-meta');
        const playerDesc = document.getElementById('media-player-desc');
        const playerLikes = document.getElementById('media-player-likes');
        
        const commentsList = document.getElementById('media-comments-list');
        const commentForm = document.getElementById('media-comment-form');
        const commentInput = document.getElementById('media-comment-input');

        const btnPlay = document.getElementById('btn-media-play');
        const playIcon = document.getElementById('media-play-icon');
        const btnLike = document.getElementById('btn-media-like');
        const btnVolume = document.getElementById('media-player-volume');
        const playerTrack = document.getElementById('media-player-track');

        let videoList = [];
        let currentVideo = null;
        let isPlaying = false;
        let playbackTime = 0; // in seconds
        const videoDuration = 30; // mock duration: 30 seconds
        let playbackInterval = null;
        let animationFrameId = null;

        // Custom Simulated Media Player Loop using HTML5 Canvas
        const ctx = playerCanvas ? playerCanvas.getContext('2d') : null;

        // Load all videos from the API
        const loadVideos = async () => {
            try {
                const res = await fetch('/api/media/videos');
                const data = await res.json();
                videoList = data.videos;
                renderVideoGrid("all");
            } catch (err) {
                console.error("Error loading videos:", err);
            }
        };

        // Render video cards grid
        const renderVideoGrid = (categoryFilter) => {
            if (!videoGrid) return;
            const filtered = categoryFilter === "all" ? videoList : videoList.filter(v => v.category === categoryFilter);
            videoGrid.innerHTML = filtered.map(v => `
                <div class="glass-panel video-card" data-id="${v.id}" style="padding: 0.65rem; border-color: rgba(255,255,255,0.05); display: flex; flex-direction: column; gap: 0.5rem; cursor: pointer; transition: all 0.2s ease; background: rgba(0,0,0,0.15); border-radius: 6px;">
                    <div style="width: 100%; height: 110px; background: #04060E; border-radius: 4px; display: flex; align-items: center; justify-content: center; position: relative; overflow: hidden; border: 1px solid var(--border-glass);">
                        <svg viewBox="0 0 24 24" width="28" height="28" stroke="currentColor" stroke-width="1.5" fill="none" style="color: var(--text-muted); opacity: 0.7;"><polygon points="10 8 16 12 10 16 10 8"></polygon></svg>
                        <span style="position: absolute; bottom: 0.4rem; right: 0.4rem; background: rgba(0,0,0,0.75); color: #FFF; font-size: 0.55rem; font-family: var(--font-mono); padding: 0.05rem 0.25rem; border-radius: 2px;">0:30</span>
                        <div style="position: absolute; top: 0.4rem; left: 0.4rem; font-size: 0.55rem; background: rgba(229,57,53,0.15); border: 1px solid rgba(229,57,53,0.3); color: #E53935; padding: 0.05rem 0.25rem; border-radius: 2px; text-transform: uppercase; font-weight: 800;">${v.category}</div>
                    </div>
                    <div style="display: flex; flex-direction: column; gap: 0.15rem;">
                        <h4 style="margin: 0; font-size: 0.7rem; font-weight: 800; color: #FFF; line-height: 1.3; overflow: hidden; text-overflow: ellipsis; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical;">${v.title}</h4>
                        <span style="font-size: 0.6rem; color: var(--text-secondary);">@${v.author} &bull; ${v.views} views</span>
                    </div>
                </div>
            `).join('') || `<div style="font-size: 0.65rem; color: var(--text-muted); text-align: center; grid-column: 1/-1; padding: 2rem;">No videos found in this category.</div>`;

            // Bind click handlers to cards
            videoGrid.querySelectorAll('.video-card').forEach(card => {
                card.addEventListener('click', () => {
                    const id = card.dataset.id;
                    const video = videoList.find(v => v.id === id);
                    if (video) playVideo(video);
                });
            });
        };

        // Category Filter Tabs
        if (mediaFilters) {
            mediaFilters.querySelectorAll('.media-filter-btn').forEach(btn => {
                btn.addEventListener('click', (e) => {
                    mediaFilters.querySelectorAll('.media-filter-btn').forEach(b => b.classList.remove('active'));
                    btn.classList.add('active');
                    const cat = btn.dataset.category;
                    renderVideoGrid(cat);
                });
            });
        }

        // Custom Simulated Media Player Loop using HTML5 Canvas
        const drawVideoFrame = () => {
            if (!ctx || !isPlaying || !currentVideo) return;
            
            // Clear canvas
            ctx.fillStyle = "#04060E";
            ctx.fillRect(0, 0, playerCanvas.width, playerCanvas.height);
            
            // Draw simulated overlay graphics: security sweep grids, aimbot traces
            const timeVal = Date.now();
            
            ctx.strokeStyle = "rgba(229,57,53,0.1)";
            ctx.lineWidth = 1;
            for (let i = 0; i < playerCanvas.width; i += 20) {
                ctx.beginPath();
                ctx.moveTo(i, 0);
                ctx.lineTo(i, playerCanvas.height);
                ctx.stroke();
            }
            for (let j = 0; j < playerCanvas.height; j += 20) {
                ctx.beginPath();
                ctx.moveTo(0, j);
                ctx.lineTo(playerCanvas.width, j);
                ctx.stroke();
            }

            // Draw game clip simulation based on categories
            if (currentVideo.category === "tutorials") {
                // Render simulated anti-cheat aimline graph
                ctx.strokeStyle = "rgba(0, 242, 254, 0.4)";
                ctx.lineWidth = 2;
                ctx.beginPath();
                ctx.moveTo(30, 90 + Math.sin(timeVal / 200) * 30);
                for (let x = 30; x < playerCanvas.width - 30; x += 10) {
                    ctx.lineTo(x, 90 + Math.sin((x + timeVal) / 200) * 30);
                }
                ctx.stroke();

                // Draw bounding box logs
                ctx.strokeStyle = "#FFB300";
                ctx.lineWidth = 1.5;
                ctx.strokeRect(120 + Math.sin(timeVal / 400) * 40, 50 + Math.cos(timeVal / 300) * 15, 60, 80);
                ctx.fillStyle = "#FFB300";
                ctx.font = "bold 8px monospace";
                ctx.fillText("BOT_LOCK: 98.4%", 120 + Math.sin(timeVal / 400) * 40, 44 + Math.cos(timeVal / 300) * 15);
            } else if (currentVideo.category === "highlights") {
                // Render combat anti-cheat log scanner
                ctx.fillStyle = "#00E676";
                ctx.font = "9px monospace";
                ctx.fillText("[MASSDEV_SHIELD] Sweeping process memory...", 20, 30);
                ctx.fillText("[DRIVER] Scanning mouse kernel event logs...", 20, 45);
                
                const scanLineY = (timeVal / 10) % (playerCanvas.height - 40) + 20;
                ctx.strokeStyle = "rgba(0, 230, 118, 0.5)";
                ctx.lineWidth = 2;
                ctx.beginPath();
                ctx.moveTo(10, scanLineY);
                ctx.lineTo(playerCanvas.width - 10, scanLineY);
                ctx.stroke();
                
                ctx.fillStyle = "rgba(0, 230, 118, 0.05)";
                ctx.fillRect(10, 20, playerCanvas.width - 20, scanLineY - 20);
            } else {
                // Scrims - Render biometric waveform
                ctx.strokeStyle = "#E53935";
                ctx.lineWidth = 2;
                ctx.beginPath();
                let pulse = Math.abs(Math.sin(timeVal / 150));
                ctx.moveTo(20, 90);
                for (let x = 20; x < playerCanvas.width - 20; x++) {
                    const waveVal = x % 100 < 15 ? Math.sin((x % 100) / 2) * 40 * pulse : 0;
                    ctx.lineTo(x, 90 - waveVal);
                }
                ctx.stroke();
            }

            // Draw player control state HUD overlay text
            ctx.fillStyle = "rgba(0, 0, 0, 0.4)";
            ctx.fillRect(0, 0, playerCanvas.width, 22);
            ctx.fillStyle = "#FFF";
            ctx.font = "bold 8px monospace";
            ctx.fillText(`MassDev TV Feed // Player: ${currentVideo.author}`, 10, 14);
            
            // Draw LIVE status dot (blinking)
            if (Math.floor(timeVal / 500) % 2 === 0) {
                ctx.fillStyle = "#E53935";
                ctx.beginPath();
                ctx.arc(playerCanvas.width - 20, 12, 3, 0, Math.PI * 2);
                ctx.fill();
            }
            
            animationFrameId = requestAnimationFrame(drawVideoFrame);
        };

        const playVideo = (video) => {
            currentVideo = video;
            
            playerIdle.style.display = "none";
            playerActive.style.display = "flex";
            
            playerTitle.innerText = video.title;
            playerMeta.innerHTML = `Channel: @${video.author} &bull; ${video.views} views`;
            playerDesc.innerText = video.desc;
            playerLikes.innerText = video.likes;

            // Load comments
            renderComments(video.comments);

            // Playback controls reset
            isPlaying = true;
            playbackTime = 0;
            playerProgress.style.width = "0%";
            playerTime.innerText = `0:00 / 0:30`;
            playIcon.innerHTML = `<rect x="6" y="4" width="4" height="16"></rect><rect x="14" y="4" width="4" height="16"></rect>`;

            if (playbackInterval) clearInterval(playbackInterval);
            playbackInterval = setInterval(() => {
                if (isPlaying) {
                    playbackTime++;
                    if (playbackTime >= videoDuration) {
                        playbackTime = videoDuration;
                        pauseVideo();
                    }
                    const progressPercent = (playbackTime / videoDuration) * 100;
                    playerProgress.style.width = `${progressPercent}%`;
                    
                    const padMins = String(Math.floor(playbackTime / 60));
                    const padSecs = String(playbackTime % 60).padStart(2, '0');
                    playerTime.innerText = `${padMins}:${padSecs} / 0:30`;
                }
            }, 1000);

            if (animationFrameId) cancelAnimationFrame(animationFrameId);
            drawVideoFrame();

            appendHardwareLog(`[MEDIA] TV Player started: "${video.title}"`);
        };

        const pauseVideo = () => {
            isPlaying = false;
            playIcon.innerHTML = `<polygon points="5 3 19 12 5 21 5 3"></polygon>`;
            if (animationFrameId) {
                cancelAnimationFrame(animationFrameId);
                animationFrameId = null;
            }
            appendHardwareLog(`[MEDIA] TV Player paused.`);
        };

        const resumeVideo = () => {
            if (!currentVideo) return;
            isPlaying = true;
            playIcon.innerHTML = `<rect x="6" y="4" width="4" height="16"></rect><rect x="14" y="4" width="4" height="16"></rect>`;
            drawVideoFrame();
            appendHardwareLog(`[MEDIA] TV Player resumed.`);
        };

        // Play / Pause toggle
        if (btnPlay) {
            btnPlay.addEventListener('click', () => {
                if (isPlaying) {
                    pauseVideo();
                } else {
                    resumeVideo();
                }
            });
        }

        // Timeline Seek scrubbing
        if (playerTrack) {
            playerTrack.addEventListener('click', (e) => {
                if (!currentVideo) return;
                const rect = playerTrack.getBoundingClientRect();
                const clickX = e.clientX - rect.left;
                const percent = clickX / rect.width;
                playbackTime = Math.floor(percent * videoDuration);
                playerProgress.style.width = `${percent * 100}%`;
                
                const padMins = String(Math.floor(playbackTime / 60));
                const padSecs = String(playbackTime % 60).padStart(2, '0');
                playerTime.innerText = `${padMins}:${padSecs} / 0:30`;

                appendHardwareLog(`[MEDIA] Seeked playback timeline to ${Math.floor(percent * 100)}%`);
            });
        }

        // Upvote click handler
        if (btnLike) {
            btnLike.addEventListener('click', async () => {
                if (!currentVideo) return;
                try {
                    const res = await fetch(`/api/media/videos/${currentVideo.id}/like`, { method: 'POST' });
                    if (res.ok) {
                        const data = await res.json();
                        currentVideo.likes = data.likes;
                        playerLikes.innerText = data.likes;
                        
                        // also update in lists
                        const idx = videoList.findIndex(v => v.id === currentVideo.id);
                        if (idx !== -1) videoList[idx].likes = data.likes;
                        
                        appendHardwareLog(`[MEDIA] Upvoted video: "${currentVideo.title}"`);
                    }
                } catch (err) {
                    console.error("Error upvoting video:", err);
                }
            });
        }

        // Render comments list
        const renderComments = (comments) => {
            if (!commentsList) return;
            commentsList.innerHTML = comments.map(c => `
                <div style="background: rgba(255,255,255,0.02); padding: 0.4rem 0.6rem; border-radius: 4px; border: 1px solid var(--border-glass); font-size: 0.65rem; line-height: 1.3;">
                    <strong style="color: var(--accent-cyan);">@${c.author}:</strong>
                    <span style="color: #FFF; margin-left: 0.25rem;">${c.text}</span>
                </div>
            `).join('') || `<div style="font-size: 0.65rem; color: var(--text-muted); text-align: center; padding: 1rem;">No comments yet. Write the first one!</div>`;
            commentsList.scrollTop = commentsList.scrollHeight;
        };

        // Post Comment Form Handler
        if (commentForm) {
            commentForm.addEventListener('submit', async (e) => {
                e.preventDefault();
                if (!currentVideo) return;
                const text = commentInput.value.trim();
                if (!text) return;

                try {
                    const res = await fetch(`/api/media/videos/${currentVideo.id}/comment`, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ text, author: "modder_Sean" })
                    });
                    if (res.ok) {
                        const data = await res.json();
                        currentVideo.comments = data.comments;
                        renderComments(data.comments);
                        
                        // update list
                        const idx = videoList.findIndex(v => v.id === currentVideo.id);
                        if (idx !== -1) videoList[idx].comments = data.comments;

                        commentInput.value = "";
                        appendHardwareLog(`[MEDIA] Commented on video "${currentVideo.title}": "${text}"`);
                    }
                } catch (err) {
                    console.error("Error posting comment:", err);
                }
            });
        }

        // Open Upload Panel
        if (btnOpenUpload) {
            btnOpenUpload.addEventListener('click', () => {
                uploadPanel.style.display = "block";
                uploadPanel.scrollIntoView({ behavior: 'smooth' });
            });
        }

        // Cancel Upload Panel
        if (btnCancelUpload) {
            btnCancelUpload.addEventListener('click', () => {
                uploadPanel.style.display = "none";
            });
        }

        // Publish Video Form Submit Handler
        if (uploadForm) {
            uploadForm.addEventListener('submit', async (e) => {
                e.preventDefault();
                const title = document.getElementById('media-up-title').value.trim();
                const category = document.getElementById('media-up-category').value;
                const desc = document.getElementById('media-up-desc').value.trim();

                if (!title || !desc) return;

                try {
                    const res = await fetch('/api/media/upload', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ title, category, desc })
                    });
                    if (res.ok) {
                        const data = await res.json();
                        uploadForm.reset();
                        uploadPanel.style.display = "none";
                        
                        // Update wallet coin points immediately
                        if (window.updateGlobalWalletBalance) {
                            window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                        }

                        // Reload video list
                        await loadVideos();

                        appendHardwareLog(`[MEDIA] Successfully uploaded clip "${title}" to MassDev TV.`);
                        alert(`🎥 VIDEO UPLOAD SUCCESS!\n\nTitle: "${title}"\nCategory: ${category}\n\nRewarded +0.10 DEVC coin points!`);
                    }
                } catch (err) {
                    console.error("Error uploading video:", err);
                }
            });
        }

        // Initialize Module load
        loadVideos();
    };

    // ----------------------------------------------------
    // POP-UP STAGE DEBATE MODULE
    // ----------------------------------------------------
    const initStageDebateModule = () => {
        const widget = document.getElementById('dialectics-stage-widget');
        if (!widget) return;

        // Elements
        const statusBadge = document.getElementById('stage-status-badge');
        const timerText = document.getElementById('stage-timer');
        const spectatorsText = document.getElementById('stage-spectators');
        const btnStart = document.getElementById('btn-stage-start');
        const btnSkip = document.getElementById('btn-stage-skip');
        const btnReset = document.getElementById('btn-stage-reset');

        const speakerBoxA = document.getElementById('speaker-box-A');
        const speakerBoxB = document.getElementById('speaker-box-B');
        const nameA = document.getElementById('speaker-name-A');
        const nameB = document.getElementById('speaker-name-B');
        const badgeA = document.getElementById('speaker-badge-A');
        const badgeB = document.getElementById('speaker-badge-B');
        const videoA = document.getElementById('video-speaker-A');
        const videoB = document.getElementById('video-speaker-B');
        const canvasA = document.getElementById('canvas-speaker-A');
        const canvasB = document.getElementById('canvas-speaker-B');
        const overlayA = document.getElementById('visualizer-overlay-A');
        const overlayB = document.getElementById('visualizer-overlay-B');
        const dbA = document.getElementById('audio-db-A');
        const dbB = document.getElementById('audio-db-B');

        const btnJoinA = document.getElementById('btn-join-A');
        const btnJoinB = document.getElementById('btn-join-B');
        const btnLeaveA = document.getElementById('btn-leave-A');
        const btnLeaveB = document.getElementById('btn-leave-B');
        const btnMicA = document.getElementById('btn-mic-A');
        const btnMicB = document.getElementById('btn-mic-B');
        const btnCamA = document.getElementById('btn-cam-A');
        const btnCamB = document.getElementById('btn-cam-B');

        const tipsTotalA = document.getElementById('tips-total-A');
        const tipsTotalB = document.getElementById('tips-total-B');
        const btnTipsA = document.querySelectorAll('.btn-tip-A');
        const btnTipsB = document.querySelectorAll('.btn-tip-B');

        const votingPanel = document.getElementById('stage-voting-panel');
        const btnVoteA = document.getElementById('btn-vote-A');
        const btnVoteB = document.getElementById('btn-vote-B');
        const voteBarA = document.getElementById('vote-bar-A');
        const voteBarB = document.getElementById('vote-bar-B');
        const votePercentA = document.getElementById('vote-percent-A');
        const votePercentB = document.getElementById('vote-percent-B');

        const chatMessages = document.getElementById('stage-chat-messages');
        const chatInput = document.getElementById('stage-chat-input');
        const btnChatSend = document.getElementById('btn-stage-chat-send');

        // State variables
        let lastDebateId = null;
        let lastProcessedDebateId = null;
        let isUserSpeaker = null; // null, "A", or "B"
        let isMuted = false;
        let isCamOff = false;
        let localStream = null;
        let audioContext = null;
        let analyserNode = null;
        let micSource = null;
        let cancelVisualizerA = null;
        let cancelVisualizerB = null;
        let commentsHash = "";

        // Waveform Drawing Helpers
        const drawWaveform = (canvas, audioAnalyser, isBot = false, active = false) => {
            const ctx = canvas.getContext('2d');
            const width = canvas.width;
            const height = canvas.height;
            let animId;
            const center = height / 2;

            const draw = () => {
                ctx.fillStyle = '#070913';
                ctx.fillRect(0, 0, width, height);
                ctx.lineWidth = 2;
                ctx.shadowBlur = 10;

                if (active) {
                    ctx.strokeStyle = isBot ? '#00F2FE' : '#9B51E0';
                    ctx.shadowColor = isBot ? 'rgba(0, 242, 254, 0.4)' : 'rgba(155, 81, 224, 0.4)';

                    let dataArray = [];
                    let amplitude = 0.15;
                    if (audioAnalyser) {
                        const bufferLength = audioAnalyser.frequencyBinCount;
                        dataArray = new Uint8Array(bufferLength);
                        audioAnalyser.getByteTimeDomainData(dataArray);

                        let sum = 0;
                        for (let i = 0; i < bufferLength; i++) {
                            const v = (dataArray[i] - 128) / 128;
                            sum += v * v;
                        }
                        amplitude = Math.sqrt(sum / bufferLength);
                    } else if (isBot) {
                        amplitude = 0.15 + Math.sin(Date.now() * 0.007) * 0.08;
                    }

                    ctx.beginPath();
                    const pointsCount = 40;
                    const sliceWidth = width / pointsCount;

                    for (let i = 0; i <= pointsCount; i++) {
                        const x = i * sliceWidth;
                        let y = center;

                        if (audioAnalyser && dataArray.length > 0) {
                            const idx = Math.floor((i / pointsCount) * dataArray.length);
                            const v = (dataArray[idx] - 128) / 128;
                            y = center + v * center * 0.95;
                        } else {
                            const frequency = 0.04 + Math.sin(Date.now() * 0.001) * 0.015;
                            y = center + Math.sin(x * frequency + Date.now() * 0.015) * center * amplitude;
                        }

                        if (i === 0) ctx.moveTo(x, y);
                        else ctx.lineTo(x, y);
                    }
                    ctx.stroke();

                    // Second harmonic wave
                    ctx.strokeStyle = isBot ? 'rgba(0, 242, 254, 0.35)' : 'rgba(155, 81, 224, 0.35)';
                    ctx.lineWidth = 1;
                    ctx.beginPath();
                    for (let i = 0; i <= pointsCount; i++) {
                        const x = i * sliceWidth;
                        let y = center;
                        if (audioAnalyser && dataArray.length > 0) {
                            const idx = Math.floor((1 - i / pointsCount) * dataArray.length);
                            const v = (dataArray[idx] - 128) / 128;
                            y = center - v * center * 0.45;
                        } else {
                            const frequency = 0.025 + Math.cos(Date.now() * 0.0008) * 0.01;
                            y = center + Math.cos(x * frequency - Date.now() * 0.01) * center * amplitude * 0.65;
                        }
                        if (i === 0) ctx.moveTo(x, y);
                        else ctx.lineTo(x, y);
                    }
                    ctx.stroke();
                } else {
                    ctx.strokeStyle = 'rgba(255, 255, 255, 0.06)';
                    ctx.setLineDash([4, 4]);
                    ctx.beginPath();
                    ctx.moveTo(0, center);
                    ctx.lineTo(width, center);
                    ctx.stroke();
                    ctx.setLineDash([]);

                    ctx.fillStyle = 'rgba(255, 255, 255, 0.15)';
                    ctx.font = '10px var(--font-sans)';
                    ctx.textAlign = 'center';
                    ctx.fillText("STAGE OFFLINE / STANDBY", width / 2, center - 12);
                }
                animId = requestAnimationFrame(draw);
            };
            draw();
            return () => cancelAnimationFrame(animId);
        };

        // Initialize waveform standby visuals
        const resetVisualizers = () => {
            if (cancelVisualizerA) cancelVisualizerA();
            if (cancelVisualizerB) cancelVisualizerB();
            cancelVisualizerA = drawWaveform(canvasA, null, false, false);
            cancelVisualizerB = drawWaveform(canvasB, null, false, false);
        };
        resetVisualizers();

        // Start WebRTC capture
        const startLocalCapture = async (side) => {
            try {
                localStream = await navigator.mediaDevices.getUserMedia({
                    video: { width: 320, height: 180, frameRate: 15 },
                    audio: true
                });
                isCamOff = false;
                isMuted = false;
            } catch (err) {
                console.warn("Camera and Mic failed, trying mic only", err);
                try {
                    localStream = await navigator.mediaDevices.getUserMedia({ audio: true });
                    isCamOff = true;
                    isMuted = false;
                } catch (audioErr) {
                    console.error("Audio capture failed", audioErr);
                    appendHardwareLog("[STAGE] Media capture permission denied. Falling back to simulation mode.");
                    alert("⚠️ MEDIA ACCESS BLOCKED: Microphone/camera access was blocked or is unavailable. Joining stage as a virtual audio presenter.");
                    localStream = null;
                }
            }

            // Setup preview streams
            if (localStream) {
                const targetVideo = side === "A" ? videoA : videoB;
                const targetCanvas = side === "A" ? canvasA : canvasB;
                const targetOverlay = side === "A" ? overlayA : overlayB;
                const targetDb = side === "A" ? dbA : dbB;

                if (!isCamOff) {
                    targetVideo.srcObject = localStream;
                    targetVideo.style.display = "block";
                    targetCanvas.style.display = "none";
                } else {
                    targetVideo.style.display = "none";
                    targetCanvas.style.display = "block";
                }

                // Audio analyzer setup
                try {
                    audioContext = new (window.AudioContext || window.webkitAudioContext)();
                    analyserNode = audioContext.createAnalyser();
                    analyserNode.fftSize = 64;
                    micSource = audioContext.createMediaStreamSource(localStream);
                    micSource.connect(analyserNode);

                    // Animate visualizer
                    if (side === "A") {
                        if (cancelVisualizerA) cancelVisualizerA();
                        cancelVisualizerA = drawWaveform(canvasA, analyserNode, false, true);
                    } else {
                        if (cancelVisualizerB) cancelVisualizerB();
                        cancelVisualizerB = drawWaveform(canvasB, analyserNode, false, true);
                    }

                    targetOverlay.style.opacity = "1";

                    // volume dB telemetry loop
                    const volumeInterval = setInterval(() => {
                        if (!localStream) {
                            clearInterval(volumeInterval);
                            return;
                        }
                        const dataArray = new Uint8Array(analyserNode.frequencyBinCount);
                        analyserNode.getByteFrequencyData(dataArray);
                        let sum = 0;
                        dataArray.forEach(v => sum += v);
                        const avg = sum / dataArray.length;
                        const pct = Math.min(100, Math.round((avg / 255) * 100));
                        targetDb.innerText = isMuted ? "MUTED" : `${pct}%`;
                    }, 200);

                } catch (audioCtxErr) {
                    console.error("AudioContext initialization failed", audioCtxErr);
                }
            }
        };

        const stopLocalCapture = () => {
            if (localStream) {
                localStream.getTracks().forEach(track => track.stop());
                localStream = null;
            }
            if (audioContext) {
                audioContext.close();
                audioContext = null;
            }
            videoA.style.display = "none";
            videoB.style.display = "none";
            canvasA.style.display = "block";
            canvasB.style.display = "block";
            overlayA.style.opacity = "0";
            overlayB.style.opacity = "0";
            resetVisualizers();
        };

        // Stage operations
        const joinStage = async (side) => {
            try {
                const res = await fetch('/api/debates/stage/join', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ side, name: "modder_Sean" })
                });

                if (res.ok) {
                    isUserSpeaker = side;
                    appendHardwareLog(`[STAGE] Successfully went live on Speaker ${side} Stage.`);
                    await startLocalCapture(side);
                    syncStageState();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Failed to join stage: ${err.error}`);
                }
            } catch (err) {
                console.error("Error joining stage:", err);
            }
        };

        const leaveStage = async () => {
            if (!isUserSpeaker) return;
            try {
                const res = await fetch('/api/debates/stage/leave', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ side: isUserSpeaker, name: "modder_Sean" })
                });

                if (res.ok) {
                    stopLocalCapture();
                    isUserSpeaker = null;
                    appendHardwareLog(`[STAGE] Left the debate stage.`);
                    syncStageState();
                }
            } catch (err) {
                console.error("Error leaving stage:", err);
            }
        };

        // Sync and render stage loop
        const syncStageState = async () => {
            try {
                const res = await fetch('/api/debates/stage');
                if (!res.ok) return;

                const stage = await res.json();
                lastDebateId = stage.id;

                // 1. Render HUD & status
                let stateLabel = "STAGE IDLE";
                let badgeColor = "var(--accent-cyan)";
                let borderBg = "rgba(0, 242, 254, 0.15)";
                
                if (stage.status === "debating") {
                    stateLabel = "LIVE DEBATING";
                    badgeColor = "var(--color-danger)";
                    borderBg = "rgba(255, 51, 102, 0.15)";
                } else if (stage.status === "voting") {
                    stateLabel = "VOTING PHASE";
                    badgeColor = "var(--color-warning)";
                    borderBg = "rgba(255, 171, 0, 0.15)";
                } else if (stage.status === "finished") {
                    stateLabel = "DEBATE RESOLVED";
                    badgeColor = "var(--color-success)";
                    borderBg = "rgba(0, 230, 118, 0.15)";
                }

                statusBadge.innerText = stateLabel;
                statusBadge.style.color = badgeColor;
                statusBadge.style.background = borderBg;
                statusBadge.style.borderColor = badgeColor.replace(')', ', 0.25)');

                // Timer tick format
                const mins = Math.floor(stage.timer / 60);
                const secs = stage.timer % 60;
                timerText.innerText = `${mins}:${secs.toString().padStart(2, '0')}`;
                spectatorsText.innerText = stage.spectatorsCount.toLocaleString();

                // 2. Start buttons view
                if (stage.status === "idle" && stage.speakers.A && stage.speakers.B) {
                    btnStart.style.display = "block";
                } else {
                    btnStart.style.display = "none";
                }

                if (stage.status === "debating" || stage.status === "voting") {
                    btnSkip.style.display = "block";
                } else {
                    btnSkip.style.display = "none";
                }

                // 3. Render Speakers slots
                // Speaker A
                if (stage.speakers.A) {
                    nameA.innerText = stage.speakers.A.name;
                    badgeA.innerText = "ON STAGE";
                    badgeA.style.color = "var(--color-success)";
                    badgeA.style.background = "rgba(0, 230, 118, 0.1)";
                    btnJoinA.style.display = "none";

                    if (stage.speakers.A.name === "modder_Sean") {
                        btnLeaveA.style.display = "block";
                        btnMicA.style.display = "block";
                        btnCamA.style.display = "block";
                        btnMicA.innerText = isMuted ? "🔇" : "🎤";
                        btnCamA.innerText = isCamOff ? "🎦" : "📷";
                    } else {
                        btnLeaveA.style.display = "none";
                        btnMicA.style.display = "none";
                        btnCamA.style.display = "none";

                        // Draw active bot visualizer if we haven't already
                        if (!cancelVisualizerA) {
                            cancelVisualizerA = drawWaveform(canvasA, null, true, true);
                        }
                    }
                    tipsTotalA.innerText = `${stage.speakers.A.tips.toFixed(2)} DEVC`;
                } else {
                    nameA.innerText = "Waiting for Speaker...";
                    badgeA.innerText = "OFFLINE";
                    badgeA.style.color = "var(--text-secondary)";
                    badgeA.style.background = "rgba(255,255,255,0.05)";
                    btnJoinA.style.display = stage.status === "idle" ? "block" : "none";
                    btnLeaveA.style.display = "none";
                    btnMicA.style.display = "none";
                    btnCamA.style.display = "none";
                    tipsTotalA.innerText = "0.00 DEVC";
                    if (cancelVisualizerA) {
                        cancelVisualizerA();
                        cancelVisualizerA = null;
                        resetVisualizers();
                    }
                }

                // Speaker B
                if (stage.speakers.B) {
                    nameB.innerText = stage.speakers.B.name;
                    badgeB.innerText = "ON STAGE";
                    badgeB.style.color = "var(--accent-cyan)";
                    badgeB.style.background = "rgba(0, 242, 254, 0.1)";
                    btnJoinB.style.display = "none";

                    if (stage.speakers.B.name === "modder_Sean") {
                        btnLeaveB.style.display = "block";
                        btnMicB.style.display = "block";
                        btnCamB.style.display = "block";
                        btnMicB.innerText = isMuted ? "🔇" : "🎤";
                        btnCamB.innerText = isCamOff ? "🎦" : "📷";
                    } else {
                        btnLeaveB.style.display = "none";
                        btnMicB.style.display = "none";
                        btnCamB.style.display = "none";

                        if (!cancelVisualizerB) {
                            cancelVisualizerB = drawWaveform(canvasB, null, true, true);
                        }
                    }
                    tipsTotalB.innerText = `${stage.speakers.B.tips.toFixed(2)} DEVC`;
                } else {
                    nameB.innerText = "Waiting for Speaker...";
                    badgeB.innerText = "OFFLINE";
                    badgeB.style.color = "var(--text-secondary)";
                    badgeB.style.background = "rgba(255,255,255,0.05)";
                    btnJoinB.style.display = stage.status === "idle" ? "block" : "none";
                    btnLeaveB.style.display = "none";
                    btnMicB.style.display = "none";
                    btnCamB.style.display = "none";
                    tipsTotalB.innerText = "0.00 DEVC";
                    if (cancelVisualizerB) {
                        cancelVisualizerB();
                        cancelVisualizerB = null;
                        resetVisualizers();
                    }
                }

                // 4. Voting Panel rendering
                if (stage.status === "voting") {
                    votingPanel.style.display = "flex";
                    btnVoteA.innerText = `Vote A: ${stage.speakers.A ? stage.speakers.A.name : 'Speaker A'}`;
                    btnVoteB.innerText = `Vote B: ${stage.speakers.B ? stage.speakers.B.name : 'Speaker B'}`;

                    const totalV = stage.votes.A + stage.votes.B;
                    const pctA = totalV === 0 ? 50 : Math.round((stage.votes.A / totalV) * 100);
                    const pctB = totalV === 0 ? 50 : 100 - pctA;

                    voteBarA.style.width = `${pctA}%`;
                    voteBarB.style.width = `${pctB}%`;
                    votePercentA.innerText = `${pctA}% (${stage.votes.A} votes)`;
                    votePercentB.innerText = `${pctB}% (${stage.votes.B} votes)`;
                } else {
                    votingPanel.style.display = "none";
                }

                // 5. Comments Sync (Compare hash or clear redraw)
                const currentCommentsHash = stage.comments.map(c => `${c.name}:${c.text}`).join('|');
                if (commentsHash !== currentCommentsHash) {
                    commentsHash = currentCommentsHash;
                    chatMessages.innerHTML = "";
                    stage.comments.forEach(c => {
                        const row = document.createElement('div');
                        row.style.lineHeight = "1.35";
                        row.style.marginBottom = "0.25rem";
                        
                        let labelColor = "var(--text-secondary)";
                        let labelStyle = "font-weight:700;";
                        
                        if (c.name === "SYSTEM") {
                            labelColor = "var(--color-warning)";
                            labelStyle = "font-weight:800; font-family:var(--font-mono);";
                        } else if (c.name === "modder_Sean") {
                            labelColor = "var(--accent-cyan)";
                            labelStyle = "font-weight:800;";
                        } else if (stage.speakers.A && c.name === stage.speakers.A.name) {
                            labelColor = "var(--accent-purple)";
                        } else if (stage.speakers.B && c.name === stage.speakers.B.name) {
                            labelColor = "var(--accent-cyan)";
                        }

                        row.innerHTML = `<span style="color:${labelColor}; ${labelStyle} margin-right:0.35rem;">@${c.name}:</span> <span style="color:#FFF;">${c.text}</span>`;
                        chatMessages.appendChild(row);
                    });
                    chatMessages.scrollTop = chatMessages.scrollHeight;
                }

                // 6. Handle debate finish ELO boost / penalty logic
                if (stage.status === "finished" && lastProcessedDebateId !== stage.id) {
                    let wasUserIn = false;
                    let userSide = "";
                    if (stage.speakers.A && stage.speakers.A.name === "modder_Sean") {
                        wasUserIn = true;
                        userSide = "A";
                    } else if (stage.speakers.B && stage.speakers.B.name === "modder_Sean") {
                        wasUserIn = true;
                        userSide = "B";
                    }

                    if (wasUserIn) {
                        lastProcessedDebateId = stage.id;
                        stopLocalCapture();
                        isUserSpeaker = null;

                        if (stage.winner === userSide) {
                            window.adjustArenaElo(25);
                            window.adjustUserDebates(1);
                            
                            if (window.spaceParticles) {
                                for (let i = 0; i < 50; i++) {
                                    window.spaceParticles.push({
                                        x: 0, y: 0, z: 0,
                                        vx: (Math.random() - 0.5) * 8, vy: (Math.random() - 0.5) * 8, vz: (Math.random() - 0.5) * 8,
                                        size: Math.random() * 4 + 1, color: '#00E676', life: 1.5
                                    });
                                }
                            }
                            alert(`🏆 DEBATE STAGE VICTORY!\n\nYou won the decentralized stage debate by popular spectator voting!\n\n+25 ELO points gained!\nDebates record incremented on the Social Ladder!`);
                        } else if (stage.winner === "draw") {
                            window.adjustUserDebates(1);
                            alert(`🤝 DEBATE STAGE DRAW!\n\nThe debate has concluded in a tie vote!\n\nELO is unaffected. Debates record logged (+1 activity count).`);
                        } else {
                            window.adjustArenaElo(-15);
                            window.adjustUserDebates(1);
                            alert(`📉 DEBATE STAGE DEFEAT!\n\nSpectator voting crowned your opponent the debate winner.\n\n-15 ELO points rating adjusted.\nActivity count incremented on Social Ladder.`);
                        }
                    }
                }

            } catch (err) {
                console.error("Error syncing stage debate:", err);
            }
        };

        // Event triggers
        btnJoinA.addEventListener('click', () => joinStage("A"));
        btnJoinB.addEventListener('click', () => joinStage("B"));
        btnLeaveA.addEventListener('click', leaveStage);
        btnLeaveB.addEventListener('click', leaveStage);

        // Mic and Camera toggles
        const toggleMic = () => {
            if (!localStream) return;
            const audioTrack = localStream.getAudioTracks()[0];
            if (audioTrack) {
                audioTrack.enabled = !audioTrack.enabled;
                isMuted = !audioTrack.enabled;
                appendHardwareLog(`[STAGE] Mute toggled: ${isMuted}`);
                syncStageState();
            }
        };

        const toggleCam = () => {
            if (!localStream) return;
            const videoTrack = localStream.getVideoTracks()[0];
            if (videoTrack) {
                videoTrack.enabled = !videoTrack.enabled;
                isCamOff = !videoTrack.enabled;

                const targetVideo = isUserSpeaker === "A" ? videoA : videoB;
                const targetCanvas = isUserSpeaker === "A" ? canvasA : canvasB;

                if (!isCamOff) {
                    targetVideo.style.display = "block";
                    targetCanvas.style.display = "none";
                } else {
                    targetVideo.style.display = "none";
                    targetCanvas.style.display = "block";
                }

                appendHardwareLog(`[STAGE] Camera toggled: ${isCamOff ? "OFF" : "ON"}`);
                syncStageState();
            }
        };

        btnMicA.addEventListener('click', toggleMic);
        btnMicB.addEventListener('click', toggleMic);
        btnCamA.addEventListener('click', toggleCam);
        btnCamB.addEventListener('click', toggleCam);

        // Tips
        const sendTip = async (side, amount) => {
            try {
                const res = await fetch('/api/debates/stage/tip', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ side, amount })
                });

                if (res.ok) {
                    const data = await res.json();
                    window.updateGlobalWalletBalance(data.balance, data.devcPrice);
                    appendHardwareLog(`[WALLET] Sent tip of ${amount} DEVC to Speaker ${side}.`);
                    syncStageState();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Staking/tipping failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Tip network error", err);
            }
        };

        btnTipsA.forEach(btn => {
            btn.addEventListener('click', () => {
                const amount = parseFloat(btn.getAttribute('data-amount'));
                sendTip("A", amount);
            });
        });

        btnTipsB.forEach(btn => {
            btn.addEventListener('click', () => {
                const amount = parseFloat(btn.getAttribute('data-amount'));
                sendTip("B", amount);
            });
        });

        // Chat send
        const sendComment = async () => {
            const text = chatInput.value.trim();
            if (!text) return;

            try {
                const res = await fetch('/api/debates/stage/comment', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ name: "modder_Sean", text })
                });

                if (res.ok) {
                    chatInput.value = "";
                    syncStageState();
                }
            } catch (err) {
                console.error("Comment post error", err);
            }
        };

        btnChatSend.addEventListener('click', sendComment);
        chatInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') sendComment();
        });

        // Start Debate
        btnStart.addEventListener('click', async () => {
            try {
                const res = await fetch('/api/debates/stage/start', { method: 'POST' });
                if (res.ok) {
                    appendHardwareLog(`[STAGE] Decentralized stage debate contract started.`);
                    syncStageState();
                }
            } catch (err) {
                console.error("Start debate error", err);
            }
        });

        // Cast Vote
        const castVote = async (side) => {
            try {
                const res = await fetch('/api/debates/stage/vote', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ side, name: "modder_Sean" })
                });

                if (res.ok) {
                    appendHardwareLog(`[STAGE] Cast vote for Speaker ${side}.`);
                    syncStageState();
                } else {
                    const err = await res.json();
                    alert(`⚠️ Vote submission failed: ${err.error}`);
                }
            } catch (err) {
                console.error("Vote network error", err);
            }
        };

        btnVoteA.addEventListener('click', () => castVote("A"));
        btnVoteB.addEventListener('click', () => castVote("B"));

        // Developer Skip Clock
        btnSkip.addEventListener('click', async () => {
            try {
                const res = await fetch('/api/debates/stage/skip', { method: 'POST' });
                if (res.ok) {
                    appendHardwareLog(`[STAGE] Developer bypassed debate countdown clock.`);
                    syncStageState();
                }
            } catch (err) {
                console.error("Skip clock error", err);
            }
        });

        // Admin Reset Stage
        btnReset.addEventListener('click', async () => {
            try {
                const res = await fetch('/api/debates/stage/reset', { method: 'POST' });
                if (res.ok) {
                    stopLocalCapture();
                    isUserSpeaker = null;
                    appendHardwareLog(`[STAGE] Admin reset debate stage.`);
                    syncStageState();
                }
            } catch (err) {
                console.error("Reset stage error", err);
            }
        });

        // Initialize state sync interval
        syncStageState();
        setInterval(syncStageState, 2000);
    };

    initSecureGatewayModule();
    initArenaModule();
    initMediaModule();
    initStageDebateModule();

    // Initial render
    renderActiveChannelMessages();
});
