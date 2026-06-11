const express = require('express');
const path = require('path');
const cors = require('cors');
const fs = require('fs');
const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ limit: '50mb', extended: true }));

// Ensure uploads folder exists
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir);
}

// Serve static files from the current folder
app.use(express.static(path.join(__dirname)));

// In-memory server telemetry database
const threatLogs = [];

// API: Receive telemetry logs from Arma Reforger, FiveM, or CS2 Dedicated servers
app.post('/api/telemetry', (req, res) => {
    const { server, reason, score, action } = req.body;
    const time = new Date().toLocaleTimeString();
    
    const logEntry = {
        server: server || "Unknown Dedicated Server",
        type: reason || "ANOMALOUS_INPUT",
        badgetype: reason && reason.includes("AI") ? "badge-cv" : "badge-driver",
        details: `Telemetry anomaly detected. Score / ratio: ${score || 0.0}`,
        action: action || "BLOCKED",
        timestamp: time
    };

    threatLogs.push(logEntry);
    if (threatLogs.length > 100) threatLogs.shift(); // Keep buffer sized at 100

    console.log(`[🔒 MassDev Telemetry] Triggered by ${logEntry.server}: ${logEntry.type} (${logEntry.action})`);
    res.status(200).json({ status: "ARMED_AND_LOGGED", entry: logEntry });
});

// API: Receive hardware ESP32 biometric human-auth telemetry
app.post('/api/hardware/telemetry', (req, res) => {
    const { deviceId, heartRate, spo2, motionScore, status } = req.body;
    const time = new Date().toLocaleTimeString();
    
    const logEntry = {
        server: `ESP32 Dongle [${deviceId || 'KW-S3-001'}]`,
        type: status === "VERIFIED_HUMAN" ? "HARDWARE_AUTH_PASS" : "HARDWARE_AUTH_FAIL",
        badgetype: status === "VERIFIED_HUMAN" ? "badge-verified" : "badge-cv",
        details: `Biometric scan: HeartRate ${heartRate || 72} BPM, SpO2 ${spo2 || 98}%, Motion Variance ${motionScore || 'OK'}`,
        action: status === "VERIFIED_HUMAN" ? "VERIFIED" : "FLAGGED",
        timestamp: time
    };

    threatLogs.push(logEntry);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[🔌 MassDev Hardware] Device ${deviceId}: ${logEntry.type} (${logEntry.details})`);
    res.status(200).json({ status: "VERIFIED", entry: logEntry });
});

// In-memory databases for Cosmic Showcases and points balances
let globalDevCoinBalance = 124.80;

// AMM Liquidity Pool Constant Product Model (x * y = k)
let ammDevc = 10000.0;  // DEVC pool balance
let ammUsd = 200000.0;  // USD pool balance
const ammK = ammDevc * ammUsd; // Constant product: 2,000,000,000

// Helper to calculate dynamic spot price
const getDevcPrice = () => parseFloat((ammUsd / ammDevc).toFixed(4));

// Helper to execute trades against the pool (influencing market price)
function executeAmmTrade(amountDevc, type) {
    if (type === 'buy') {
        const newAmmDevc = ammDevc - amountDevc;
        if (newAmmDevc > 100) { // prevent pool depletion
            ammUsd = ammK / newAmmDevc;
            ammDevc = newAmmDevc;
        }
    } else if (type === 'sell') {
        const newAmmDevc = ammDevc + amountDevc;
        ammUsd = ammK / newAmmDevc;
        ammDevc = newAmmDevc;
    }
}
const showcasesList = [
    {
        id: "s-1",
        title: "MassDev Webpage Shield WAF",
        author: "modder_Sean",
        desc: "High-performance JavaScript client protection library tracking mouse kinetic entropy and browser fingerprint structures to block headless Puppeteer and Playwright scrapers.",
        tag: "webpage",
        score: "98.6% (Verified Human)",
        upvotes: 142,
        tx: "tx_0a8b9e1c8d"
    },
    {
        id: "s-2",
        title: "ESP32-S3 Biometric Smartwatch Pod",
        author: "res_builder_x",
        desc: "ESP32 C++ firmware that reads raw heart rate (MAX30102) and 3-axis hand tremors (MPU-6050) to verify physical user presence and block automated script injections.",
        tag: "hardware",
        score: "97.4% (Verified Human)",
        upvotes: 89,
        tx: "tx_5e3d7a8c9b"
    },
    {
        id: "s-3",
        title: "CS2 Steganography Texture Auditer",
        author: "c_ninja",
        desc: "Metamod C++ dedicated server plugin that sweeps uploaded weapon skin PNGs for periodic deconvolution grid structures and flags generative AI watermarks.",
        tag: "server",
        score: "94.8% (Verified Human)",
        upvotes: 64,
        tx: "tx_2f8d3e9a4c"
    }
];

// API: Retrieve active showcases
app.get('/api/showcases', (req, res) => {
    res.json({
        balance: globalDevCoinBalance,
        devcPrice: getDevcPrice(),
        showcases: showcasesList
    });
});

// API: Deploy new project showcase and mint +0.1 DEVC
app.post('/api/showcases', (req, res) => {
    const { title, author, desc, tag, fileName, fileContent } = req.body;
    
    // Process optional uploaded file
    let savedFileName = null;
    let savedFileUrl = null;
    if (fileName && fileContent) {
        try {
            // Clean fileName of path traversal attempts and keep it safe
            const safeName = path.basename(fileName).replace(/[^a-zA-Z0-9._-]/g, '');
            if (safeName) {
                // If it is a base64 data URL, extract the payload
                const base64Match = fileContent.match(/^data:([A-Za-z-+\/]+);base64,(.+)$/);
                let buffer;
                if (base64Match && base64Match.length === 3) {
                    buffer = Buffer.from(base64Match[2], 'base64');
                } else {
                    buffer = Buffer.from(fileContent, 'utf-8');
                }
                
                fs.writeFileSync(path.join(uploadsDir, safeName), buffer);
                savedFileName = safeName;
                savedFileUrl = `/uploads/${safeName}`;
                console.log(`[💾 MassDev Uploads] Saved file: ${safeName} (${buffer.length} bytes)`);
            }
        } catch (uploadErr) {
            console.error(`[❌ MassDev Uploads] Error saving file ${fileName}:`, uploadErr);
        }
    }
    
    // Increment points ledger
    globalDevCoinBalance = parseFloat((globalDevCoinBalance + 0.1).toFixed(2));
    executeAmmTrade(0.1, 'sell');
    
    // Generate a random transaction hash
    const randomHex = Math.random().toString(16).substring(2, 10);
    const txHash = `tx_${randomHex}`;
    
    // Generate random human coder score between 92% and 99%
    const randomScore = (92.0 + Math.random() * 7.0).toFixed(1);
    
    const newShowcase = {
        id: `s-${Date.now()}`,
        title: title || "Unnamed Creation",
        author: author || "Anonymous Coder",
        desc: desc || "No description provided.",
        tag: tag || "webpage",
        score: `${randomScore}% (Verified Human)`,
        upvotes: 1,
        tx: txHash,
        fileName: savedFileName,
        fileUrl: savedFileUrl
    };

    showcasesList.push(newShowcase);

    // Bridge this minting event to MassDev central logs!
    const time = new Date().toLocaleTimeString();
    const ledgerLog = {
        server: `MassDev Ledger`,
        type: "COIN_MINT_PASS",
        badgetype: "badge-verified",
        details: `Minted +0.1 DEVC to coder ${newShowcase.author} for deploying project "${newShowcase.title}" [TX: ${newShowcase.tx}]` + (savedFileName ? ` with attachment "${savedFileName}"` : ""),
        action: "MINTED",
        timestamp: time
    };
    threatLogs.push(ledgerLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[🪙 MassDev Ledger] Minted +0.1 DEVC to ${newShowcase.author} (New Balance: ${globalDevCoinBalance} DEVC)`);
    
    res.status(200).json({
        status: "MINTED_AND_DEPLOYED",
        balance: globalDevCoinBalance,
        devcPrice: getDevcPrice(),
        showcase: newShowcase
    });
});

// API: Custom Profile Picture Upload
app.post('/api/profile/picture', (req, res) => {
    const { fileName, fileContent } = req.body;
    const time = new Date().toLocaleTimeString();

    if (!fileName || !fileContent) {
        return res.status(400).json({ error: "Missing image file parameters." });
    }

    try {
        const safeName = "profile_sean_" + Date.now() + "_" + path.basename(fileName).replace(/[^a-zA-Z0-9._-]/g, '');
        const base64Match = fileContent.match(/^data:([A-Za-z-+\/]+);base64,(.+)$/);
        let buffer;
        if (base64Match && base64Match.length === 3) {
            buffer = Buffer.from(base64Match[2], 'base64');
        } else {
            buffer = Buffer.from(fileContent, 'utf-8');
        }

        fs.writeFileSync(path.join(uploadsDir, safeName), buffer);
        const imageUrl = `/uploads/${safeName}`;

        const uploadLog = {
            server: `MassDev Profile`,
            type: "PROFILE_IMAGE_UPDATE",
            badgetype: "badge-verified",
            details: `Operator "modder_Sean" updated their profile custom avatar [Saved: ${safeName}]`,
            action: "UPDATED",
            timestamp: time
        };
        threatLogs.push(uploadLog);
        if (threatLogs.length > 100) threatLogs.shift();

        console.log(`[💾 MassDev Profile] Saved custom profile image: ${safeName} (${buffer.length} bytes)`);
        res.status(200).json({ status: "UPLOADED", url: imageUrl });
    } catch (err) {
        console.error("[❌ MassDev Profile] Image save error:", err);
        res.status(500).json({ error: "Failed to save profile picture on server." });
    }
});

// API: Upvote a showcase
app.post('/api/showcases/:id/upvote', (req, res) => {
    const { id } = req.params;
    const showcase = showcasesList.find(s => s.id === id);
    if (showcase) {
        showcase.upvotes++;
        res.json({ status: "UPVOTED", upvotes: showcase.upvotes });
    } else {
        res.status(404).json({ error: "Showcase not found" });
    }
});

// API: Biometric Proof-of-Humanity Telemetry Mining
app.post('/api/hardware/mine', (req, res) => {
    const { deviceId, heartRate, tremor } = req.body;
    const hr = parseInt(heartRate) || 72;
    const tr = parseFloat(tremor) || 0.08;
    const time = new Date().toLocaleTimeString();
    
    // Validate human metrics
    if (hr >= 60 && hr <= 120 && tr > 0.01) {
        globalDevCoinBalance = parseFloat((globalDevCoinBalance + 0.005).toFixed(6));
        executeAmmTrade(0.005, 'sell');
        
        const mineLog = {
            server: `ESP32 Telemetry Miner`,
            type: "COIN_MINE_PASS",
            badgetype: "badge-verified",
            details: `Signed biometric block #${Math.floor(1000 + Math.random() * 9000)} verified. Reward: +0.005 DEVC minted.`,
            action: "MINTED",
            timestamp: time
        };
        threatLogs.push(mineLog);
        if (threatLogs.length > 100) threatLogs.shift();
        
        console.log(`[🪙 MassDev Miner] Biometric block verified on ${deviceId || 'KW-S3-001'}. +0.005 DEVC (Balance: ${globalDevCoinBalance} DEVC)`);
        
        res.status(200).json({ status: "MINED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), minted: 0.005 });
    } else {
        res.status(400).json({ error: "Biometric Proof-of-Humanity signature rejected: telemetry out of specifications." });
    }
});

// API: Website Validator Telemetry Mining
app.post('/api/website/mine', (req, res) => {
    const { siteLabel, key } = req.body;
    const time = new Date().toLocaleTimeString();
    
    globalDevCoinBalance = parseFloat((globalDevCoinBalance + 0.010).toFixed(6));
    executeAmmTrade(0.010, 'sell');
    
    const mineLog = {
        server: `Website Miner [${siteLabel || 'Unknown Site'}]`,
        type: "COIN_MINE_PASS",
        badgetype: "badge-verified",
        details: `Validator connection verified. Mined +0.010 DEVC block.`,
        action: "MINTED",
        timestamp: time
    };
    threatLogs.push(mineLog);
    if (threatLogs.length > 100) threatLogs.shift();
    
    console.log(`[🪙 MassDev Miner] Website validator block verified on ${siteLabel}. +0.010 DEVC (Balance: ${globalDevCoinBalance} DEVC)`);
    
    res.status(200).json({ status: "MINED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), minted: 0.010 });
});

// API: Enclave Staking deposit
app.post('/api/hardware/stake', (req, res) => {
    const { amount } = req.body;
    const stakeAmt = parseFloat(amount) || 0;
    const time = new Date().toLocaleTimeString();
    
    if (stakeAmt > 0 && stakeAmt <= globalDevCoinBalance) {
        globalDevCoinBalance = parseFloat((globalDevCoinBalance - stakeAmt).toFixed(6));
        executeAmmTrade(stakeAmt, 'buy');
        
        const stakeLog = {
            server: `Smart Staking Vault`,
            type: "STAKE_DEPOSIT",
            badgetype: "badge-verified",
            details: `Locked ${stakeAmt.toFixed(2)} DEVC in hardware-secured staking enclave. Yield earning activated.`,
            action: "STAKED",
            timestamp: time
        };
        threatLogs.push(stakeLog);
        if (threatLogs.length > 100) threatLogs.shift();
        
        console.log(`[🏦 MassDev Vault] Staked ${stakeAmt} DEVC. (New Wallet Balance: ${globalDevCoinBalance} DEVC)`);
        
        res.status(200).json({ status: "STAKED", balance: globalDevCoinBalance, devcPrice: getDevcPrice() });
    } else {
        res.status(400).json({ error: "Insufficient DEVC balance to stake." });
    }
});

// API: Enclave Unstaking deposit and yield harvest
app.post('/api/hardware/unstake', (req, res) => {
    const { amount, yield } = req.body;
    const unstakeAmt = parseFloat(amount) || 0;
    const yieldAmt = parseFloat(yield) || 0;
    const time = new Date().toLocaleTimeString();
    
    if (unstakeAmt >= 0) {
        const totalCredited = unstakeAmt + yieldAmt;
        globalDevCoinBalance = parseFloat((globalDevCoinBalance + totalCredited).toFixed(6));
        executeAmmTrade(totalCredited, 'sell');
        
        const unstakeLog = {
            server: `Smart Staking Vault`,
            type: "STAKE_WITHDRAWAL",
            badgetype: "badge-verified",
            details: `Withdrew ${unstakeAmt.toFixed(2)} DEVC & harvested ${yieldAmt.toFixed(6)} DEVC yield from vault.`,
            action: "UNSTAKED",
            timestamp: time
        };
        threatLogs.push(unstakeLog);
        if (threatLogs.length > 100) threatLogs.shift();
        
        console.log(`[🏦 MassDev Vault] Unstaked ${unstakeAmt} DEVC (Yield harvested: ${yieldAmt} DEVC). (New Balance: ${globalDevCoinBalance} DEVC)`);
        
        res.status(200).json({ status: "UNSTAKED", balance: globalDevCoinBalance, devcPrice: getDevcPrice() });
    } else {
        res.status(400).json({ error: "Invalid unstake parameters." });
    }
});

// API: Cybersecurity Gig completion
app.post('/api/hardware/complete-gig', (req, res) => {
    const { gigId, payout } = req.body;
    const pay = parseFloat(payout) || 0;
    const time = new Date().toLocaleTimeString();
    
    if (gigId && pay > 0) {
        globalDevCoinBalance = parseFloat((globalDevCoinBalance + pay).toFixed(6));
        executeAmmTrade(pay, 'sell');
        
        const gigLog = {
            server: `Cyber Security Oracle`,
            type: "CONTRACT_COMPLETED",
            badgetype: "badge-verified",
            details: `Security contract [${gigId}] successfully mitigated via ESP32 hardware logic. Payout: +${pay.toFixed(2)} DEVC.`,
            action: "PAID",
            timestamp: time
        };
        threatLogs.push(gigLog);
        if (threatLogs.length > 100) threatLogs.shift();
        
        console.log(`[🎯 MassDev Gigs] Completed security gig: ${gigId}. Reward: +${pay} DEVC. (New Balance: ${globalDevCoinBalance} DEVC)`);
        
        res.status(200).json({ status: "COMPLETED", balance: globalDevCoinBalance, devcPrice: getDevcPrice() });
    } else {
        res.status(400).json({ error: "Invalid contract parameters." });
    }
});

// In-memory Sovereign Node & Virtual Town Registry
let nodesRegistry = {
    id: { id: "id", name: "Idaho Node", owner: "unowned", price: 50.00, message: "Welcome to the rugged virtual frontier of Idaho!", taxRate: 3.0, accumulatedTax: 0.0, deliveryActive: false, deliveryName: "", deliveryOwner: "" },
    tx: { id: "tx", name: "Texas Node", owner: "unowned", price: 50.00, message: "Everything is bigger in the cybernetic Lone Star State!", taxRate: 3.0, accumulatedTax: 0.0, deliveryActive: false, deliveryName: "", deliveryOwner: "" },
    ca: { id: "ca", name: "California Node", owner: "unowned", price: 50.00, message: "Pioneering the web shield tech limits!", taxRate: 3.0, accumulatedTax: 0.0, deliveryActive: false, deliveryName: "", deliveryOwner: "" },
    ny: { id: "ny", name: "New York Node", owner: "unowned", price: 50.00, message: "The concrete neural grid that never sleeps!", taxRate: 3.0, accumulatedTax: 0.0, deliveryActive: false, deliveryName: "", deliveryOwner: "" },
    uk: { id: "uk", name: "London Hub", owner: "unowned", price: 50.00, message: "Tapping into the Prime Meridian smart vaults!", taxRate: 3.0, accumulatedTax: 0.0, deliveryActive: false, deliveryName: "", deliveryOwner: "" },
    jp: { id: "jp", name: "Tokyo Hub", owner: "unowned", price: 50.00, message: "Bright neon overlays and algorithmic speed!", taxRate: 3.0, accumulatedTax: 0.0, deliveryActive: false, deliveryName: "", deliveryOwner: "" },
    br: { id: "br", name: "Sao Paulo Hub", owner: "unowned", price: 50.00, message: "Vibrant coding carnival in full swing!", taxRate: 3.0, accumulatedTax: 0.0, deliveryActive: false, deliveryName: "", deliveryOwner: "" }
};

// API: Retrieve active Sovereign Towns / Nodes & balances
app.get('/api/unity/nodes', (req, res) => {
    res.json({
        balance: globalDevCoinBalance,
        devcPrice: getDevcPrice(),
        nodes: nodesRegistry
    });
});

// API: Buy a sovereign node or execute Hostile Takeover
app.post('/api/unity/nodes/:id/purchase', (req, res) => {
    const { id } = req.params;
    const node = nodesRegistry[id];
    const time = new Date().toLocaleTimeString();

    if (!node) {
        return res.status(404).json({ error: "Node/Town not found." });
    }

    // Fix: Prevent user from buying a business they already own
    if (node.owner === "modder_Sean") {
        return res.status(400).json({ error: "You already own this business/node." });
    }

    const isTakeover = node.owner !== "unowned";
    const purchaseCost = isTakeover ? parseFloat((node.price * 1.5).toFixed(2)) : node.price;

    if (globalDevCoinBalance < purchaseCost) {
        return res.status(400).json({ error: `Insufficient DEVC balance. Requires ${purchaseCost.toFixed(2)} DEVC.` });
    }

    // Deduct purchase price from user balance
    globalDevCoinBalance = parseFloat((globalDevCoinBalance - purchaseCost).toFixed(6));
    executeAmmTrade(purchaseCost, 'buy');
    
    const oldOwner = node.owner;
    const oldPrice = node.price;

    // Seize ownership
    node.owner = "modder_Sean"; // Active session player
    node.price = purchaseCost; // Update valuation

    // If hostile takeover, refund the old owner (full purchase cost refunded)
    if (isTakeover) {
        const refundLog = {
            server: `Sovereign Lands`,
            type: "TAKEOVER_REFUND",
            badgetype: "badge-verified",
            details: `Hostile takeover executed on node "${node.name}". Owner refund paid: +${purchaseCost.toFixed(2)} DEVC.`,
            action: "REFUNDED",
            timestamp: time
        };
        threatLogs.push(refundLog);
        
        console.log(`[👑 Takeover] Seized ${node.name} from ${oldOwner}. Refunded ${purchaseCost} DEVC.`);
    }

    const buyLog = {
        server: `Sovereign Lands`,
        type: isTakeover ? "NODE_TAKEOVER_PASS" : "NODE_PURCHASE_PASS",
        badgetype: "badge-verified",
        details: isTakeover 
            ? `Operator "modder_Sean" executed Hostile Takeover on node "${node.name}" for ${purchaseCost.toFixed(2)} DEVC!`
            : `Operator "modder_Sean" acquired sovereign node "${node.name}" for ${purchaseCost.toFixed(2)} DEVC!`,
        action: "ACQUIRED",
        timestamp: time
    };
    threatLogs.push(buyLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[👑 Town Ownership] modder_Sean acquired node "${node.name}". Valuation updated to ${node.price} DEVC.`);

    res.status(200).json({ status: "ACQUIRED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), node });
});

// API: Update Node Custom Branding Settings
app.post('/api/unity/nodes/:id/update', (req, res) => {
    const { id } = req.params;
    const { name, message, taxRate } = req.body;
    const node = nodesRegistry[id];
    const time = new Date().toLocaleTimeString();

    if (!node) {
        return res.status(404).json({ error: "Node/Town not found." });
    }

    if (node.owner !== "modder_Sean") {
        return res.status(403).json({ error: "Unauthorized: You do not own this sovereign town." });
    }

    if (name) node.name = name.substring(0, 30);
    if (message) node.message = message.substring(0, 100);
    if (taxRate !== undefined) {
        const rate = parseFloat(taxRate);
        if (rate >= 1.0 && rate <= 5.0) {
            node.taxRate = parseFloat(rate.toFixed(1));
        }
    }

    const updateLog = {
        server: `Sovereign Lands`,
        type: "NODE_CONFIG_UPDATE",
        badgetype: "badge-verified",
        details: `Branded node "${node.name}": Tax set to ${node.taxRate}%, Message: "${node.message}"`,
        action: "CONFIGURED",
        timestamp: time
    };
    threatLogs.push(updateLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[👑 Town Registry] Node ${id} customized by owner. Name: "${node.name}", Tax: ${node.taxRate}%`);

    res.status(200).json({ status: "UPDATED", node });
});

// API: Claim accumulated regional tax dividends
app.post('/api/unity/nodes/:id/claim-tax', (req, res) => {
    const { id } = req.params;
    const node = nodesRegistry[id];
    const time = new Date().toLocaleTimeString();

    if (!node) {
        return res.status(404).json({ error: "Node/Town not found." });
    }

    if (node.owner !== "modder_Sean") {
        return res.status(403).json({ error: "Unauthorized: You do not own this sovereign town." });
    }

    const claimAmt = node.accumulatedTax;
    if (claimAmt <= 0) {
        return res.status(400).json({ error: "No accumulated tax dividends to claim." });
    }

    globalDevCoinBalance = parseFloat((globalDevCoinBalance + claimAmt).toFixed(6));
    node.accumulatedTax = 0.0;
    executeAmmTrade(claimAmt, 'sell');

    const claimLog = {
        server: `Sovereign Lands`,
        type: "TAX_DIVIDEND_HARVEST",
        badgetype: "badge-verified",
        details: `Harvested +${claimAmt.toFixed(4)} DEVC passive tax dividends from node "${node.name}".`,
        action: "HARVESTED",
        timestamp: time
    };
    threatLogs.push(claimLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[👑 Town Revenue] modder_Sean harvested ${claimAmt.toFixed(4)} DEVC from ${node.name}.`);

    res.status(200).json({ status: "CLAIMED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), node });
});

// API: Establish/License local Delivery Service at a node
app.post('/api/unity/nodes/:id/establish-delivery', (req, res) => {
    const { id } = req.params;
    const { deliveryName } = req.body;
    const node = nodesRegistry[id];
    const time = new Date().toLocaleTimeString();

    if (!node) {
        return res.status(404).json({ error: "Node/Town not found." });
    }

    const licenseFee = 15.00;
    if (globalDevCoinBalance < licenseFee) {
        return res.status(400).json({ error: `Insufficient balance. Licensing a delivery service costs ${licenseFee.toFixed(2)} DEVC.` });
    }

    if (node.deliveryActive) {
        return res.status(400).json({ error: `A delivery service is already active at this node.` });
    }

    globalDevCoinBalance = parseFloat((globalDevCoinBalance - licenseFee).toFixed(6));
    executeAmmTrade(licenseFee, 'buy');

    node.deliveryActive = true;
    node.deliveryName = deliveryName ? deliveryName.substring(0, 30) : "Local Cyber Express";
    node.deliveryOwner = "modder_Sean";

    // Split license fee: 50% goes to town owner tax ledger if owned
    if (node.owner !== "unowned") {
        const ownerCut = licenseFee * 0.5;
        node.accumulatedTax = parseFloat((node.accumulatedTax + ownerCut).toFixed(4));
    }

    const deliverLog = {
        server: `Logistics Hub`,
        type: "DELIVERY_SERVICE_ESTABLISHED",
        badgetype: "badge-verified",
        details: `Licensed Delivery Service "${node.deliveryName}" at node "${node.name}". Fee: -15.00 DEVC.`,
        action: "LICENSED",
        timestamp: time
    };
    threatLogs.push(deliverLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[🚚 Logistics] Established delivery service "${node.deliveryName}" at ${node.name}.`);

    res.status(200).json({ status: "ESTABLISHED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), node });
});

// API: Complete drone delivery and allocate splits
app.post('/api/unity/nodes/:id/complete-delivery', (req, res) => {
    const { id } = req.params;
    const { jobPayout } = req.body;
    const node = nodesRegistry[id];
    const payout = parseFloat(jobPayout) || 4.0;
    const time = new Date().toLocaleTimeString();

    if (!node) {
        return res.status(404).json({ error: "Node/Town not found." });
    }

    const taxRateFraction = node.taxRate / 100.0;
    const townOwnerCut = parseFloat((payout * taxRateFraction).toFixed(4));
    const serviceOwnerCut = parseFloat((payout * 0.10).toFixed(4));
    const driverCut = parseFloat((payout * (0.90 - taxRateFraction)).toFixed(4));

    let userCredited = driverCut;

    if (node.deliveryOwner === "modder_Sean") {
        userCredited += serviceOwnerCut;
    }

    if (node.owner !== "unowned") {
        node.accumulatedTax = parseFloat((node.accumulatedTax + townOwnerCut).toFixed(4));
    }

    globalDevCoinBalance = parseFloat((globalDevCoinBalance + userCredited).toFixed(6));
    executeAmmTrade(userCredited, 'sell');

    const deliveryLog = {
        server: `Logistics Hub`,
        type: "DELIVERY_CONTRACT_COMPLETED",
        badgetype: "badge-verified",
        details: `Simulated drone delivery complete at "${node.name}". Driver reward: +${driverCut.toFixed(2)} DEVC. Town tax paid: +${townOwnerCut.toFixed(4)} DEVC.`,
        action: "DELIVERED",
        timestamp: time
    };
    threatLogs.push(deliveryLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[🚚 Logistics] Completed job at ${node.name}. Payout split: Driver +${driverCut}, Service Owner +${serviceOwnerCut}, Town Owner +${townOwnerCut}`);

    res.status(200).json({ status: "DELIVERED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), node });
});

// API: Prosperity Enclave AI App Purchase & Stake Minting
app.post('/api/unity/purchase-app', (req, res) => {
    const { appId, cost, shares } = req.body;
    const price = parseFloat(cost) || 0;
    const sh = parseFloat(shares) || 0;
    const time = new Date().toLocaleTimeString();
    
    if (price > 0 && price <= globalDevCoinBalance) {
        globalDevCoinBalance = parseFloat((globalDevCoinBalance - price).toFixed(6));
        executeAmmTrade(price, 'buy');
        
        const buyLog = {
            server: `Prosperity Enclave`,
            type: "POOL_BOOST_PASS",
            badgetype: "badge-verified",
            details: `Deployed AI App "${appId}". Spent ${price.toFixed(2)} DEVC -> Minted +${sh.toFixed(2)} Governance Staking Shares.`,
            action: "BOOSTED",
            timestamp: time
        };
        threatLogs.push(buyLog);
        if (threatLogs.length > 100) threatLogs.shift();
        
        console.log(`[🌐 Prosperity] Purchased ${appId}. Cost: ${price} DEVC -> Minted +${sh} Shares. (New Balance: ${globalDevCoinBalance} DEVC)`);
        
        res.status(200).json({ status: "PURCHASED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), shares: sh });
    } else {
        res.status(400).json({ error: "Insufficient DEVC balance to deploy AI application." });
    }
});

// API: Claim APY Dividends from Shared Prosperity Pool
app.post('/api/unity/claim-dividends', (req, res) => {
    const { dividends } = req.body;
    const divAmt = parseFloat(dividends) || 0;
    const time = new Date().toLocaleTimeString();
    
    if (divAmt > 0) {
        globalDevCoinBalance = parseFloat((globalDevCoinBalance + divAmt).toFixed(6));
        executeAmmTrade(divAmt, 'sell');
        
        const claimLog = {
            server: `Prosperity Enclave`,
            type: "DIVIDENDS_CLAIM",
            badgetype: "badge-verified",
            details: `Harvested +${divAmt.toFixed(6)} DEVC in shared APY dividends from community pool.`,
            action: "CLAIMED",
            timestamp: time
        };
        threatLogs.push(claimLog);
        if (threatLogs.length > 100) threatLogs.shift();
        
        console.log(`[🌐 Prosperity] Claimed ${divAmt.toFixed(6)} DEVC dividends. (New Balance: ${globalDevCoinBalance} DEVC)`);
        res.status(200).json({ status: "CLAIMED", balance: globalDevCoinBalance, devcPrice: getDevcPrice() });
    } else {
        res.status(400).json({ error: "Invalid dividends claim parameters." });
    }
});

// API: Claim Human Coder Free Airdrop
app.post('/api/wallet/airdrop', (req, res) => {
    const time = new Date().toLocaleTimeString();
    const airdropAmt = 0.50;
    
    globalDevCoinBalance = parseFloat((globalDevCoinBalance + airdropAmt).toFixed(6));
    executeAmmTrade(airdropAmt, 'sell');
    
    const airdropLog = {
        server: `MassDev Wallet`,
        type: "AIRDROP_DISBURSED",
        badgetype: "badge-verified",
        details: `Successfully verified human signature. Disbursed free coder airdrop: +${airdropAmt.toFixed(2)} DEVC.`,
        action: "MINTED",
        timestamp: time
    };
    threatLogs.push(airdropLog);
    if (threatLogs.length > 100) threatLogs.shift();
    
    console.log(`[🪙 MassDev Wallet] Claimed Human Airdrop of ${airdropAmt} DEVC. (New Balance: ${globalDevCoinBalance} DEVC)`);
    res.status(200).json({ status: "CLAIMED", balance: globalDevCoinBalance, devcPrice: getDevcPrice() });
});

// API: Claim Competitive Match Arena Payout and apply AMM Sell Pressure
app.post('/api/arena/claim-winnings', (req, res) => {
    const { payout } = req.body;
    const payAmt = parseFloat(payout) || 5.00;
    const time = new Date().toLocaleTimeString();

    // Increment wallet balance
    globalDevCoinBalance = parseFloat((globalDevCoinBalance + payAmt).toFixed(6));
    
    // AMM trade (rewards act as sell pressure because it inflates/mints supply into the pool)
    executeAmmTrade(payAmt, 'sell');

    const payoutLog = {
        server: `MassDev Arena`,
        type: "ARENA_PAYOUT_CLAIM",
        badgetype: "badge-verified",
        details: `Mitigated ranked scrim contract. Disbursed winner reward: +${payAmt.toFixed(2)} DEVC to wallet.`,
        action: "PAID",
        timestamp: time
    };
    threatLogs.push(payoutLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[🏟️ Arena] modder_Sean claimed Match reward: +${payAmt} DEVC (Balance: ${globalDevCoinBalance} DEVC, Spot Price: $${getDevcPrice().toFixed(4)})`);
    res.status(200).json({ status: "CLAIMED", balance: globalDevCoinBalance, devcPrice: getDevcPrice() });
});

// In-memory Sponsored Ads Database
const sponsoredAds = [
    {
        id: "ad-1",
        title: "📟 Rogue Access Point Sniffer v2",
        link: "http://localhost:3000/showcases#L182",
        category: "hardware",
        author: "hardware_hacker",
        budget: 45.00,
        impressions: 142,
        clicks: 18
    },
    {
        id: "ad-2",
        title: "🚗 Custom Reforger Vehicle Spawner Config",
        link: "http://localhost:3000/showcases#L425",
        category: "server",
        author: "res_builder_x",
        budget: 25.00,
        impressions: 89,
        clicks: 7
    }
];

// Increment impressions occasionally for ads in background
setInterval(() => {
    sponsoredAds.forEach(ad => {
        if (Math.random() > 0.4) {
            ad.impressions = (ad.impressions || 0) + Math.floor(Math.random() * 2 + 1);
        }
    });
}, 5000);

// Background bot trading simulation to create organic price volatility
setInterval(() => {
    const tradeSize = 1.0 + Math.random() * 19.0;
    const isBuy = Math.random() > 0.49;
    executeAmmTrade(tradeSize, isBuy ? 'buy' : 'sell');
}, 5000);

// API: Retrieve all Sponsored Ads
app.get('/api/ads', (req, res) => {
    res.status(200).json(sponsoredAds);
});

// API: Create new Points Sponsored Ad
app.post('/api/ads/create', (req, res) => {
    const { title, link, category, budget, targetRegion } = req.body;
    const adBudget = parseFloat(budget) || 10.0;
    const time = new Date().toLocaleTimeString();

    if (!title || !link || !category) {
        return res.status(400).json({ error: "Missing required campaign parameters." });
    }

    if (adBudget < 10.0) {
        return res.status(400).json({ error: "Minimum budget to launch a campaign is 10.00 DEVC." });
    }

    if (adBudget > globalDevCoinBalance) {
        return res.status(400).json({ error: "Insufficient DEVC balance to deploy campaign." });
    }

    // Deduct budget
    globalDevCoinBalance = parseFloat((globalDevCoinBalance - adBudget).toFixed(6));
    executeAmmTrade(adBudget, 'buy');

    // Calculate and award marketing tax to node owner if node is owned
    if (targetRegion && nodesRegistry[targetRegion]) {
        const targetNode = nodesRegistry[targetRegion];
        if (targetNode.owner !== "unowned") {
            const taxAmt = parseFloat((adBudget * (targetNode.taxRate / 100.0)).toFixed(4));
            targetNode.accumulatedTax = parseFloat((targetNode.accumulatedTax + taxAmt).toFixed(4));
            
            const taxLog = {
                server: `Sovereign Lands`,
                type: "MARKETING_TAX_PAID",
                badgetype: "badge-verified",
                details: `Paid ${taxAmt.toFixed(4)} DEVC marketing tax to node "${targetNode.name}" owner (${targetNode.owner}) for targeted ad.`,
                action: "TAX_PAID",
                timestamp: time
            };
            threatLogs.push(taxLog);
            if (threatLogs.length > 100) threatLogs.shift();
            
            console.log(`[📢 Ads Engine] Paid marketing tax of ${taxAmt} DEVC to node ${targetRegion} owner (${targetNode.owner})`);
        }
    }

    const newAd = {
        id: `ad-${Date.now()}`,
        title: `📢 ${title}`,
        link: link,
        category: category,
        author: "modder_Sean",
        budget: adBudget,
        impressions: 0,
        clicks: 0
    };

    sponsoredAds.unshift(newAd);

    const adLog = {
        server: `Ad Engine`,
        type: "AD_CAMPAIGN_LAUNCHED",
        badgetype: "badge-verified",
        details: `Launched points sponsored campaign "${title}" inside Highlights. Budget: -${adBudget.toFixed(2)} DEVC locked.`,
        action: "PROMOTED",
        timestamp: time
    };
    threatLogs.push(adLog);
    if (threatLogs.length > 100) threatLogs.shift();

    console.log(`[📢 Ads Engine] Sponsoring Campaign: "${title}". Budget: ${adBudget} DEVC. (New Balance: ${globalDevCoinBalance} DEVC)`);

    res.status(200).json({ status: "LAUNCHED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), ad: newAd });
});

// API: Record Click on Sponsored Ad
app.post('/api/ads/:id/click', (req, res) => {
    const { id } = req.params;
    const ad = sponsoredAds.find(a => a.id === id);
    const time = new Date().toLocaleTimeString();

    if (ad) {
        ad.clicks = (ad.clicks || 0) + 1;
        
        const clickLog = {
            server: `Ad Engine Analytics`,
            type: "SPONSORED_AD_CLICK",
            badgetype: "badge-verified",
            details: `Sponsored highlight CTR verification: Campaign "${ad.title}" clicked by operator. CTR updated.`,
            action: "CLICKED",
            timestamp: time
        };
        threatLogs.push(clickLog);
        if (threatLogs.length > 100) threatLogs.shift();

        console.log(`[📊 Ad Analytics] Click registered on campaign: "${ad.title}" by @${ad.author}. Clicks: ${ad.clicks}`);
        res.status(200).json({ status: "CLICKED", clicks: ad.clicks });
    } else {
        res.status(404).json({ error: "Campaign not found." });
    }
});

// In-memory debates database
const debatesList = [
    {
        id: "d-1",
        question: "Should AI-generated code hooks be allowed in dedicated AAA game servers?",
        sideA: "❌ Banned (Keep it human)",
        sideB: "✅ Allowed (Leverage AI)",
        votesA: 64,
        votesB: 42,
        stakeA: 95.0,
        stakeB: 55.0,
        totalStake: 150.0,
        author: "modder_Sean"
    },
    {
        id: "d-2",
        question: "Is low-level physical biometric hardware (like the ESP32) the only absolute guard against scrapers?",
        sideA: "🔒 Yes, physical sweeps required",
        sideB: "💻 No, advanced mouse kinetics suffice",
        votesA: 39,
        votesB: 21,
        stakeA: 60.0,
        stakeB: 25.0,
        totalStake: 85.0,
        author: "Cfx_Guru"
    }
];

// API: Retrieve active debate lines
app.get('/api/debates', (req, res) => {
    res.json(debatesList);
});

// API: Broadcast a new debate question
app.post('/api/debates', (req, res) => {
    const { question, sideA, sideB, author } = req.body;
    const time = new Date().toLocaleTimeString();
    
    if (globalDevCoinBalance < 0.50) {
        return res.status(400).json({ error: "Insufficient DEVC balance. Broadcasting a debate costs 0.50 DEVC." });
    }
    if (!question || !sideA || !sideB) {
        return res.status(400).json({ error: "Debate question and both sides must be defined." });
    }
    
    // Deduct broadcast fee
    globalDevCoinBalance = parseFloat((globalDevCoinBalance - 0.50).toFixed(6));
    executeAmmTrade(0.50, 'buy');
    
    const newDebate = {
        id: `d-${Date.now()}`,
        question,
        sideA,
        sideB,
        votesA: 1,
        votesB: 0,
        stakeA: 5.0, // initial author stake
        stakeB: 0.0,
        totalStake: 5.0,
        author: author || "Anonymous Operator"
    };
    debatesList.push(newDebate);
    
    const debateLog = {
        server: `Debate Arena`,
        type: "DEBATE_BROADCAST_PASS",
        badgetype: "badge-verified",
        details: `Operator "${newDebate.author}" broadcasted debate: "${newDebate.question}". Fee: 0.50 DEVC.`,
        action: "BROADCAST",
        timestamp: time
    };
    threatLogs.push(debateLog);
    if (threatLogs.length > 100) threatLogs.shift();
    
    console.log(`[📊 Debate] Broadcasted debate #${newDebate.id}: ${newDebate.question} by ${newDebate.author}`);
    
    res.status(200).json({ status: "BROADCASTED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), debate: newDebate });
});

// API: Vote / Stake on a debate side
app.post('/api/debates/:id/vote', (req, res) => {
    const { id } = req.params;
    const { side, stake } = req.body;
    const stakeAmt = parseFloat(stake) || 5.0;
    const time = new Date().toLocaleTimeString();
    
    if (globalDevCoinBalance < stakeAmt) {
        return res.status(400).json({ error: `Insufficient DEVC balance. Staking requires ${stakeAmt.toFixed(2)} DEVC.` });
    }
    
    const debate = debatesList.find(d => d.id === id);
    if (!debate) {
        return res.status(404).json({ error: "Debate line not found." });
    }
    
    // Deduct stake from wallet
    globalDevCoinBalance = parseFloat((globalDevCoinBalance - stakeAmt).toFixed(6));
    executeAmmTrade(stakeAmt, 'buy');
    
    if (side === "A") {
        debate.votesA++;
        debate.stakeA = parseFloat((debate.stakeA + stakeAmt).toFixed(2));
    } else {
        debate.votesB++;
        debate.stakeB = parseFloat((debate.stakeB + stakeAmt).toFixed(2));
    }
    debate.totalStake = parseFloat((debate.stakeA + debate.stakeB).toFixed(2));
    
    const voteLog = {
        server: `Debate Arena`,
        type: "DEBATE_STAKE_PASS",
        badgetype: "badge-verified",
        details: `Operator staked ${stakeAmt.toFixed(2)} DEVC on Side ${side} for debate "${debate.question.substring(0, 40)}..."`,
        action: "STAKED",
        timestamp: time
    };
    threatLogs.push(voteLog);
    if (threatLogs.length > 100) threatLogs.shift();
    
    console.log(`[📊 Debate] Operator staked ${stakeAmt} DEVC on Side ${side} for debate #${id}. (Wallet Balance: ${globalDevCoinBalance} DEVC)`);
    
    res.status(200).json({ status: "VOTED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), debate });
});

// ====================================================
// POP-UP STAGE DEBATE BACKEND CONTROLLER
// ====================================================

let stageDebate = {
    id: `stage-${Date.now()}`,
    status: "idle", // idle, debating, voting, finished
    timer: 600,     // 10 minutes (600s)
    speakers: {
        A: null,    // { name: "modder_Sean", streamActive: true, tips: 0 }
        B: null
    },
    spectatorsCount: 0,
    comments: [],
    votes: { A: 0, B: 0 },
    winner: null,
    voters: []      // to prevent duplicate voting
};

const stageSpectatorNames = ["cfx_mod_xx", "bot_slayer", "antigrav_fan", "deauth_wave", "aimbot_detector", "scrim_watcher", "resell_coder", "web3_dev", "ether_shibe", "sol_maxi"];
const stageCommentTemplates = [
    "Wow, Speaker A makes a great point about compile-time safety!",
    "I disagree, Speaker B's argument on developer productivity is much stronger.",
    "Is DEVC the currency for this debate contract?",
    "Wait, are they streaming from an ESP32 micro-cam?",
    "Tip sent! Keep going, this is heating up!",
    "Solid counter-point on runtime latency.",
    "Speaker A ELO is definitely higher than B's.",
    "This popup stage layout is premium, loving the custom visualizer.",
    "Cast your votes! 10 minutes went by fast.",
    "WebRTC streams are super low latency here."
];

function simulateStageActivity() {
    // Increment spectators count dynamically
    if (Math.random() < 0.2) {
        stageDebate.spectatorsCount = Math.max(10, stageDebate.spectatorsCount + Math.floor(Math.random() * 5) - 2);
    }
    
    // Simulate spectator comments
    if (Math.random() < 0.15) {
        const randomName = stageSpectatorNames[Math.floor(Math.random() * stageSpectatorNames.length)];
        const randomText = stageCommentTemplates[Math.floor(Math.random() * stageCommentTemplates.length)];
        stageDebate.comments.push({
            name: randomName,
            text: randomText,
            time: new Date().toLocaleTimeString()
        });
        if (stageDebate.comments.length > 50) stageDebate.comments.shift();
    }
    
    // Simulate tips from spectators to speakers
    if (Math.random() < 0.05) {
        const randomName = stageSpectatorNames[Math.floor(Math.random() * stageSpectatorNames.length)];
        const tipAmounts = [1, 5, 10];
        const tipAmt = tipAmounts[Math.floor(Math.random() * tipAmounts.length)];
        const targetSide = Math.random() < 0.5 ? "A" : "B";
        const targetSpeaker = stageDebate.speakers[targetSide];
        
        if (targetSpeaker) {
            targetSpeaker.tips = parseFloat((targetSpeaker.tips + tipAmt).toFixed(2));
            
            // If the speaker is modder_Sean, reward the global wallet balance!
            if (targetSpeaker.name === "modder_Sean") {
                globalDevCoinBalance = parseFloat((globalDevCoinBalance + tipAmt).toFixed(6));
                stageDebate.comments.push({
                    name: "SYSTEM",
                    text: `@${randomName} tipped @modder_Sean ${tipAmt.toFixed(2)} DEVC! Balance credited!`,
                    time: new Date().toLocaleTimeString()
                });
            } else {
                stageDebate.comments.push({
                    name: "SYSTEM",
                    text: `@${randomName} tipped @${targetSpeaker.name} ${tipAmt.toFixed(2)} DEVC!`,
                    time: new Date().toLocaleTimeString()
                });
            }
            if (stageDebate.comments.length > 50) stageDebate.comments.shift();
        }
    }
}

function simulateSpectatorVotes() {
    if (Math.random() < 0.45) {
        const votesToAdd = Math.floor(Math.random() * 3) + 1;
        const targetSide = Math.random() < 0.55 ? "A" : "B";
        stageDebate.votes[targetSide] += votesToAdd;
    }
}

// Background stage state loop (runs every second)
setInterval(() => {
    if (stageDebate.status === "debating") {
        if (stageDebate.timer > 0) {
            stageDebate.timer--;
            simulateStageActivity();
        } else {
            // Transition to voting phase
            stageDebate.status = "voting";
            stageDebate.timer = 30; // 30s voting phase
            stageDebate.votes = { A: 0, B: 0 };
            stageDebate.voters = [];
            stageDebate.comments.push({
                name: "SYSTEM",
                text: "Debate timer has expired! Voting phase is now open for 30 seconds.",
                time: new Date().toLocaleTimeString()
            });
        }
    } else if (stageDebate.status === "voting") {
        if (stageDebate.timer > 0) {
            stageDebate.timer--;
            simulateSpectatorVotes();
        } else {
            // End debate, calculate winner
            stageDebate.status = "finished";
            
            const votesA = stageDebate.votes.A;
            const votesB = stageDebate.votes.B;
            let resultText = "";
            
            if (votesA > votesB) {
                stageDebate.winner = "A";
                resultText = `Speaker A (${stageDebate.speakers.A ? stageDebate.speakers.A.name : 'Unknown'}) wins the debate by votes!`;
            } else if (votesB > votesA) {
                stageDebate.winner = "B";
                resultText = `Speaker B (${stageDebate.speakers.B ? stageDebate.speakers.B.name : 'Unknown'}) wins the debate by votes!`;
            } else {
                stageDebate.winner = "draw";
                resultText = "The debate ended in a tie/draw!";
            }
            
            // Add threat/audit log
            const time = new Date().toLocaleTimeString();
            const winLog = {
                server: `Debate Arena`,
                type: "DEBATE_STAGE_RESOLVED",
                badgetype: "badge-verified",
                details: `Pop-up debate resolved. A: ${votesA} votes | B: ${votesB} votes. Outcome: ${resultText}`,
                action: "RESOLVED",
                timestamp: time
            };
            threatLogs.push(winLog);
            if (threatLogs.length > 100) threatLogs.shift();
            
            stageDebate.comments.push({
                name: "SYSTEM",
                text: `Voting closed. ${resultText}`,
                time: new Date().toLocaleTimeString()
            });
        }
    }
}, 1000);

// API GET: Get current stage debate state
app.get('/api/debates/stage', (req, res) => {
    res.json(stageDebate);
});

// API POST: Join the stage debate
app.post('/api/debates/stage/join', (req, res) => {
    const { side, name } = req.body;
    
    if (stageDebate.status !== "idle" && stageDebate.status !== "finished") {
        return res.status(400).json({ error: "Cannot join stage. A debate is currently active." });
    }
    
    if (side !== "A" && side !== "B") {
        return res.status(400).json({ error: "Invalid stage side." });
    }
    
    if (stageDebate.speakers[side]) {
        return res.status(400).json({ error: "Stage slot is already claimed." });
    }
    
    // Check if user is already on the other slot
    const otherSide = side === "A" ? "B" : "A";
    if (stageDebate.speakers[otherSide] && stageDebate.speakers[otherSide].name === name) {
        return res.status(400).json({ error: "You are already occupying the other speaker slot." });
    }
    
    // If we were finished, clean up state when someone joins a new one
    if (stageDebate.status === "finished") {
        stageDebate.status = "idle";
        stageDebate.timer = 600;
        stageDebate.votes = { A: 0, B: 0 };
        stageDebate.winner = null;
        stageDebate.voters = [];
        stageDebate.speakers = { A: null, B: null };
        stageDebate.comments = [];
        stageDebate.id = `stage-${Date.now()}`;
    }
    
    stageDebate.speakers[side] = {
        name: name || "Anonymous Modder",
        streamActive: true,
        tips: 0
    };
    
    stageDebate.spectatorsCount = Math.max(stageDebate.spectatorsCount, 5);
    
    stageDebate.comments.push({
        name: "SYSTEM",
        text: `@${name || 'Anonymous'} went live on Speaker ${side} Stage!`,
        time: new Date().toLocaleTimeString()
    });
    
    console.log(`[🎙️ Stage] ${name} joined Speaker ${side} slot.`);
    
    res.json(stageDebate);
});

// API POST: Start the debate
app.post('/api/debates/stage/start', (req, res) => {
    if (stageDebate.status !== "idle") {
        return res.status(400).json({ error: "Debate is already running or voting." });
    }
    
    if (!stageDebate.speakers.A || !stageDebate.speakers.B) {
        return res.status(400).json({ error: "Both Speaker slots must be occupied before starting." });
    }
    
    stageDebate.status = "debating";
    stageDebate.timer = 600; // 10 minutes
    stageDebate.votes = { A: 0, B: 0 };
    stageDebate.voters = [];
    stageDebate.winner = null;
    
    stageDebate.comments.push({
        name: "SYSTEM",
        text: "The stage is LIVE! Both speakers have 10 minutes to debate the motion.",
        time: new Date().toLocaleTimeString()
    });
    
    console.log(`[🎙️ Stage] Debate started between @${stageDebate.speakers.A.name} and @${stageDebate.speakers.B.name}`);
    res.json(stageDebate);
});

// API POST: Leave the stage debate
app.post('/api/debates/stage/leave', (req, res) => {
    const { side, name } = req.body;
    
    if (!stageDebate.speakers[side] || stageDebate.speakers[side].name !== name) {
        return res.status(400).json({ error: "You are not occupying this speaker slot." });
    }
    
    stageDebate.speakers[side] = null;
    stageDebate.comments.push({
        name: "SYSTEM",
        text: `@${name} left the stage.`,
        time: new Date().toLocaleTimeString()
    });
    
    // If a speaker leaves, reset back to idle if it was debating
    if (stageDebate.status === "debating") {
        stageDebate.status = "idle";
        stageDebate.timer = 600;
        stageDebate.comments.push({
            name: "SYSTEM",
            text: "Debate interrupted. Resetting stage back to waiting.",
            time: new Date().toLocaleTimeString()
        });
    }
    
    console.log(`[🎙️ Stage] ${name} left Speaker ${side} slot.`);
    res.json(stageDebate);
});

// API POST: Tip a speaker
app.post('/api/debates/stage/tip', (req, res) => {
    const { side, amount } = req.body;
    const tipAmt = parseFloat(amount) || 1.0;
    const time = new Date().toLocaleTimeString();
    
    if (globalDevCoinBalance < tipAmt) {
        return res.status(400).json({ error: `Insufficient DEVC balance. Tipping requires ${tipAmt.toFixed(2)} DEVC.` });
    }
    
    const targetSpeaker = stageDebate.speakers[side];
    if (!targetSpeaker) {
        return res.status(400).json({ error: "No speaker active on this side to tip." });
    }
    
    // Deduct tip from wallet
    globalDevCoinBalance = parseFloat((globalDevCoinBalance - tipAmt).toFixed(6));
    
    // Trigger AMM sell pressure
    executeAmmTrade(tipAmt, 'sell');
    
    targetSpeaker.tips = parseFloat((targetSpeaker.tips + tipAmt).toFixed(2));
    
    stageDebate.comments.push({
        name: "SYSTEM",
        text: `@modder_Sean tipped @${targetSpeaker.name} ${tipAmt.toFixed(2)} DEVC!`,
        time: new Date().toLocaleTimeString()
    });
    
    const tipLog = {
        server: `Debate Arena`,
        type: "DEBATE_STAGE_TIP",
        badgetype: "badge-verified",
        details: `Operator "modder_Sean" tipped Speaker ${side} (@${targetSpeaker.name}) ${tipAmt.toFixed(2)} DEVC. AMM pressure logged.`,
        action: "TIPPED",
        timestamp: time
    };
    threatLogs.push(tipLog);
    if (threatLogs.length > 100) threatLogs.shift();
    
    console.log(`[🎙️ Stage] modder_Sean tipped Speaker ${side} (${targetSpeaker.name}) ${tipAmt} DEVC.`);
    
    res.json({ status: "TIPPED", balance: globalDevCoinBalance, devcPrice: getDevcPrice(), stage: stageDebate });
});

// API POST: Send a comment
app.post('/api/debates/stage/comment', (req, res) => {
    const { name, text } = req.body;
    if (!text) return res.status(400).json({ error: "Comment text cannot be empty." });
    
    stageDebate.comments.push({
        name: name || "modder_Sean",
        text: text.substring(0, 100),
        time: new Date().toLocaleTimeString()
    });
    if (stageDebate.comments.length > 50) stageDebate.comments.shift();
    
    res.json(stageDebate);
});

// API POST: Cast winner vote
app.post('/api/debates/stage/vote', (req, res) => {
    const { side, name } = req.body;
    
    if (stageDebate.status !== "voting") {
        return res.status(400).json({ error: "Voting is not currently active." });
    }
    
    if (side !== "A" && side !== "B") {
        return res.status(400).json({ error: "Invalid vote target." });
    }
    
    if (stageDebate.voters.includes(name)) {
        return res.status(400).json({ error: "You have already cast a vote for this debate." });
    }
    
    stageDebate.votes[side]++;
    stageDebate.voters.push(name);
    
    stageDebate.comments.push({
        name: "SYSTEM",
        text: `@${name} cast a vote for Speaker ${side}!`,
        time: new Date().toLocaleTimeString()
    });
    
    res.json(stageDebate);
});

// API POST: Skip debate clock (Developer bypass for quick testing)
app.post('/api/debates/stage/skip', (req, res) => {
    if (stageDebate.status === "debating") {
        stageDebate.timer = 0; // expires debate, triggers voting
        console.log(`[🎙️ Stage] Developer skipped debate countdown clock.`);
        res.json({ status: "SKIPPED", stage: stageDebate });
    } else if (stageDebate.status === "voting") {
        stageDebate.timer = 0; // expires voting, triggers resolution
        console.log(`[🎙️ Stage] Developer skipped voting countdown clock.`);
        res.json({ status: "SKIPPED", stage: stageDebate });
    } else {
        res.status(400).json({ error: "Debate is not active." });
    }
});

// API POST: Reset stage debate (Admin bypass / reset)
app.post('/api/debates/stage/reset', (req, res) => {
    stageDebate = {
        id: `stage-${Date.now()}`,
        status: "idle",
        timer: 600,
        speakers: { A: null, B: null },
        spectatorsCount: 0,
        comments: [],
        votes: { A: 0, B: 0 },
        winner: null,
        voters: []
    };
    
    stageDebate.comments.push({
        name: "SYSTEM",
        text: "The debate stage has been manually reset by administration.",
        time: new Date().toLocaleTimeString()
    });
    
    console.log(`[🎙️ Stage] Debate stage has been reset.`);
    res.json(stageDebate);
});

// API: Retrieve active server telemetry logs for the dashboard
app.get('/api/threats', (req, res) => {
    res.json(threatLogs);
});

// API: Retrieve Bitlanta Crypto Signals Feed (Secured by API Key)
app.get('/api/bitlanta/signals', (req, res) => {
    const authHeader = req.headers['authorization'];
    const expectedKey = 'Bearer 6uhuty4ejl9a8odk6r98di1n0uldog9d7kb0yt57gqw2qyumaknmcxldmwxp1pvu';

    if (!authHeader || authHeader !== expectedKey) {
        console.log(`[❌ Bitlanta API] Unauthorized access attempt. Header: ${authHeader || 'None'}`);
        return res.status(401).json({ error: "Unauthorized: Invalid or missing Bitlanta API key authorization handshake." });
    }

    // Generate slightly fluctuating prices for realism
    const btcPrice = (98420.50 + Math.sin(Date.now() / 10000) * 450.00 + Math.random() * 5.00).toFixed(2);
    const ethPrice = (3620.15 + Math.cos(Date.now() / 8000) * 18.00 + Math.random() * 0.45).toFixed(2);
    
    const signals = [
        {
            pair: "DEVC/USD",
            name: "MassDev DevCoin",
            price: `$${getDevcPrice().toFixed(2)} USD`,
            rate: `${globalDevCoinBalance.toFixed(2)} DEVC`,
            action: "STRONG BUY",
            actionClass: "signal-strong-buy",
            confidence: "98.7%",
            indicators: "Biometric Proof-of-Humanity mining speed at historical highs. Staking vault enclave locks rising.",
            timestamp: "Live Feed"
        },
        {
            pair: "BTC/USD",
            name: "Bitcoin Core",
            price: `$${parseFloat(btcPrice).toLocaleString()} USD`,
            rate: "1.00 BTC",
            action: "HOLD",
            actionClass: "signal-hold",
            confidence: "84.3%",
            indicators: "Order book density building at $98k support gates. High-frequency neural arbitrage index neutral.",
            timestamp: "2 mins ago"
        },
        {
            pair: "ETH/USD",
            name: "Ethereum Smart Contract",
            price: `$${parseFloat(ethPrice).toLocaleString()} USD`,
            rate: "1.00 ETH",
            action: "BUY",
            actionClass: "signal-buy",
            confidence: "91.5%",
            indicators: "Smart contract deployment volumes spiking. Gas consumption models indicate massive dApp activity.",
            timestamp: "4 mins ago"
        },
        {
            pair: "RST/DEVC",
            name: "MassDev Prosperity Shares",
            price: "Compounding APY",
            rate: "Governance Token",
            action: "STRONG BUY",
            actionClass: "signal-strong-buy",
            confidence: "95.4%",
            indicators: "Sovereign node buyouts and Logistics drone taxi commissions locking circulating coin liquidity.",
            timestamp: "Live Feed"
        }
    ];

    res.status(200).json({ status: "AUTHENTICATED", signals });
});

// ==================================================
// Dedicated Servers & MassDev TV Media Section
// ==================================================

// In-memory Dedicated Servers Registry
const registeredServers = [
    {
        id: "srv-1",
        name: "Silicon Valley CS2 Arena #1",
        game: "cs2",
        ip: "127.0.0.1",
        port: 27015,
        status: "Online",
        players: "12/20",
        ping: "14ms",
        owner: "modder_Sean"
    }
];

// In-memory Media Videos
const mediaVideos = [
    {
        id: "v-1",
        title: "CS2 Spline Trajectory Aimbot Detection Tutorial",
        author: "modder_Sean",
        desc: "A walkthrough on identifying sub-tick mouse movement spline interpolation. We analyze raw driver event packages to detect mathematical aimbots and CV overlays.",
        category: "tutorials",
        views: 1240,
        likes: 42,
        uploadTime: "3 days ago",
        comments: [
            { author: "c_ninja", text: "Incredibly useful math on the mouse movement derivatives. Thanks!" },
            { author: "hardware_hacker", text: "Nice! Does this run directly inside the kernel driver hook?" }
        ]
    },
    {
        id: "v-2",
        title: "Arma Reforger anti-cheat protection bypass & veto highlights",
        author: "res_builder_x",
        desc: "Watch how our client web shield blocks a live injection script and forces a hardware PPG verification flow. This is real combat anti-cheat.",
        category: "highlights",
        views: 840,
        likes: 19,
        uploadTime: "1 week ago",
        comments: [
            { author: "Cfx_Guru", text: "The PPG response telemetry graph spike was hilarious." }
        ]
    },
    {
        id: "v-3",
        title: "FiveM Arena Match - Team Alpha vs Team Omega (10 DEVC Stake)",
        author: "Cfx_Guru",
        desc: "Match highlights from the latest ranked scrim. Watch modder_Sean secure the final victory via superior map routing.",
        category: "scrims",
        views: 520,
        likes: 12,
        uploadTime: "2 weeks ago",
        comments: []
    }
];

// Dedicated Servers APIs
app.get('/api/arena/servers', (req, res) => {
    res.json(registeredServers);
});

app.post('/api/arena/servers', (req, res) => {
    const { name, game, ip, port } = req.body;
    if (!name || !game || !ip || !port) {
        return res.status(400).json({ error: "Missing server parameters." });
    }
    const newServer = {
        id: `srv-${Date.now()}`,
        name: name,
        game: game,
        ip: ip,
        port: parseInt(port),
        status: "Online",
        players: `${Math.floor(Math.random() * 5)}/${game === 'cs2' ? 20 : 32}`,
        ping: `${Math.floor(10 + Math.random() * 40)}ms`,
        owner: "modder_Sean"
    };
    registeredServers.push(newServer);
    
    // Add threat/telemetry log
    const time = new Date().toLocaleTimeString();
    threatLogs.push({
        server: name,
        type: "SERVER_REGISTERED",
        badgetype: "badge-verified",
        details: `Dedicated game server registered: ${game.toUpperCase()} at ${ip}:${port}`,
        action: "ONLINE",
        timestamp: time
    });
    
    res.status(200).json({ status: "REGISTERED", server: newServer });
});

// Media/Video Section APIs
app.get('/api/media/videos', (req, res) => {
    res.json({
        balance: globalDevCoinBalance,
        devcPrice: getDevcPrice(),
        videos: mediaVideos
    });
});

app.post('/api/media/upload', (req, res) => {
    const { title, category, desc } = req.body;
    if (!title || !category || !desc) {
        return res.status(400).json({ error: "Missing video parameters." });
    }
    
    // Reward uploading with 0.1 DEVC
    globalDevCoinBalance = parseFloat((globalDevCoinBalance + 0.1).toFixed(2));
    executeAmmTrade(0.1, 'sell');
    
    const time = new Date().toLocaleTimeString();
    const newVideo = {
        id: `v-${Date.now()}`,
        title: title,
        author: "modder_Sean",
        desc: desc,
        category: category,
        views: 1,
        likes: 0,
        uploadTime: "Just now",
        comments: []
    };
    
    mediaVideos.unshift(newVideo);
    
    // Add threat/ledger log
    threatLogs.push({
        server: "MassDev TV",
        type: "VIDEO_UPLOADED",
        badgetype: "badge-verified",
        details: `Video uploaded: "${title}" by modder_Sean. Rewarded +0.1 DEVC.`,
        action: "PUBLISHED",
        timestamp: time
    });
    
    res.json({
        status: "UPLOADED",
        balance: globalDevCoinBalance,
        devcPrice: getDevcPrice(),
        video: newVideo
    });
});

app.post('/api/media/videos/:id/like', (req, res) => {
    const { id } = req.params;
    const video = mediaVideos.find(v => v.id === id);
    if (!video) {
        return res.status(404).json({ error: "Video not found" });
    }
    video.likes++;
    res.json({ status: "LIKED", likes: video.likes });
});

app.post('/api/media/videos/:id/comment', (req, res) => {
    const { id } = req.params;
    const { text, author } = req.body;
    if (!text) {
        return res.status(400).json({ error: "Comment text is required." });
    }
    const video = mediaVideos.find(v => v.id === id);
    if (!video) {
        return res.status(404).json({ error: "Video not found" });
    }
    const newComment = {
        author: author || "modder_Sean",
        text: text
    };
    video.comments.push(newComment);
    res.json({ status: "COMMENTED", comments: video.comments });
});

// Fallback to index.html for Single Page App routing
app.get('*', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

app.listen(PORT, () => {
    console.log(`==================================================`);
    console.log(`🔒 MassDev Human Hub Server running!`);
    console.log(`🌐 Dashboard: http://localhost:${PORT}`);
    console.log(`🛡️ Monitoring state: ARMED & ANALYZING TELEMETRY`);
    console.log(`==================================================`);
});
