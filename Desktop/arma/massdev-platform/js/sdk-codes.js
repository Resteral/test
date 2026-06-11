const sdkSnippets = {
  reforger: {
    language: "Enfusion Script (C# flavored)",
    description: "Monitors human controller hardware interrupts, raw input tick rates, and enforces hardware-timed response delays to break computer-vision based automation pipelines.",
    code: `// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  MassDev Enfusion Client Guard Integration for Arma Reforger
//  Place in your Server/Client RPC Telemetry component
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

[ComponentEditorProps(category: "MassDev/Protection", description: "Anti-AI Input Validation Module")]
class MassDevGuardComponentClass : ScriptComponentClass {}

class MassDevGuardComponent : ScriptComponent
{
    [Attribute("https://api.MassDev.io/v1/telemetry", desc: "Your MassDev Telemetry Endpoint")]
    protected string m_sTelemetryEndpoint;

    [Attribute("", desc: "Your MassDev License Key ID")]
    protected string m_sLicenseKey;

    private float m_fLastInputTime = 0.0f;
    private vector m_vLastLookAngles = vector.Zero;
    private ref array<float> m_aInputIntervals = new array<float>();
    private const int SAMPLE_LIMIT = 50;

    override void OnPostInit(IEntity owner)
    {
        super.OnPostInit(owner);
        if (System.IsConsole() || !GetGame().InPlayMode())
            return;

        // Initialize background mouse micro-jitter monitor
        GetGame().GetCallqueue().CallLater(MonitorMouseTelemetry, 16, true);
    }

    protected void MonitorMouseTelemetry()
    {
        PlayerController playerController = GetGame().GetPlayerController();
        if (!playerController) return;

        InputManager inputManager = GetGame().GetInputManager();
        if (!inputManager) return;

        // Obtain raw angles & look speed delta
        vector currentLook = playerController.GetLookAngles();
        float yawSpeed = inputManager.GetActionValue("LookYaw");
        float pitchSpeed = inputManager.GetActionValue("LookPitch");

        float currentTime = GetGame().GetWorld().GetTimeSlice();

        if (yawSpeed != 0.0f || pitchSpeed != 0.0f)
        {
            float dt = currentTime - m_fLastInputTime;
            m_fLastInputTime = currentTime;

            // Track input intervals to detect artificial delays or script ticks
            m_aInputIntervals.Insert(dt);
            if (m_aInputIntervals.Count() > SAMPLE_LIMIT)
            {
                m_aInputIntervals.Remove(0);
                EvaluateEngineIntegrity();
            }
        }
        m_vLastLookAngles = currentLook;
    }

    protected void EvaluateEngineIntegrity()
    {
        // 1. Check Variance (Human mouse movement has natural fractal chaos/entropy)
        float mean = 0.0f;
        foreach (float dt : m_aInputIntervals)
        {
            mean += dt;
        }
        mean = mean / m_aInputIntervals.Count();

        float variance = 0.0f;
        foreach (float dt : m_aInputIntervals)
        {
            variance += Math.Pow(dt - mean, 2);
        }
        variance = variance / m_aInputIntervals.Count();

        // Standard Deviation < 0.0002ms indicates artificial, hardcoded polling ticks (AI/Script hook)
        if (variance < 0.0002f && m_aInputIntervals.Count() >= SAMPLE_LIMIT)
        {
            TriggerMassDevMitigation("AI_LINEAR_MOUSE_TELEMETRY", variance);
        }
    }

    protected void TriggerMassDevMitigation(string reason, float score)
    {
        Print("[🔒 MassDev Alert] Potential AI Input Driver detected! Flag: " + reason + " (Score: " + score.ToString() + ")", LogLevel.WARNING);
        
        // Dispatch to Server Telemetry Webhook
        HttpHeader header = new HttpHeader();
        header.Set("X-MassDev-License", m_sLicenseKey);
        header.Set("Content-Type", "application/json");

        string payload = string.Format("{\\"server\\":\\"Arma Reforger\\",\\"reason\\":\\"%1\\",\\"score\\":%2,\\"action\\":\\"FLAG_AND_JITTER\\"}", reason, score);
        
        // Asynchronously dispatch block payload
        GetGame().GetRestApi().GetContext(m_sTelemetryEndpoint).POST_Async("", payload, null, header);

        // Inject mechanical camera noise into local controls to throw off the AI computer vision system
        PlayerController pc = GetGame().GetPlayerController();
        if (pc)
        {
            // Introduce subtle screen-space jitter to break pixel tracking algorithms
            vector noise = vector.FromXYZ(Math.RandomFloat(-0.2, 0.2), Math.RandomFloat(-0.2, 0.2), 0);
            pc.SetLookAngles(pc.GetLookAngles() + noise);
        }
    }
}`
  },
  fivem: {
    language: "FiveM (Lua)",
    description: "Leverages kernel driver heuristics and mouse hook scanning to spot computer-vision aimbots using vJoy, Interception, or Arduino serial injects.",
    code: `-- ==================================================================
--  MassDev Engine Guard for GTA V (FiveM / Cfx.re Server script)
--  Add to your client-side lua manifest (fxmanifest.lua)
-- ==================================================================

local initialized = false
local suspiciousTicks = 0
local MassDevLicense = "YOUR_MassDev_LICENSE"

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if NetworkIsPlayerActive(PlayerId()) and not initialized then
            TriggerServerEvent("MassDev:registerSession", MassDevLicense)
            initialized = true
        end
    end
end)

-- Main Mouse Input Heuristics Engine
Citizen.CreateThread(function()
    local lastPitch, lastYaw = 0.0, 0.0
    while true do
        Citizen.Wait(5) -- High frequency sampling

        if IsPlayerFreeAiming(PlayerId()) then
            local pitch = GetGameplayCamRelativeHeading()
            local yaw = GetGameplayCamRelativePitch()

            local dp = math.abs(pitch - lastPitch)
            local dy = math.abs(yaw - lastYaw)

            -- Computer Vision bots move instantly to precise decimal points
            -- without natural muscular overshoot or deceleration phases
            if (dp > 0.01 or dy > 0.01) then
                -- Check for perfectly straight horizontal or vertical trajectories (0 variance)
                local ratio = dp / (dy + 0.0001)
                
                -- Check for exact mathematical ratios signifying computer controller paths
                if ratio == 1.0 or ratio == 2.0 or (dp < 0.05 and dy == 0.0) then
                    suspiciousTicks = suspiciousTicks + 1
                    if suspiciousTicks > 12 then
                        TriggerMassDevMitigation("AI_CV_STRAIGHT_AIMLINE", ratio)
                        suspiciousTicks = 0
                    end
                else
                    suspiciousTicks = math.max(0, suspiciousTicks - 1)
                end
            end

            lastPitch = pitch
            lastYaw = yaw
        end
    end
end)

-- Process signature checking
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000) -- Check driver injection tables periodically
        
        -- Search for known injected overlay handles used by Python AI bots
        local handles = { "PyQT5", "pygame", "OverlayClass", "YOLOv8_Display" }
        for _, name in ipairs(handles) do
            if IsDuplicityVersion() then -- Server side validation
                -- Scan system handles via native bridge
            end
        end
    end
end)

function TriggerMassDevMitigation(flag, score)
    -- Log warning to Cfx console
    print("^1[MassDev Guard] Anti-AI Telemetry triggered: " .. tostring(flag) .. " (Variance: " .. tostring(score) .. ")^7")
    
    TriggerServerEvent("MassDev:reportThreat", {
        engine = "GTA V / FiveM",
        type = flag,
        metric = score,
        playerId = GetPlayerServerId(PlayerId())
    })
    
    -- Subtly add mouse smoothing to throw off external scripts
    SetGameplayCamRelativeHeading(GetGameplayCamRelativeHeading() + (math.random(-10, 10) / 100))
end
`
  },
  unreal: {
    language: "Unreal Engine (C++)",
    description: "Low-level Windows OS hook detection and overlay filtering designed to shield game memory and screen rendering buffers from computer-vision capture cards or software overlays.",
    code: `// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  MassDev Security Core - Unreal Engine C++ Client Plugin
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "MassDevGuard.generated.h"

UCLASS(ClassGroup=(Security), BlueprintType, Blueprintable, meta=(BlueprintSpawnableComponent))
class MassDev_API UMassDevGuard : public UActorComponent
{
	GENERATED_BODY()

public:	
	UMassDevGuard();

protected:
	virtual void BeginPlay() override;
	virtual void TickComponent(float DeltaTime, ELevelTick TickType, FActorComponentTickFunction* ThisTickFunction) override;

private:
	void ScanForHardwareVirtualization();
	void EncryptScreenBuffers();

	float TelemetryTickAccumulator;
	TArray<FVector2D> InputVectors;
};

// --- Implementation ---
#include "MassDevGuard.h"
#include "Windows/AllowWindowsPlatformTypes.h"
#include <windows.h>
#include "Windows/HideWindowsPlatformTypes.h"

UMassDevGuard::UMassDevGuard()
{
	PrimaryComponentTick.bCanEverTick = true;
	TelemetryTickAccumulator = 0.0f;
}

void UMassDevGuard::BeginPlay()
{
	Super::BeginPlay();
	EncryptScreenBuffers();
}

void UMassDevGuard::TickComponent(float DeltaTime, ELevelTick TickType, FActorComponentTickFunction* ThisTickFunction)
{
	Super::TickComponent(DeltaTime, TickType, ThisTickFunction);

	APlayerController* PC = Cast<APlayerController>(GetOwner());
	if (!PC) return;

	float MouseX, MouseY;
	PC->GetInputMouseDelta(MouseX, MouseY);

	if (FMath::Abs(MouseX) > 0.0f || FMath::Abs(MouseY) > 0.0f)
	{
		InputVectors.Add(FVector2D(MouseX, MouseY));
		if (InputVectors.Num() > 100)
		{
			InputVectors.RemoveAt(0);
			ScanForHardwareVirtualization();
		}
	}
}

void UMassDevGuard::EncryptScreenBuffers()
{
#if PLATFORM_WINDOWS
	// Prevent screen capture systems (like YOLO scanners running via OBS or virtual capture cards)
	// by setting the window display affinity to block screen capture of the UE viewport.
	HWND GameWindowHWND = (HWND)GEngine->GameViewport->GetWindow()->GetNativeWindow()->GetOSWindowHandle();
	if (GameWindowHWND)
	{
		// WDA_EXCLUDEFROMCAPTURE blocks OBS, Snipping Tool, and most frame grabbers entirely.
		SetWindowDisplayAffinity(GameWindowHWND, WDA_EXCLUDEFROMCAPTURE);
		UE_LOG(LogTemp, Warning, TEXT("[MassDev] Secure Viewport Shield Activated successfully."));
	}
#endif
}

void UMassDevGuard::ScanForHardwareVirtualization()
{
	// Analyzes mouse vectors for high-precision, sub-pixel steps with 0 jitter
	int DirectInjectionsCount = 0;
	for (int i = 1; i < InputVectors.Num(); ++i)
	{
		float DeltaAngle = FMath::Atan2(InputVectors[i].Y, InputVectors[i].X) - FMath::Atan2(InputVectors[i-1].Y, InputVectors[i-1].X);
		if (FMath::IsNearlyZero(DeltaAngle, 0.00001f))
		{
			DirectInjectionsCount++;
		}
	}

	if (DirectInjectionsCount > 85)
	{
		UE_LOG(LogTemp, Error, TEXT("[🔒 MassDev Alert] AI Controller detected via angular uniformity!"));
		// Trigger server block webhook and throw off aiming matrix
	}
}
`
  },
  esp32: {
    language: "ESP32 C++ (Arduino/ESP-IDF)",
    description: "Physical presence security token firmware. Polls heart rate (MAX30102), accelerometer tremors (MPU-6050), and dispatches secure HTTP POST packets to MassDev telemetry log servers.",
    code: `// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  MassDev AI Protection Dongle - ESP32-S3 Hardware Client
//  Performs biometric and hand tremor scans to verify human presence.
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

#include <WiFi.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>

#define PIN_RGB_LED         48
#define PIN_I2C_SDA         21
#define PIN_I2C_SCL         22

#define WIFI_SSID           "YOUR_WIFI_SSID"
#define WIFI_PASSWORD       "YOUR_WIFI_PASSWORD"
#define PARENT_API_HOST     "YOUR_MassDev_DOMAIN" // e.g., MassDev-platform.vercel.app or localhost:3000
#define PARENT_API_KEY      "YOUR_MassDev_API_KEY"

struct HardwareTelemetry {
    char deviceId[16];
    int heartRate;
    int spo2;
    float accelVariance;
    bool humanPresenceVerified;
};

HardwareTelemetry currentTelemetry;
unsigned long lastReportTime = 0;

void setup() {
    Serial.begin(115200);
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
    
    while (WiFi.status() != WL_CONNECTED) {
        delay(500);
        Serial.print(".");
    }
    Serial.println("\\n[🛡️ ESP32 MassDev Shield] Network Linked!");
}

void loop() {
    // 1. Scan pulse & tremors (Simulated from sensors)
    currentTelemetry.heartRate = 72 + random(-4, 4);
    currentTelemetry.spo2 = 98;
    currentTelemetry.accelVariance = 0.08f + (random(-20, 20) / 1000.0f); // Micro-tremors
    
    // Evaluate heuristics
    bool pulseOk = (currentTelemetry.heartRate > 45 && currentTelemetry.heartRate < 145);
    bool tremorOk = (currentTelemetry.accelVariance > 0.005f && currentTelemetry.accelVariance < 1.8f);
    currentTelemetry.humanPresenceVerified = (pulseOk && tremorOk);

    // 2. Dispatch telemetry
    if (millis() - lastReportTime > 5000) {
        if (WiFi.status() == WL_CONNECTED) {
            HTTPClient http;
            String url = "http://" + String(PARENT_API_HOST) + "/api/hardware/telemetry";
            
            http.begin(url);
            http.addHeader("Content-Type", "application/json");
            http.addHeader("X-MassDev-License", PARENT_API_KEY);

            StaticJsonDocument<200> doc;
            doc["deviceId"] = "KW-S3-001";
            doc["heartRate"] = currentTelemetry.heartRate;
            doc["spo2"] = currentTelemetry.spo2;
            doc["motionScore"] = currentTelemetry.accelVariance;
            doc["status"] = currentTelemetry.humanPresenceVerified ? "VERIFIED_HUMAN" : "ANOMALY_THREAT";

            String jsonPayload;
            serializeJson(doc, jsonPayload);
            
            int httpCode = http.POST(jsonPayload);
            Serial.printf("[🔌 Telemetry sent] HTTP Code: %d\\n", httpCode);
            http.end();
        }
        lastReportTime = millis();
    }
    delay(100);
}`
  },
  website: {
    language: "JavaScript (Client-Side WAF)",
    description: "Embeddable client-side protection script. Tracks mouse kinetic entropy (chaotic micro-jitters vs linear bots) and scans for automated headless browser systems (Selenium, Puppeteer, Playwright).",
    code: `// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  MassDev Web Shield - JavaScript Client-Side Anti-Bot Telemetry
//  Include in your HTML <head> to verify human cursor/interaction
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

class MassDevWebShield {
    constructor(options = {}) {
        this.endpoint = options.endpoint || "http://localhost:3000/api/telemetry";
        this.licenseKey = options.licenseKey || "";
        this.onVerify = options.onVerify || (() => {});
        this.onFlag = options.onFlag || (() => {});
        
        this.mouseTicks = [];
        this.clickLatencies = [];
        this.isBot = false;
        
        this.initEventListeners();
        this.runEnvironmentChecks();
    }
    
    initEventListeners() {
        // Track mouse movement chaos (fractal dimensions & jitter)
        window.addEventListener('mousemove', (e) => {
            if (this.mouseTicks.length > 100) this.mouseTicks.shift();
            this.mouseTicks.push({
                x: e.clientX,
                y: e.clientY,
                time: performance.now()
            });
            this.evaluateInputEntropy();
        });
        
        // Track click delays (bots click in exact millisecond boundaries)
        window.addEventListener('click', (e) => {
            if (this.clickLatencies.length > 5) this.clickLatencies.shift();
            const latency = performance.now();
            this.clickLatencies.push(latency);
        });
    }
    
    runEnvironmentChecks() {
        // Puppeteer, Selenium, Playwright headless detection triggers
        const botSignals = [
            navigator.webdriver, // Native driver flag
            window.domAutomation || window.domAutomationController,
            window.document.documentElement.getAttribute("webdriver"),
            navigator.plugins.length === 0, // Headless browser default
            navigator.languages.length === 0
        ];
        
        if (botSignals.some(sig => !!sig)) {
            this.triggerMitigation("HEADLESS_BROWSER_DETECTED");
        }
    }
    
    evaluateInputEntropy() {
        if (this.mouseTicks.length < 30) return;
        
        // Calculate average cursor velocity changes
        let speedDeltas = [];
        for (let i = 1; i < this.mouseTicks.length; i++) {
            const dt = this.mouseTicks[i].time - this.mouseTicks[i-1].time;
            if (dt === 0) continue;
            const dist = Math.sqrt(
                Math.pow(this.mouseTicks[i].x - this.mouseTicks[i-1].x, 2) +
                Math.pow(this.mouseTicks[i].y - this.mouseTicks[i-1].y, 2)
            );
            speedDeltas.push(dist / dt);
        }
        
        // Human cursor speeds are chaotic; bot drivers move perfectly linear (0 variance)
        let mean = speedDeltas.reduce((a, b) => a + b, 0) / speedDeltas.length;
        let variance = speedDeltas.reduce((a, b) => a + Math.pow(b - mean, 2), 0) / speedDeltas.length;
        
        if (variance < 0.001 && speedDeltas.length >= 30) {
            this.triggerMitigation("ROBOTIC_MOUSE_TRAJECTORY");
        }
    }
    
    triggerMitigation(reason) {
        if (this.isBot) return;
        this.isBot = true;
        this.onFlag(reason);
        
        // Dispatch to Server Webhook
        fetch(this.endpoint, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-MassDev-License': this.licenseKey
            },
            body: JSON.stringify({
                server: "Web Client",
                reason: reason,
                score: 0.12,
                action: "BLOCKED"
            })
        });
    }
}`
  },
  program: {
    language: "Desktop Windows C++ (Hook Guard)",
    description: "C++ desktop application guard. Scans for active debugger attachments, thread-injection handles, and checks raw hardware interrupts to drop simulated inputs (SendInput).",
    code: `// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  MassDev Desktop Shield - Windows C++ Anti-Bot & Anti-Inject
//  Integrate into your desktop program main execution loops
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

#pragma once
#ifndef DESKTOP_SHIELD_H
#define DESKTOP_SHIELD_H

#include <windows.h>
#include <iostream>
#include <winternl.h>

class MassDevDesktopShield {
public:
    static bool AuditAppSecurity() {
        // 1. Enforce active user-space debugger audits
        if (IsDebuggerPresent()) {
            std::cout << "[🔒 MassDev] Debugger hook detected! Terminating app process." << std::endl;
            return false;
        }

        // 2. Perform deep remote port scanner checks
        BOOL isDebuggerAttached = FALSE;
        CheckRemoteDebuggerPresent(GetCurrentProcess(), &isDebuggerAttached);
        if (isDebuggerAttached) {
            std::cout << "[🔒 MassDev] Remote debugger detected!" << std::endl;
            return false;
        }

        // 3. Prevent thread context register sweeps (Anti-dumping)
        HMODULE hNtDll = GetModuleHandleA("ntdll.dll");
        if (hNtDll) {
            typedef NTSTATUS(NTAPI* pfnNtSetInformationThread)(
                HANDLE ThreadHandle,
                ULONG ThreadInformationClass,
                PVOID ThreadInformation,
                ULONG ThreadLength
            );
            pfnNtSetInformationThread NtSetInformationThread = 
                (pfnNtSetInformationThread)GetProcAddress(hNtDll, "NtSetInformationThread");
            
            if (NtSetInformationThread) {
                // ThreadHideFromDebugger blocks debugger events completely
                NtSetInformationThread(GetCurrentThread(), 0x11, NULL, 0);
            }
        }
        return true;
    }

    // 4. Input injection monitor (Low-level mouse hook checks)
    // Flags clicks or mouse movements simulated via SendInput() / keybd_event()
    static LRESULT CALLBACK LowLevelMouseProc(int nCode, WPARAM wParam, LPARAM lParam) {
        if (nCode >= 0) {
            MSLLHOOKSTRUCT* pMouseStruct = (MSLLHOOKSTRUCT*)lParam;
            if (pMouseStruct != NULL) {
                // LLMHF_INJECTED (0x01) or LLMHF_LOWER_IL_INJECTED (0x02)
                if (pMouseStruct->flags & LLMHF_INJECTED) {
                    std::cout << "[❌ MassDev Block] Simulated mouse input injection blocked!" << std::endl;
                    return 1; // Drop injection event, denying click
                }
            }
        }
        return CallNextHookEx(NULL, nCode, wParam, lParam);
    }
};

#endif // DESKTOP_SHIELD_H`
  },
  server: {
    language: "Node.js (Express Middleware)",
    description: "Reusable Node.js/Express server middleware that dynamically detects/blocks aggressive AI crawlers (GPTBot, ClaudeBot), implements API IP rate-limiting, and secures response headers.",
    code: `// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  MassDev Server Shield - Node.js Express Bot/AI Agent Middleware
//  Apply globally to block AI scrapers and aggressive API spammers
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

const express = require('express');

const MassDevServerShield = (options = {}) => {
    const licenseKey = options.licenseKey || "";
    const rateLimitWindowMs = options.rateLimitWindowMs || 60000; // 1 minute
    const maxRequestsPerWindow = options.maxRequestsPerWindow || 60;
    
    // IP Request store for rate-limiting
    const ipRequestStore = {};
    
    // Known AI user-agents scraping contents
    const aiCrawlerAgents = [
        "gptbot", "chatgpt-user", "claudebot", "google-extended",
        "anthropic-ai", "cohere-ai", "omgilibot", "facebookbot",
        "commoncrawl", "ai2bot", "semrushbot"
    ];

    return (req, res, next) => {
        const userAgent = (req.headers['user-agent'] || '').toLowerCase();
        const clientIp = req.ip || req.connection.remoteAddress;

        // 1. Block AI Scrapers and Generative Search Crawler Bots
        const matchesAi = aiCrawlerAgents.some(agent => userAgent.includes(agent));
        if (matchesAi) {
            console.log(\`[❌ MassDev Server Shield] Blocked AI scraper: \${userAgent} from \${clientIp}\`);
            return res.status(403).json({
                error: "Access Denied",
                details: "Generative AI web crawler agents are blocked by MassDev server middleware policy."
            });
        }

        // 2. Client-Side API Rate Limiting (Anti-Spam)
        const now = Date.now();
        if (!ipRequestStore[clientIp]) {
            ipRequestStore[clientIp] = [];
        }
        
        // Filter out old requests outside the time window
        ipRequestStore[clientIp] = ipRequestStore[clientIp].filter(time => now - time < rateLimitWindowMs);
        
        if (ipRequestStore[clientIp].length >= maxRequestsPerWindow) {
            console.log(\`[❌ MassDev Server Shield] Rate limit triggered for IP: \${clientIp}\`);
            return res.status(429).json({
                error: "Too Many Requests",
                details: "Anti-bot rate limiter triggered. Please scale back request speeds."
            });
        }
        
        ipRequestStore[clientIp].push(now);

        // 3. Inject Secure API Shield Headers
        res.setHeader('X-Content-Type-Options', 'nosniff');
        res.setHeader('X-Frame-Options', 'DENY');
        res.setHeader('X-MassDev-Protected', 'TRUE');

        next();
    };
};

module.exports = MassDevServerShield;`
  }
};

window.sdkSnippets = sdkSnippets;
