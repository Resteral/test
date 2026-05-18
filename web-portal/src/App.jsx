import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  Shield, Zap, Database, Globe, Lock, Crosshair, 
  Package, Cpu, Ghost, Layers, Map as MapIcon, 
  ChevronRight, Activity, Wallet, Hammer, FlaskConical,
  Truck, Search, Radio, Terminal, Sparkles, UserCheck,
  RefreshCw, Wifi, WifiOff, Moon, Pipette, FileText, Flame, Droplet, BookOpen, X, AlertTriangle, Camera, VideoOff
} from 'lucide-react';
import { supabase } from './lib/supabase';
import './index.css';

// EXHAUSTIVE Tactical Items Catalog
const cityItems = [
  {
    name: "heavy_drill",
    label: "Heavy Thermal Drill",
    category: "Breaching & Cyber",
    rarity: "Epic",
    img: "/assets/images/heavy_drill_1779055922590.png",
    usage: "Breaches ATMs, commercial register vaults, and heavy steel doors through a synchronized kinetic thermal cutting sequence.",
    stats: { "Heat Output": "3200°C", "Core Power": "2.4 kW", "Cycle Duration": "45s" }
  },
  {
    name: "glass_cutter",
    label: "Industrial Glass Cutter",
    category: "Breaching & Cyber",
    rarity: "Rare",
    img: "/assets/images/glass_cutter_1779055909146.png",
    usage: "Bypasses museum-grade acoustic protective jewelry display cases without triggering local alarm grid safety protocols.",
    stats: { "Diamond Hardness": "10 Mohs", "Precision Shift": "±0.02mm", "Silenced Coeff": "98%" }
  },
  {
    name: "decryptor_card",
    label: "Crypto Decryptor Card",
    category: "Breaching & Cyber",
    rarity: "Epic",
    img: "/assets/images/decryptor_card_1779055896217.png",
    usage: "Bypasses high-tier electronic deadbolts and security door lock panels inside safehouses and private gang warehouses.",
    stats: { "Cryptic Length": "4096-bit", "Breach Efficiency": "95%", "Usage Limits": "1 Charge" }
  },
  {
    name: "hacking_usb",
    label: "Exploit Hacking USB",
    category: "Breaching & Cyber",
    rarity: "Nexus",
    img: "/assets/images/hacking_usb_1779055934945.png",
    usage: "Injected into power junction boxes to disable city CCTV cameras, override safe codes, or breach private servers.",
    stats: { "Intrusion Time": "30s", "Alert Suppression": "99.2%", "Vulnerability Code": "CVE-2026" }
  },
  {
    name: "neural_crystal",
    label: "Pure Neural Crystal",
    category: "Mystic & Ritual",
    rarity: "Nexus",
    img: "/assets/images/neural_crystal_1779056045224.png",
    usage: "Dense molecular crystalline lattice used to fuel mystic alchemical table operations and power experimental dark-web electronics.",
    stats: { "Resonance Freq": "942.8 GHz", "Conductivity Coeff": "12.4x", "Purity Grade": "99.98%" }
  },
  {
    name: "obsidian_fragment",
    label: "Dark Obsidian Fragment",
    category: "Mystic & Ritual",
    rarity: "Epic",
    img: "/assets/images/obsidian_fragment_1779056033150.png",
    usage: "Sharp, high-resonance shard used in ancient shadow grimoire rites and to craft custom weapon chains.",
    stats: { "Fracture Strength": "850 MPa", "Phase Absorption": "94%", "Refractive Index": "2.42" }
  },
  {
    name: "titanium_ore",
    label: "Unrefined Titanium Ore",
    category: "Industrial & Logistics",
    rarity: "Rare",
    img: "/assets/images/titanium_ore_1779056019130.png",
    usage: "Extracted from quarry deposits using industrial drills, used as the primary structural ingredient for crafting drills and safes.",
    stats: { "Density": "4.50 g/cm³", "Yield Strengths": "140,000 psi", "Melt Threshold": "1668°C" }
  },
  {
    name: "tactical_backpack",
    label: "Spectre Tactical Backpack",
    category: "Industrial & Logistics",
    rarity: "Rare",
    img: "/assets/images/tactical_backpack_1779046086156.png",
    usage: "Equip to gain major weight capacity expansions, featuring reinforced modular backing for heavy equipment carrying.",
    stats: { "Extended Volume": "75 Liters", "Ballistic Rating": "Level IIIA", "Weight Dampening": "-35%" }
  },
  {
    name: "crafting_bench",
    label: "Armory Crafting Bench",
    category: "Industrial & Logistics",
    rarity: "Epic",
    img: "/assets/images/crafting_bench_1779045795085.png",
    usage: "Deployable warehouse crafting prop. Allows Cell members to assemble firearms, suppressors, scopes, and locks from unrefined materials.",
    stats: { "Station Level": "Tier 3", "Power Draw": "1.2 kW", "Sync Latency": "Realtime" }
  },
  {
    name: "bitcoin_miner",
    label: "V2 Bitcoin Miner Prop",
    category: "Industrial & Logistics",
    rarity: "Nexus",
    img: "/assets/images/bitcoin_miner_1779045806735.png",
    usage: "Deployable warehouse server rack that passively hashes and mines Bitcoin (BTC) into your crypto wallet. Vulnerable to server hacking.",
    stats: { "Hashrate Core": "180 TH/s", "Cooling Grid": "Liquid Nitrogen", "Mining Yield": "Variable" }
  },
  {
    name: "money_laundry_machine",
    label: "Chemical Money Laundry Unit",
    category: "Industrial & Logistics",
    rarity: "Epic",
    img: "/assets/images/money_laundry_machine_1779045832777.png",
    usage: "Deployable warehouse prop that washes dye-marked and stained bills into clean usable cash for a small commission fee.",
    stats: { "Batch Capacity": "$50,000", "Launder Rate": "85% Clean", "Cycle Delay": "180s" }
  },
  {
    name: "drug_table",
    label: "Industrial Synthesis Table",
    category: "Industrial & Logistics",
    rarity: "Epic",
    img: "/assets/images/drug_table_1779045818034.png",
    usage: "Deployable chemical table used to cook bulk ingredients into baggies of Cocaine, Methamphetamine, and Weed.",
    stats: { "Refinery Purity": "94.5%", "Vessel Temp": "185°C", "Cooking Time": "120s" }
  },
  {
    name: "weed_baggy",
    label: "Ziploc Weed Baggy",
    category: "Street Narcotics",
    rarity: "Common",
    img: "/assets/images/media__1779045409313.png",
    usage: "Standard street-tier narcotic. Ingesting joints alleviates active stress levels and provides a minor stamina regeneration buff.",
    stats: { "THC Level": "28%", "Stress Decay": "-15%", "Duration": "60s" }
  },
  {
    name: "coke_small",
    label: "Stimulant Cocaine Pouch",
    category: "Street Narcotics",
    rarity: "Rare",
    img: "/assets/images/media__1779044998466.png",
    usage: "Fast-acting stimulant. Consuming grants immediate adrenaline rush, multiplying movement speed and removing recoil sway.",
    stats: { "Purity rating": "88.2%", "Speed Multiplier": "+20%", "Duration": "90s" }
  },
  {
    name: "meth_pouch",
    label: "Purity Meth Pouch",
    category: "Street Narcotics",
    rarity: "Rare",
    img: "/assets/images/media__1779044982282.png",
    usage: "Refined synthetic meth pouch. Grants high-level health regeneration and heavy damage reduction buffs.",
    stats: { "Synthetic Yield": "92%", "Regen Rating": "+4HP/s", "Duration": "120s" }
  },
  {
    name: "ransom_drug",
    label: "Ransom Pure Specimen",
    category: "Street Narcotics",
    rarity: "Nexus",
    img: "/assets/images/media__1779057101296.png",
    usage: "The gold standard of illegal synthetic products. Negotiated only at corner spots using Blood Money wrappers. Offers massive payouts.",
    stats: { "Chemical Integrity": "100%", "Reputation Yield": "+5 XP", "Market Value": "$600 Base" }
  },
  {
    name: "blood_money",
    label: "Blood Money Wrapper",
    category: "Street Narcotics",
    rarity: "Rare",
    img: "/assets/images/media__1779056627850.png",
    usage: "High-grade currency wrapping used to certify and pack high-value Syndicate drugs for transaction clearance.",
    stats: { "Paper Quality": "Acid-Free", "Authentication": "RFID-Chipped", "Security Tier": "Class-A" }
  },
  {
    name: "weapon_crowbar",
    label: "Standard Utility Crowbar",
    category: "Breaching & Cyber",
    rarity: "Common",
    img: "/assets/images/crowbar.png",
    usage: "Heavy iron prying tool. Used to pry open basic wooden crates, smash luxury display panels, and perform silent entries.",
    stats: { "Prying Speed": "+0%", "Weight": "2.0 kg", "Material": "Iron Core" }
  },
  {
    name: "heavy_crowbar",
    label: "Heavy Carbon Steel Crowbar",
    category: "Breaching & Cyber",
    rarity: "Rare",
    img: "/assets/images/heavy_crowbar.png",
    usage: "Reinforced carbon-steel prying tool. Grants a passive +20% faster breaching speed during smuggling and crate prying runs.",
    stats: { "Prying Speed": "+20%", "Weight": "3.0 kg", "Material": "Carbon Steel" }
  },
  {
    name: "titanium_crowbar",
    label: "Titanium Tactical Crowbar",
    category: "Breaching & Cyber",
    rarity: "Epic",
    img: "/assets/images/titanium_crowbar.png",
    usage: "Indestructible titanium compound pry tool. Grants +40% faster breaching speeds and double loot yield extractions from high-tier crates.",
    stats: { "Breaching Speed": "+40%", "Yield Multiplier": "2.0x Payout", "Durability": "Indestructible" }
  }
];

// EXHAUSTIVE Feature Data from server.cfg
const cityCategories = [
  {
    title: "Criminal Enterprises",
    icon: <Shield className="w-5 h-5" />,
    color: "text-red-400",
    features: [
      { name: "The Ghost (Black Market)", items: ["Dynamic Tracking", "Encrypted Comms", "Laundered Currency", "Rare Acquisitions"] },
      { name: "Heist Ecosystem", items: ["Vangelico Heist", "Armored Robbery", "Easy Robbery", "Jewelry System"] },
      { name: "Territory Control", items: ["Turf Elite", "Business Warfare", "Spraypaint Tagging", "Front-Door Dealing"] },
      { name: "Intrusion & Theft", items: ["House Break-ins", "USB Exploits", "CCTV Sabotage", "Safe Cracking"] }
    ]
  },
  {
    title: "Technical Operations",
    icon: <Cpu className="w-5 h-5" />,
    color: "text-cyan-400",
    features: [
      { name: "Network Exploits", items: ["Hacker OS", "Electronic Locks", "Card Hacking", "Market Intel"] },
      { name: "Tactical Hub", items: ["Oasis Tactical Core", "Squads", "Underground App", "Messenger"] },
      { name: "Drone Logistics", items: ["Drone Delivery", "Supply Drops", "Remote Surveillance"] },
      { name: "Infrastructure", items: ["Web Bridge", "Debug Suite", "Leaderboard Sync", "CCTV Network"] }
    ]
  },
  {
    title: "Industrial & Labor",
    icon: <Hammer className="w-5 h-5" />,
    color: "text-amber-400",
    features: [
      { name: "Resource Gathering", items: ["Mining", "Forestry", "Agriculture", "Livestock Harvesting"] },
      { name: "Manufacturing", items: ["Weapon Manuf", "Crafting Bench", "Tailor Elite"] },
      { name: "Service Industry", items: ["Cooking Elite", "Job Cleaner", "Waste Management"] },
      { name: "Economics", items: ["Banking Elite", "Money Laundry", "Bitcoin Miner", "Warehouse Shells"] }
    ]
  },
  {
    title: "Lifestyle & Mystic",
    icon: <Sparkles className="w-5 h-5" />,
    color: "text-purple-400",
    features: [
      { name: "Alchemical Lab", items: ["Alchemy Synthesis", "Shadow Rites", "Elixir Brewing", "Mystic Herbs"] },
      { name: "High Society", items: ["Executive Housing", "Luxury Boutique", "Elite Store", "Beauty Elite"] },
      { name: "Collectibles", items: ["Pokemon Cards", "Luxury Watches", "Custom Chains"] },
      { name: "The Unexplained", items: ["Mystic Quests", "Multiversal Puzzles", "Black Sites"] }
    ]
  }
];

const protocolData = [
  {
    title: "Livestock & Agriculture",
    desc: "Harvest raw materials from deployed animals and crops to fuel the culinary economy.",
    icon: <Database className="w-6 h-6 text-green-400" />,
    color: "border-green-400/30",
    headerColor: "text-green-400",
    steps: [
      { name: "Deploy Livestock", text: "Purchase animal bait and use it via ox_inventory to spawn a cow or chicken (max 2 cows/3 chickens per player)." },
      { name: "Harvesting Beef/Chicken", text: "Equip a combat knife and use the 'Target' menu (Alt/Eye) on the animal to harvest raw meat." },
      { name: "Milking / Egg Collection", text: "Use an Empty Bucket on a live cow to gather Milk, or search chicken coops for Fresh Eggs." }
    ],
    items: ["Combat Knife", "Empty Bucket", "Animal Bait"]
  },
  {
    title: "Culinary Operations",
    desc: "Convert raw agricultural goods into high-tier meals using restaurant stoves.",
    icon: <Flame className="w-6 h-6 text-orange-400" />,
    color: "border-orange-400/30",
    headerColor: "text-orange-400",
    steps: [
      { name: "Locate a Stove", text: "Head to any major restaurant (e.g., Burgershot) and approach the kitchen grills." },
      { name: "Access Crafting", text: "Use the Target menu to open the Culinary Station." },
      { name: "Cook Gourmet Burger", text: "Requires: 1x Raw Beef, 1x Bread. Grants major stamina and hunger regeneration." },
      { name: "Cook Fried Chicken", text: "Requires: 1x Raw Chicken, 1x Flour. Grants moderate health boost." }
    ],
    items: ["Raw Beef", "Raw Chicken", "Bread", "Flour"]
  },
  {
    title: "POS & Business Invoicing",
    desc: "Process payments securely using the new Point of Sale system.",
    icon: <Wallet className="w-6 h-6 text-yellow-400" />,
    color: "border-yellow-400/30",
    headerColor: "text-yellow-400",
    steps: [
      { name: "Open Register", text: "Employees can use the Target menu on any cash register to open the POS system." },
      { name: "Issue Invoice", text: "Enter the customer's Server ID, amount, and reason. This sends a direct prompt to their screen." },
      { name: "Customer Payment", text: "The customer will receive an ox_lib dialog asking them to Confirm or Reject the charge." }
    ],
    items: ["Business Whitelist", "Customer Server ID"]
  },
  {
    title: "Advanced O.B.D Mechanics",
    desc: "A fully custom, dynamic vehicle degradation and repair system replacing standard mechanic loops.",
    icon: <Hammer className="w-6 h-6 text-cyan-400" />,
    color: "border-cyan-400/30",
    headerColor: "text-cyan-400",
    steps: [
      { name: "Vehicle Degradation", text: "As you drive, your vehicle's Motor Oil, Transmission, Brakes, and Radiator dynamically degrade based on RPM and Speed." },
      { name: "O.B.D Diagnostics", text: "Mechanics can use the O.B.D Tablet item to project a Sci-Fi wireframe over the vehicle and inspect precise part health." },
      { name: "Interactive Repairs", text: "Mechanics must target specific broken nodes (like the Transmission) and initiate repairs using physical items like Transmission Parts or Motor Oil." }
    ],
    items: ["O.B.D Tablet", "Motor Oil", "Transmission Parts", "Brake Pads"]
  },
  {
    title: "The Vault (Consignment)",
    desc: "An automated, high-stakes Pawn Shop network for the criminal underworld.",
    icon: <Database className="w-6 h-6 text-purple-400" />,
    color: "border-purple-400/30",
    headerColor: "text-purple-400",
    steps: [
      { name: "List Illicit Goods", text: "Access the broker NPC and list high-value items on the global market." },
      { name: "Automated Commission", text: "The Vault automatically takes a 15% commission fee on all successful sales." },
      { name: "Claim Profits", text: "Once an operative buys your item, return to The Vault to securely claim your laundered cash." }
    ],
    items: ["High-Value Loot", "Consignment Fee"]
  }
];

const dossierDetails = {
  "Dynamic Tracking": { req: "GPS Tracker", desc: "Attach to high-value vehicles to stream live coordinates directly to your tactical hub." },
  "Encrypted Comms": { req: "Encrypted Radio", desc: "Tune into hidden frequencies to communicate securely without law enforcement interception." },
  "Laundered Currency": { req: "Marked Bills", desc: "Take marked bills to The Ghost in the industrial district to exchange them for clean, usable cash." },
  "Rare Acquisitions": { req: "Crypto", desc: "Purchase experimental high-tier weapons and tools directly from the Dark Web marketplace." },
  "Vangelico Heist": { req: "Blowtorch, Thermal Charge", desc: "Breach the jewelry store ventilation, disable the alarm panels, and smash the cases." },
  "Armored Robbery": { req: "C4 Explosive", desc: "Ambush the moving armored transport, eliminate the guards, and blow the back doors." },
  "Easy Robbery": { req: "Lockpick", desc: "Crack the safes in local convenience stores for a quick payout and moderate heat." },
  "Jewelry System": { req: "Raw Gems", desc: "Melt down stolen jewelry into raw components for high-level crafting." },
  "Drug Lab Pro": { req: "Methylamine", desc: "Cook high-purity methamphetamine in hidden underground laboratories. Requires constant temperature monitoring." },
  "Weed Rolling": { req: "Weed Bud, Rolling Paper", desc: "Process harvested cannabis into joints. Consuming grants temporary armor regeneration." },
  "Drug Selling": { req: "Packaged Narcotics", desc: "Distribute your product to corner NPCs. Be ready to run if they alert the authorities." },
  "Smuggling Ops": { req: "Boat/Plane", desc: "Transport bulk shipments of illegal goods across the state border to foreign buyers." },
  "Turf Elite": { req: "Gang Whitelist", desc: "Capture territory zones to increase your gang's passive income and influence." },
  "Business Warfare": { req: "Property Deed", desc: "Purchase commercial businesses. Rival gangs can raise your Threat Level, but doing so instantly flags the aggressors with a wanted warrant in the Underground App." },
  "Spraypaint Tagging": { req: "Spraypaint Can", desc: "If a business has a Threat Level > 1, rivals can spraypaint ANY custom image on the front as disrespect. This guarantees a high-level gang warrant." },
  "Front-Door Dealing": { req: "Packaged Drugs", desc: "Selling drugs directly in front of a rival's tagged business grants massive bonus reputation." },
  "House Break-ins": { req: "Encrypted USB", desc: "Locate player-owned houses. If the electronic locks are vulnerable, plug in a USB to initiate the hacking sequence and break in." },
  "CCTV Sabotage": { req: "Encrypted USB", desc: "Use an exploit drive on a camera's power box to instantly cut the feed to the owner's web portal." },
  "Safe Cracking": { req: "Stethoscope", desc: "Once inside a rival's house, manually crack their physical safe to steal their stored weapons and cash." },
  "Hacker OS": { req: "Hacking Laptop", desc: "Connect to secure networks to disable security cameras or unlock electronic doors." },
  "Electronic Locks": { req: "Keycard", desc: "Install high-tier electronic deadbolts on your properties to prevent USB exploits." },
  "Card Hacking": { req: "Skimmer", desc: "Clone credit cards from unsuspecting targets to drain their bank accounts." },
  "Market Intel": { req: "VPN Access", desc: "View live fluctuations in the illegal goods market to sell your product at peak prices." },
  "Oasis Tactical Core": { req: "Tactical Device", desc: "Access the main UI interface for all squads, missions, and biological telemetry." },
  "Squads": { req: "None", desc: "Create a tactical squad, invite members, and share live map pings and health statuses." },
  "Underground App": { req: "Tactical Phone", desc: "A dark-web police scanner on your phone. Tracks all active gang warrants, hit contracts, and groups that have threatened local businesses." },
  "Messenger": { req: "Encrypted Phone", desc: "Send secure, untraceable text messages to other operatives in the city." },
  "Drone Delivery": { req: "Drone Remote", desc: "Call in an autonomous drone to deliver emergency supplies or illegal drops to your location." },
  "Supply Drops": { req: "Flare Gun", desc: "Signal a high-altitude cargo drop containing heavy weapons. Expect heavy resistance." },
  "Remote Surveillance": { req: "Camera Feed", desc: "Access the city's CCTV network to scout locations before hitting them." },
  "Web Bridge": { req: "None", desc: "Synchronizes your in-game status directly with this web portal." },
  "Debug Suite": { req: "Admin Access", desc: "Developer tools to monitor server performance, entity counts, and network latency." },
  "Leaderboard Sync": { req: "None", desc: "Tracks your global ranking in kills, heists completed, and total wealth." },
  "Mining": { req: "Pickaxe", desc: "Strike rock deposits in the quarry to extract unrefined ores and rare minerals." },
  "Forestry": { req: "Chainsaw", desc: "Cut down marked trees in the northern forests to harvest timber logs." },
  "Agriculture": { req: "Seeds, Water", desc: "Plant crops in fertile soil, water them, and wait for them to fully grow before harvesting." },
  "Livestock Harvesting": { req: "Combat Knife", desc: "Deploy animal bait, then harvest meat or use buckets for milk." },
  "Weapon Manuf": { req: "Metal Scrap, Blueprints", desc: "Assemble firearms at a weapons workbench using raw industrial materials." },
  "Crafting NUI": { req: "Workbench", desc: "Access the general crafting interface to build tools, attachments, and utility items." },
  "Tailor Elite": { req: "Fabric", desc: "Sew custom designer clothing and tactical gear with unique stat bonuses." },
  "Cooking Elite": { req: "Stove, Ingredients", desc: "Prepare high-tier meals that provide long-lasting buffs to health and stamina." },
  "Job Cleaner": { req: "Mop, Trash Bag", desc: "Accept sanitation contracts to clean up the city. A great legal starting job." },
  "Waste Management": { req: "Garbage Truck", desc: "Drive the collection routes. Occasionally find discarded valuables in the trash." },
  "Banking Elite": { req: "Bank Account", desc: "Manage your finances, transfer funds, and secure your wealth from robberies." },
  "Auction House": { req: "None", desc: "Bid on rare vehicles, seized properties, and exclusive items in a live player market." },
  "Bitcoin Miner": { req: "Bitcoin Miner Prop", desc: "Passively generate BTC when placed in a warehouse. Vulnerable to USB exploits from rival operatives." },
  "Money Laundry": { req: "Laundry Machine Prop", desc: "Instantly wash marked bills into clean cash for a 15% fee. High heat generation." },
  "Drug Table": { req: "Drug Lab Prop", desc: "Process bulk raw ingredients into packaged narcotics. Must be deployed inside a warehouse." },
  "Crafting Bench": { req: "Crafting Prop", desc: "Access the Armory Workbench UI to craft weapon blueprints and attach suppressors, optics, and extended mags." },
  "Warehouse Shells": { req: "Purchase Fee", desc: "Buy dynamic warehouse spaces to store heavy props. Set access to individual or full Cell Group." },
  "CCTV Network": { req: "Security Camera", desc: "Monitor your warehouse remotely via the Nexus Portal. Can be sabotaged using Tier 1-3 Hacking USBs." },
  "Pawn Shop": { req: "Items", desc: "Access The Vault to consign items. Other players can buy them, and you claim the cash minus a 15% fee." },
  "Mechanic Tablet": { req: "Mechanic Job", desc: "Use the O.B.D Tablet to visually diagnose failing transmissions, burnt oil, and bad brakes." },
  "Home Income": { req: "Property", desc: "Rent out your owned properties to generate passive daily income." },
  "Alchemy Synthesis": { req: "Alchemical Table", desc: "Combine mystic herbs and rare elements to create powerful, reality-bending elixirs." },
  "Shadow Rites": { req: "Grimoire", desc: "Perform ancient rituals at specific moon phases to unlock hidden server events." },
  "Elixir Brewing": { req: "Vials, Reagents", desc: "Brew temporary stat-boosting potions. Warning: May cause extreme hallucinations." },
  "Mystic Herbs": { req: "Sickle", desc: "Forage for rare glowing flora in the deep wilderness during night hours." },
  "Executive Housing": { req: "Millions", desc: "Purchase ultra-luxury penthouses with functional vaults, garages, and helipads." },
  "Luxury Boutique": { req: "None", desc: "Shop for the most expensive designer clothing to flaunt your wealth." },
  "Elite Store": { req: "VIP Access", desc: "A restricted marketplace offering the finest vehicles and premium assets." },
  "Beauty Elite": { req: "None", desc: "Access high-end salons for custom hairstyles, tattoos, and character customization." },
  "Pokemon Cards": { req: "Booster Pack", desc: "Open packs to collect rare holographic cards. Trade them with other players." },
  "Luxury Watches": { req: "Rolex", desc: "Equip expensive watches that visibly display on your character model." },
  "Custom Chains": { req: "Gold, Diamonds", desc: "Commission a jeweler to craft an iced-out chain. Mining and embedding raw diamonds into the chain dynamically increases its price tag and visual flex." },
  "Mystic Quests": { req: "None", desc: "Follow cryptic clues left by the admins to uncover the deepest lore of Ransom." },
  "Multiversal Puzzles": { req: "High IQ", desc: "Solve complex environmental puzzles that span across different dimensions." },
  "Black Sites": { req: "Keycard", desc: "Infiltrate heavily guarded, unmapped military facilities to steal classified tech." }
};

const App = () => {
  const [activeSection, setActiveSection] = useState('home');
  const [glitch, setGlitch] = useState(false);
  const [dbStatus, setDbStatus] = useState('connecting');
  const [heists, setHeists] = useState([]);
  const [puzzles, setPuzzles] = useState([]);
  const [cctvs, setCctvs] = useState([]);
  const [serverStats, setServerStats] = useState({ players: 0, uptime: 'N/A' });
  const [selectedDossier, setSelectedDossier] = useState(null);
  const [itemSearch, setItemSearch] = useState('');
  const [itemCat, setItemCat] = useState('All');

  // Real-time Data Fetching
  useEffect(() => {
    fetchData();
    
    // Subscribe to changes
    const heistSubscription = supabase
      .channel('public:heists')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'heists' }, fetchData)
      .subscribe();

    const puzzleSubscription = supabase
      .channel('public:puzzles')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'puzzles' }, fetchData)
      .subscribe();

    const statusSubscription = supabase
      .channel('public:server_status')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'server_status' }, fetchData)
      .subscribe();

    const cctvSubscription = supabase
      .channel('public:cctv_feeds')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'cctv_feeds' }, fetchData)
      .subscribe();

    return () => {
      supabase.removeChannel(heistSubscription);
      supabase.removeChannel(puzzleSubscription);
      supabase.removeChannel(statusSubscription);
      supabase.removeChannel(cctvSubscription);
    };
  }, []);

  const fetchData = async () => {
    try {
      const { data: heistData } = await supabase.from('heists').select('*').order('created_at', { ascending: false }).limit(5);
      const { data: puzzleData } = await supabase.from('puzzles').select('*');
      const { data: statusData } = await supabase.from('server_status').select('*').single();
      const { data: cctvData } = await supabase.from('cctv_feeds').select('*');

      if (heistData) setHeists(heistData);
      if (puzzleData) setPuzzles(puzzleData);
      if (statusData) setServerStats({ players: statusData.players_online, uptime: statusData.uptime });
      if (cctvData) setCctvs(cctvData);
      
      setDbStatus('connected');
    } catch (error) {
      console.error('Fetch error:', error);
      setDbStatus('error');
    }
  };

  useEffect(() => {
    const interval = setInterval(() => {
      setGlitch(true);
      setTimeout(() => setGlitch(false), 150);
    }, 10000);
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="min-h-screen" style={{ backgroundImage: `linear-gradient(to bottom, rgba(10,10,12,0.8), rgba(10,10,12,0.95)), url('/assets/images/city_underground_billboard.png')`, backgroundSize: 'cover', backgroundPosition: 'center', backgroundAttachment: 'fixed' }}>
      <div className="grid-bg opacity-30" />
      <div className="glow-orb" style={{ top: '-10%', right: '-10%', background: 'radial-gradient(circle, rgba(255,0,60,0.15) 0%, transparent 70%)' }} />
      <div className="glow-orb" style={{ bottom: '-10%', left: '-10%', background: 'radial-gradient(circle, rgba(0,242,255,0.1) 0%, transparent 70%)' }} />

      {/* Dossier Modal */}
      <AnimatePresence>
        {selectedDossier && (
          <motion.div 
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 z-[100] flex items-center justify-center p-4 md:p-12 bg-black/80 backdrop-blur-md"
            onClick={() => setSelectedDossier(null)}
          >
            <motion.div 
              initial={{ scale: 0.95, y: 20 }}
              animate={{ scale: 1, y: 0 }}
              exit={{ scale: 0.95, y: 20 }}
              className="glass max-w-4xl w-full border-t-4 border-red-500 relative overflow-hidden"
              onClick={e => e.stopPropagation()}
            >
              <div className="warning-stripes h-2 w-full absolute top-0 left-0 opacity-50" />
              <button 
                onClick={() => setSelectedDossier(null)}
                className="absolute top-6 right-6 p-2 bg-white/5 hover:bg-red-500/20 hover:text-red-500 rounded transition-all"
              >
                <X className="w-6 h-6" />
              </button>
              
              <div className="p-8 md:p-12">
                <div className="flex items-center gap-4 mb-6">
                  <AlertTriangle className="w-8 h-8 text-red-500" />
                  <div className="text-[10px] font-black tracking-[0.3em] uppercase text-red-500">Classified Dossier</div>
                </div>
                <h2 className="text-5xl font-black mb-8 uppercase tracking-tighter text-white">{selectedDossier.name}</h2>
                <div className="grid md:grid-cols-2 gap-8">
                  <div>
                    <h3 className="text-xs font-black uppercase text-white/40 mb-4 tracking-widest border-b border-white/10 pb-2">Operational Parameters</h3>
                    <p className="text-sm text-white/70 leading-relaxed">
                      {dossierDetails[selectedDossier.name] ? dossierDetails[selectedDossier.name].desc : `This module is actively monitored by the Ransom Core Network. Ensure all required dependencies and items are equipped before initiating operations. Unauthorized access to ${selectedDossier.name} subsystems will result in immediate network retaliation.`}
                    </p>
                    
                    <div className="mt-6 p-4 border border-cyan-400/20 bg-cyan-400/5 rounded">
                      <h4 className="text-[10px] font-black tracking-widest uppercase text-cyan-400 mb-2">Required Equipment</h4>
                      <div className="text-xs text-white/80 font-mono uppercase">
                        {dossierDetails[selectedDossier.name] ? dossierDetails[selectedDossier.name].req : "N/A"}
                      </div>
                    </div>
                  </div>
                  <div className="glass p-6 bg-black/40 border-white/5">
                    <h3 className="text-[10px] font-black uppercase text-cyan-400 mb-4 tracking-widest flex items-center gap-2">
                      <Database className="w-4 h-4" /> System Variables
                    </h3>
                    <ul className="space-y-3 font-mono text-[10px] text-white/50 uppercase">
                      <li className="flex justify-between"><span>Module Status:</span> <span className="text-green-400">Online</span></li>
                      <li className="flex justify-between"><span>Signal Origin:</span> <span className="text-cyan-400">GPS COORDINATES</span></li>
                      <li className="flex justify-between"><span>LATITUDE (X):</span> <span>{(selectedDossier.name.length * 42.5 - 1200).toFixed(2)}</span></li>
                      <li className="flex justify-between"><span>LONGITUDE (Y):</span> <span>{((selectedDossier.name.charCodeAt(0) * 15.3) - 500).toFixed(2)}</span></li>
                    </ul>
                  </div>
                </div>
              </div>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Navigation */}
      <nav className="fixed top-0 w-full z-50 glass border-t-0 rounded-t-none px-8 py-4 flex justify-between items-center">
        <div className="flex items-center gap-2">
          <Activity className="w-8 h-8 text-cyan-400" />
          <span className="font-display text-2xl font-black tracking-tighter neon-text">RANSOM ROLEPLAY</span>
        </div>
        <div className="flex gap-8 font-semibold text-[10px] uppercase tracking-[0.2em]">
          {['home', 'nexus', 'tactical', 'items', 'puzzles', 'intel', 'cctv'].map((section) => (
            <button 
              key={section}
              onClick={() => setActiveSection(section)}
              className={`hover:text-cyan-400 transition-all duration-300 ${activeSection === section ? 'text-cyan-400 border-b-2 border-cyan-400 pb-1' : 'text-white/60'}`}
            >
              {section}
            </button>
          ))}
        </div>
        <div className="flex items-center gap-4">
           <div className={`flex items-center gap-2 text-[10px] font-black uppercase ${dbStatus === 'connected' ? 'text-green-400' : 'text-red-400'}`}>
              {dbStatus === 'connected' ? <Wifi className="w-3 h-3" /> : <WifiOff className="w-3 h-3" />}
              {dbStatus === 'connected' ? 'LIVE_CORE' : 'OFFLINE'}
           </div>
           <button className="btn-primary flex items-center gap-2 text-[10px] tracking-widest px-6 py-3">
             <Lock className="w-3 h-3" /> AUTHENTICATE
           </button>
        </div>
      </nav>

      {/* Main Content */}
      <main className="pt-32 pb-20 px-8 max-w-7xl mx-auto">
        <AnimatePresence mode="wait">
          {activeSection === 'home' && (
            <motion.section 
              key="home"
              initial={{ opacity: 0, scale: 0.98 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 1.02 }}
              className="text-center py-10"
            >
              <motion.div
                initial={{ opacity: 0, y: 30 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.8 }}
                className="flex flex-col items-center"
              >
                <div className="inline-flex items-center gap-2 px-3 py-1 bg-white/5 border border-white/10 rounded-full mb-8 text-[10px] font-black tracking-widest text-white/40 uppercase">
                   <Shield className="w-3 h-3 text-red-500" />
                   Operational Tactical Infrastructure
                </div>
                
                <img src="/assets/images/ransom_main.jpg" alt="Ransom Main" className="max-w-2xl w-full rounded-2xl border-2 border-red-500/30 shadow-[0_0_50px_rgba(255,0,60,0.2)] mb-10 object-cover" style={{ height: '300px' }} />

                <h1 className={`text-8xl md:text-9xl mb-6 font-black tracking-tighter ${glitch ? 'skew-x-12 blur-[2px]' : ''} transition-all`}>
                  CITY <span className="text-red-500 drop-shadow-[0_0_15px_rgba(255,0,60,0.8)]">UNDERGROUND</span>
                </h1>
                <p className="text-xl text-white/40 max-w-2xl mx-auto mb-12 leading-relaxed font-semibold">
                  The ultimate tactical industrial environment. A hyper-connected 
                  ecosystem where every player choice is synchronized across the multiverse.
                </p>
                
                {/* Premium Live Stats Grid */}
                <div className="grid grid-cols-2 md:grid-cols-4 gap-6 max-w-5xl mx-auto w-full mb-16">
                  <div className="glass p-6 border-cyan-400/20 relative overflow-hidden flex flex-col justify-between text-left">
                    <div className="absolute top-0 right-0 p-3 opacity-5">
                      <UserCheck className="w-16 h-16 text-cyan-400" />
                    </div>
                    <span className="text-[10px] font-black uppercase text-cyan-400 tracking-widest mb-2 flex items-center gap-1.5">
                      <span className="w-1.5 h-1.5 bg-green-500 rounded-full animate-pulse" /> Active Operatives
                    </span>
                    <span className="text-4xl font-black text-white font-mono">{serverStats.players}</span>
                    <span className="text-[8px] text-white/30 uppercase font-black tracking-widest mt-2">Connected Players</span>
                  </div>
                  
                  <div className="glass p-6 border-red-500/20 relative overflow-hidden flex flex-col justify-between text-left">
                    <div className="absolute top-0 right-0 p-3 opacity-5">
                      <Camera className="w-16 h-16 text-red-500" />
                    </div>
                    <span className="text-[10px] font-black uppercase text-red-500 tracking-widest mb-2 flex items-center gap-1.5">
                      <span className="w-1.5 h-1.5 bg-red-500 rounded-full animate-ping" /> CCTV Camera Nodes
                    </span>
                    <span className="text-4xl font-black text-white font-mono">{cctvs.length}</span>
                    <span className="text-[8px] text-white/30 uppercase font-black tracking-widest mt-2">Registered Units</span>
                  </div>

                  <div className="glass p-6 border-purple-400/20 relative overflow-hidden flex flex-col justify-between text-left">
                    <div className="absolute top-0 right-0 p-3 opacity-5">
                      <Layers className="w-16 h-16 text-purple-400" />
                    </div>
                    <span className="text-[10px] font-black uppercase text-purple-400 tracking-widest mb-2 flex items-center gap-1.5">
                      <span className="w-1.5 h-1.5 bg-purple-500 rounded-full animate-pulse" /> Quantum Anomalies
                    </span>
                    <span className="text-4xl font-black text-white font-mono">{puzzles.length}</span>
                    <span className="text-[8px] text-white/30 uppercase font-black tracking-widest mt-2">Active Core Rifts</span>
                  </div>

                  <div className="glass p-6 border-amber-400/20 relative overflow-hidden flex flex-col justify-between text-left">
                    <div className="absolute top-0 right-0 p-3 opacity-5">
                      <Terminal className="w-16 h-16 text-amber-400" />
                    </div>
                    <span className="text-[10px] font-black uppercase text-amber-400 tracking-widest mb-2 flex items-center gap-1.5">
                      <span className="w-1.5 h-1.5 bg-amber-400 rounded-full" /> Registered Ops Log
                    </span>
                    <span className="text-4xl font-black text-white font-mono">{heists.length}</span>
                    <span className="text-[8px] text-white/30 uppercase font-black tracking-widest mt-2">Synced Heist Records</span>
                  </div>
                </div>
                
                <div className="flex justify-center gap-6 mb-16">
                  <button className="btn-primary text-sm tracking-widest px-14 py-5 bg-red-600 hover:bg-red-500 text-white" onClick={() => setActiveSection('nexus')}>
                    EXPLORE EVERYTHING
                  </button>
                  <button className="glass px-14 py-5 font-bold text-sm tracking-widest border-white/10 hover:bg-white/5 transition-all" onClick={() => setActiveSection('tactical')}>
                    LIVE HUB
                  </button>
                </div>
                
                <div className="grid md:grid-cols-2 gap-8 max-w-4xl mx-auto w-full">
                  <div className="glass overflow-hidden rounded-xl group cursor-pointer border-white/5 hover:border-red-500/50 transition-all">
                    <img src="/assets/images/ransom_gang.png" alt="Ransom Gang" className="w-full h-48 object-cover group-hover:scale-105 transition-transform duration-500" />
                    <div className="p-4 bg-black/60">
                      <h3 className="text-xl font-black uppercase text-red-400">Join the Syndicate</h3>
                      <p className="text-xs text-white/50">Establish your presence in the Underground.</p>
                    </div>
                  </div>
                  <div className="glass overflow-hidden rounded-xl group cursor-pointer border-white/5 hover:border-red-500/50 transition-all">
                    <img src="/assets/images/join_ransom.png" alt="Join Ransom" className="w-full h-48 object-cover group-hover:scale-105 transition-transform duration-500" />
                    <div className="p-4 bg-black/60">
                      <h3 className="text-xl font-black uppercase text-red-400">Connect via FiveM</h3>
                      <p className="text-xs text-white/50">discord.gg/ransomrp</p>
                    </div>
                  </div>
                </div>

              </motion.div>
            </motion.section>
          )}

          {activeSection === 'nexus' && (
            <motion.section 
              key="nexus"
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              className="space-y-12"
            >
              <div className="flex justify-between items-end mb-12">
                <div>
                  <h2 className="text-6xl font-black mb-2 uppercase">City Manifest</h2>
                  <p className="text-white/40 uppercase tracking-[0.3em] text-[10px]">Everything within the Underground ecosystem</p>
                </div>
                <div className="glass px-4 py-2 flex items-center gap-3 text-xs font-bold text-white/60">
                   <Database className="w-4 h-4 text-cyan-400" />
                   CITY_UNDERGROUND_SYNCHRONIZED
                </div>
              </div>

              <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
                {cityCategories.map((cat, idx) => (
                  <motion.div 
                    key={idx}
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: idx * 0.1 }}
                    className="glass p-6 border-white/5 hover:border-white/20 transition-all flex flex-col h-full"
                  >
                    <div className={`p-2 bg-white/5 rounded-lg w-fit ${cat.color} mb-4`}>
                      {cat.icon}
                    </div>
                    <h3 className="text-xl font-black mb-6 tracking-tight uppercase">{cat.title}</h3>
                    <div className="space-y-6 flex-grow">
                      {cat.features.map((feat, i) => (
                        <div key={i} className="space-y-2">
                          <h4 className="text-[10px] uppercase font-black tracking-widest text-white/30">{feat.name}</h4>
                          <div className="flex flex-wrap gap-1">
                            {feat.items.map((item, j) => (
                              <button 
                                key={j} 
                                onClick={() => setSelectedDossier({ name: item, category: cat.title })}
                                className="text-[11px] px-3 py-1.5 bg-black/40 rounded border border-white/10 hover:border-red-500/50 hover:bg-red-500/10 hover:text-red-400 transition-all cursor-pointer font-bold uppercase tracking-wider"
                              >
                                {item}
                              </button>
                            ))}
                          </div>
                        </div>
                      ))}
                    </div>
                  </motion.div>
                ))}
              </div>
            </motion.section>
          )}

          {activeSection === 'tactical' && (
            <motion.section 
              key="tactical"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              className="grid lg:grid-cols-3 gap-8"
            >
               <div className="lg:col-span-2 glass p-8 min-h-[600px] relative overflow-hidden">
                  <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-transparent via-cyan-400 to-transparent" />
                  <div className="flex justify-between items-start mb-12">
                    <div>
                      <h2 className="text-3xl font-black mb-2 uppercase">Tactical Operations</h2>
                      <p className="text-white/40 text-[10px] uppercase tracking-[0.3em]">Live Heist Coordination</p>
                    </div>
                    <div className="flex gap-4 items-center">
                       <img src="/assets/images/ransom_map.png" alt="Map" className="h-12 w-auto rounded border border-white/10 opacity-70" />
                       <div className="flex gap-2 items-center">
                         <span className="w-2 h-2 bg-red-500 rounded-full animate-ping" />
                         <span className="text-[10px] font-black text-red-500">NETWORK_STREAMING</span>
                       </div>
                    </div>
                  </div>

                  <div className="space-y-4">
                    {heists.length > 0 ? heists.map((h, i) => (
                      <div key={i} className="glass bg-white/[0.02] p-4 flex justify-between items-center border-white/5 hover:border-white/20 transition-all">
                        <div className="flex items-center gap-4">
                           <div className="p-2 bg-white/5 rounded"><Truck className="w-5 h-5 text-white/40" /></div>
                           <div>
                             <div className="text-sm font-bold uppercase">{h.heist_type}</div>
                             <div className="text-[10px] text-white/20 uppercase font-black tracking-widest">Operative: {h.leader}</div>
                           </div>
                        </div>
                        <div className={`text-[10px] font-black px-3 py-1 border rounded uppercase ${h.status === 'active' ? 'text-red-400 border-red-400/20 bg-red-400/5' : 'text-white/40 border-white/10 bg-white/5'}`}>
                           {h.status}
                        </div>
                      </div>
                    )) : (
                      <div className="text-center py-20 flex flex-col items-center">
                        <Radio className="w-12 h-12 text-white/5 mb-4 animate-pulse" />
                        <p className="text-white/20 uppercase font-black text-[10px] tracking-widest">Scanning for active frequencies...</p>
                      </div>
                    )}
                  </div>
               </div>

               <div className="space-y-8">
                  <div className="glass p-6 border-cyan-400/20 relative overflow-hidden">
                     <div className="absolute top-0 right-0 p-4 opacity-10">
                       <Terminal className="w-16 h-16 text-cyan-400" />
                     </div>
                     <h3 className="text-[10px] font-black uppercase text-cyan-400 mb-4 tracking-widest flex items-center gap-2">
                       <RefreshCw className="w-3 h-3 animate-spin" /> Live Data Stream
                     </h3>
                     <div className="space-y-2 font-mono text-[9px] uppercase font-bold text-white/50 h-32 overflow-hidden flex flex-col justify-end">
                       <AnimatePresence>
                         {heists.slice(0,3).map((h, i) => (
                           <motion.div 
                             key={i}
                             initial={{ opacity: 0, x: -10 }}
                             animate={{ opacity: 1, x: 0 }}
                             className="border-l-2 border-cyan-400/50 pl-2 py-1"
                           >
                             [T-{i+1}M] {h.status === 'active' ? 'ALERT: ' : 'LOG: '}{h.heist_type} INITIATED BY {h.leader}
                           </motion.div>
                         ))}
                         <motion.div 
                           initial={{ opacity: 0 }} 
                           animate={{ opacity: 1 }} 
                           transition={{ delay: 1 }}
                           className="border-l-2 border-white/20 pl-2 py-1"
                         >
                           [T-NOW] SYNCING WITH RANSOM_CORE...
                         </motion.div>
                       </AnimatePresence>
                     </div>
                  </div>

                  <div className="glass p-6 border-red-400/20">
                     <h3 className="text-[10px] font-black uppercase text-red-400 mb-4 tracking-widest">The Ghost Tracker</h3>
                     <div className="flex items-center gap-3 mb-4">
                        <Ghost className="w-8 h-8 text-red-400 opacity-50" />
                        <div>
                          <div className="text-xs font-black uppercase">Signal: Unstable</div>
                          <p className="text-[9px] text-white/20 uppercase font-black">Encrypted connection required</p>
                        </div>
                     </div>
                     <p className="text-[10px] text-white/40 leading-relaxed uppercase font-black">
                        Shadow vendor detected in Industrial District. Frequency shift expected within 60 minutes.
                     </p>
                  </div>
               </div>
            </motion.section>
          )}

           {activeSection === 'puzzles' && (
             <motion.section 
               key="puzzles"
               initial={{ opacity: 0, x: 20 }}
               animate={{ opacity: 1, x: 0 }}
               className="text-center py-12"
             >
                <div className="flex justify-center gap-4 mb-8">
                   <Moon className="w-12 h-12 text-purple-400" />
                   <Pipette className="w-12 h-12 text-purple-400" />
                </div>
                <h2 className="text-5xl font-black mb-4 tracking-tight uppercase">Mystic Anomalies</h2>
                <p className="text-white/40 max-w-2xl mx-auto mb-16 uppercase tracking-[0.2em] text-[10px]">Shadow Rites & Alchemical Tears Detected</p>
                
                <div className="grid md:grid-cols-2 gap-8 max-w-4xl mx-auto">
                  {puzzles.length > 0 ? puzzles.map((p, i) => (
                    <div key={i} className="glass p-8 border-purple-400/30 text-left relative overflow-hidden group">
                      <div className="absolute top-0 right-0 p-3 opacity-10 group-hover:opacity-100 transition-opacity">
                        <Sparkles className="w-12 h-12 text-purple-400" />
                      </div>
                      <div className="flex justify-between items-center mb-6">
                        <span className="px-3 py-1 bg-purple-400/20 text-purple-400 text-[10px] font-black rounded-full uppercase tracking-widest">Rift Active</span>
                        <span className="text-[10px] text-white/20 font-black">FREQ: {p.id.slice(0, 4)}</span>
                      </div>
                      <h3 className="text-2xl font-black mb-2 uppercase tracking-tighter">{p.puzzle_name}</h3>
                      <div className="space-y-2 mt-8">
                        <div className="flex justify-between text-[10px] font-black uppercase">
                          <span className="text-purple-400">Cohesion: {p.stability}%</span>
                          <span className="text-white/40">Phase {p.current_stage} / {p.max_stages}</span>
                        </div>
                        <div className="w-full bg-white/5 h-1.5 rounded-full overflow-hidden">
                          <div className="bg-purple-400 h-full transition-all duration-1000" style={{ width: `${(p.current_stage / p.max_stages) * 100}%` }} />
                        </div>
                      </div>
                    </div>
                  )) : (
                     <div className="glass p-8 border-white/5 text-left opacity-40 grayscale flex flex-col justify-center items-center text-center col-span-2">
                       <Lock className="w-8 h-8 text-white/20 mb-4" />
                       <h3 className="text-lg font-black uppercase tracking-widest text-white/20">Reality Stabilized</h3>
                       <p className="text-[10px] uppercase font-black text-white/10 mt-2">No active Alchemical tears detected</p>
                     </div>
                  )}
                </div>
             </motion.section>
           )}

           {activeSection === 'intel' && (
             <motion.section 
               key="intel"
               initial={{ opacity: 0, scale: 0.98 }}
               animate={{ opacity: 1, scale: 1 }}
               className="space-y-12"
             >
                <div className="flex justify-between items-end mb-12">
                  <div>
                    <h2 className="text-6xl font-black mb-2 uppercase flex items-center gap-4">
                      <BookOpen className="w-12 h-12 text-cyan-400" /> Operational Intel
                    </h2>
                    <p className="text-white/40 uppercase tracking-[0.3em] text-[10px]">Declassified Framework Documentation & Crafting Recipes</p>
                  </div>
                </div>

                <div className="grid lg:grid-cols-3 gap-8">
                  {protocolData.map((proto, i) => (
                    <motion.div 
                      key={i}
                      initial={{ opacity: 0, y: 20 }}
                      animate={{ opacity: 1, y: 0 }}
                      transition={{ delay: i * 0.1 }}
                      className={`glass p-8 border-t-4 ${proto.color} flex flex-col`}
                    >
                      <div className="flex items-center gap-4 mb-4">
                        <div className="p-3 bg-white/5 rounded-lg">
                          {proto.icon}
                        </div>
                        <h3 className={`text-xl font-black uppercase ${proto.headerColor}`}>{proto.title}</h3>
                      </div>
                      <p className="text-sm text-white/60 mb-8 leading-relaxed font-medium">{proto.desc}</p>
                      
                      <div className="space-y-6 flex-grow mb-8">
                        {proto.steps.map((step, j) => (
                          <div key={j} className="relative pl-6 border-l border-white/10">
                            <span className={`absolute -left-1.5 top-1.5 w-3 h-3 rounded-full bg-white/10 border-2 border-[var(--bg-main)]`} />
                            <h4 className="text-xs font-black uppercase tracking-widest text-white/80 mb-1">{step.name}</h4>
                            <p className="text-[11px] text-white/40 leading-relaxed uppercase font-bold">{step.text}</p>
                          </div>
                        ))}
                      </div>

                      <div className="pt-6 border-t border-white/10">
                        <h4 className="text-[9px] font-black uppercase text-white/30 mb-3 tracking-[0.2em] flex items-center gap-2">
                          <Package className="w-3 h-3" /> Required / Acquired Items
                        </h4>
                        <div className="flex flex-wrap gap-2">
                          {proto.items.map((item, idx) => (
                            <span key={idx} className="px-3 py-1.5 bg-white/5 border border-white/5 text-[10px] uppercase font-black tracking-widest rounded text-white/60 hover:text-white hover:border-white/20 transition-all cursor-default">
                              {item}
                            </span>
                          ))}
                        </div>
                      </div>
                    </motion.div>
                  ))}
                </div>
             </motion.section>
           )}

           {activeSection === 'cctv' && (
             <motion.section 
               key="cctv"
               initial={{ opacity: 0, y: 20 }}
               animate={{ opacity: 1, y: 0 }}
               className="space-y-12"
             >
                <div className="flex justify-between items-end mb-12">
                  <div>
                    <h2 className="text-6xl font-black mb-2 uppercase flex items-center gap-4">
                      <Camera className="w-12 h-12 text-red-500" /> Security Network
                    </h2>
                    <p className="text-white/40 uppercase tracking-[0.3em] text-[10px]">Live Telemetry Property Feeds</p>
                  </div>
                </div>

                {cctvs.length > 0 ? (
                  <div className="grid lg:grid-cols-2 gap-8">
                    {cctvs.map((cam, i) => (
                      <div key={i} className="glass border-white/5 relative overflow-hidden group h-[400px]">
                        {cam.status === 'online' ? (
                          <>
                            {/* Simulated Camera Feed */}
                            <div 
                              className="absolute inset-0 bg-cover bg-center opacity-40 mix-blend-luminosity filter contrast-150 brightness-75"
                              style={{ backgroundImage: `url(${cam.snapshot_url || 'https://images.unsplash.com/photo-1558222218-b7b54eede3f3?q=80&w=800'})` }}
                            />
                            <div className="absolute inset-0 warning-stripes opacity-10 pointer-events-none" />
                            <div className="absolute inset-0 bg-gradient-to-t from-black via-transparent to-black pointer-events-none" />
                            
                            {/* Overlay UI */}
                            <div className="relative z-10 p-6 h-full flex flex-col justify-between text-left">
                              <div className="flex justify-between items-start">
                                <div>
                                  <div className="text-[10px] uppercase font-black tracking-widest text-red-500 mb-1 flex items-center gap-2">
                                    <span className="w-2 h-2 bg-red-500 rounded-full animate-pulse" /> REC
                                  </div>
                                  <h3 className="text-2xl font-black uppercase text-white tracking-tighter drop-shadow-md">{cam.property_name}</h3>
                                </div>
                                <div className="text-right">
                                  <div className="font-mono text-xs text-white/70">CAM_ID: {cam.id.slice(0,8)}</div>
                                  <div className="font-mono text-[9px] text-white/40">OWNER: {cam.owner}</div>
                                </div>
                              </div>

                              <div className="glass bg-black/60 p-4 border-l-2 border-red-500 w-2/3">
                                <h4 className="text-[10px] uppercase font-black text-white/50 mb-3 tracking-[0.2em]">Live Telemetry</h4>
                                <div className="space-y-2 font-mono text-[10px] text-white/80">
                                  {Object.entries(cam.telemetry || {}).map(([key, val], idx) => (
                                    <div key={idx} className="flex justify-between">
                                      <span className="text-cyan-400">{key}:</span> 
                                      <span>{val}</span>
                                    </div>
                                  ))}
                                </div>
                              </div>
                            </div>
                          </>
                        ) : (
                          <div className="absolute inset-0 bg-black flex items-center justify-center flex-col">
                             <div className="absolute inset-0 bg-black opacity-20 animate-pulse" />
                             <VideoOff className="w-16 h-16 text-red-600 mb-4 animate-bounce" />
                             <h3 className="text-3xl font-black text-red-600 tracking-widest uppercase">Signal Lost</h3>
                             <p className="text-[10px] uppercase font-mono tracking-[0.3em] text-red-600/50 mt-2 bg-red-900/20 px-4 py-1 border border-red-900/50">
                               POSSIBLE USB EXPLOIT INTRUSION
                             </p>
                             <p className="text-xs font-bold text-white/20 mt-6 font-mono">Location: {cam.property_name}</p>
                          </div>
                        )}
                      </div>
                    ))}
                  </div>
                ) : (
                  <div className="text-center py-20 flex flex-col items-center glass p-12 border-red-500/20 max-w-lg mx-auto">
                    <VideoOff className="w-16 h-16 text-red-500 opacity-20 mb-4 animate-pulse" />
                    <h3 className="text-2xl font-black text-white uppercase mb-2">No Registered CCTV Units</h3>
                    <p className="text-[10px] uppercase font-black text-white/40 leading-relaxed">
                      No CCTV camera feeds have been registered in the Supabase cloud table. Deploy cameras on your FiveM server to establish live feeds.
                    </p>
                  </div>
                )}
             </motion.section>
           )}

           {activeSection === 'items' && (
             <motion.section 
               key="items"
               initial={{ opacity: 0, y: 20 }}
               animate={{ opacity: 1, y: 0 }}
               exit={{ opacity: 0, y: -20 }}
               className="space-y-12"
             >
                {/* Header block */}
                <div className="flex flex-col md:flex-row justify-between items-start md:items-end gap-6 mb-12">
                  <div>
                    <h2 className="text-6xl font-black mb-2 uppercase flex items-center gap-4">
                      <Package className="w-12 h-12 text-cyan-400" /> Tactical Database
                    </h2>
                    <p className="text-white/40 uppercase tracking-[0.3em] text-[10px]">Syndicate Item Manifest & Operational Uses</p>
                  </div>
                  
                  {/* Search and Filters */}
                  <div className="flex flex-col sm:flex-row gap-4 w-full md:w-auto">
                    <div className="relative">
                      <Search className="absolute left-3 top-3 w-4 h-4 text-white/30" />
                      <input 
                        type="text"
                        placeholder="Search item label..."
                        value={itemSearch}
                        onChange={e => setItemSearch(e.target.value)}
                        className="bg-white/5 border border-white/10 rounded px-10 py-2.5 text-sm w-full sm:w-64 focus:outline-none focus:border-cyan-400 text-white font-mono"
                      />
                    </div>
                  </div>
                </div>

                {/* Category Filtering Tabs */}
                <div className="flex flex-wrap gap-2 pb-6 border-b border-white/5">
                  {['All', 'Breaching & Cyber', 'Mystic & Ritual', 'Industrial & Logistics', 'Street Narcotics'].map(cat => (
                    <button
                      key={cat}
                      onClick={() => setItemCat(cat)}
                      className={`px-4 py-2 text-[10px] tracking-widest uppercase font-black border transition-all rounded ${itemCat === cat ? 'bg-cyan-500/10 border-cyan-400 text-cyan-400' : 'bg-white/5 border-white/5 text-white/40 hover:text-white hover:border-white/20'}`}
                    >
                      {cat}
                    </button>
                  ))}
                </div>

                {/* Grid Catalog */}
                <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-8">
                  {cityItems.filter(item => {
                    const matchesCat = itemCat === 'All' || item.category === itemCat;
                    const matchesSearch = item.label.toLowerCase().includes(itemSearch.toLowerCase()) || item.name.toLowerCase().includes(itemSearch.toLowerCase());
                    return matchesCat && matchesSearch;
                  }).map((item, idx) => (
                    <motion.div
                      key={item.name}
                      initial={{ opacity: 0, scale: 0.98 }}
                      animate={{ opacity: 1, scale: 1 }}
                      transition={{ delay: idx * 0.05 }}
                      className="glass p-6 border-white/5 hover:border-cyan-400/30 transition-all flex flex-col h-full group"
                    >
                      {/* Image Thumbnail with floating badge */}
                      <div className="relative h-48 bg-black/40 rounded-lg overflow-hidden border border-white/5 flex items-center justify-center mb-6">
                        <img 
                          src={item.img} 
                          alt={item.label}
                          className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" 
                        />
                        <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-transparent to-transparent" />
                        <span className={`absolute top-4 right-4 px-3 py-1 text-[9px] font-black rounded-full uppercase tracking-widest ${
                          item.rarity === 'Nexus' ? 'bg-red-500/20 text-red-400 border border-red-500/30 shadow-[0_0_10px_rgba(255,0,60,0.3)]' :
                          item.rarity === 'Epic' ? 'bg-purple-500/20 text-purple-400 border border-purple-500/30' :
                          item.rarity === 'Rare' ? 'bg-cyan-500/20 text-cyan-400 border border-cyan-500/30' :
                          'bg-white/10 text-white/60'
                        }`}>
                          {item.rarity}
                        </span>
                      </div>

                      {/* Item Details */}
                      <div className="flex-grow">
                        <div className="text-[9px] font-black text-cyan-400 uppercase tracking-widest mb-1">{item.category}</div>
                        <h3 className="text-2xl font-black uppercase text-white tracking-tighter mb-3">{item.label}</h3>
                        <p className="text-xs text-white/50 font-bold uppercase leading-relaxed mb-6">{item.usage}</p>
                      </div>

                      {/* Technical Blueprint Specifications */}
                      <div className="pt-4 border-t border-white/5">
                        <h4 className="text-[8px] font-black text-white/20 uppercase tracking-widest mb-3">SYSTEM_SPECIFICATIONS</h4>
                        <div className="grid grid-cols-3 gap-2 font-mono text-[9px] text-white/40 uppercase">
                          {Object.entries(item.stats).map(([key, val]) => (
                            <div key={key} className="bg-black/30 p-2 rounded border border-white/5">
                              <div className="text-white/20 text-[7px] mb-1">{key}</div>
                              <div className="text-white/80 font-black">{val}</div>
                            </div>
                          ))}
                        </div>
                      </div>
                    </motion.div>
                  ))}
                </div>
             </motion.section>
           )}
        </AnimatePresence>
      </main>

      {/* Footer */}
      <footer className="py-20 border-t border-white/5 text-center mt-20">
        <p className="text-white/10 text-[10px] uppercase font-black tracking-[0.5em]">
          &copy; 2026 RANSOM ROLEPLAY: CITY UNDERGROUND // TACTICAL INFRASTRUCTURE
        </p>
      </footer>
    </div>
  );
};

export default App;


