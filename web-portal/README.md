# Ransom Nexus Web Portal

A premium tactical dashboard for Ransom City.

## 🚀 Quick Start

1.  **Configure API Keys**:
    *   Open `src/lib/supabase.js` and replace `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_ANON_KEY` with your project credentials from the Supabase dashboard.
2.  **Install Dependencies** (If not already done):
    ```bash
    npm install
    ```
3.  **Run Locally**:
    ```bash
    npm run dev
    ```
4.  **Build for Vercel**:
    ```bash
    npm run build
    ```

## 🛠️ Server Integration (FiveM)

1.  Go to `resources/[standalone]/zh-web-bridge/server.lua`.
2.  Enter your **Supabase URL** and **Service Role Key**.
3.  Ensure `zh-web-bridge` is started in your `server.cfg`.
4.  Use `/testbridge` in-game (as admin) to verify the connection.

## 📁 Key Features

*   **Nexus Wiki**: Categorized list of all 100+ city resources.
*   **Tactical Hub**: Live Heist/Robbery tracking.
*   **Mystic Tracker**: Real-time monitoring of multiversal puzzles and alchemical rites.
*   **The Ghost**: Dynamic Black Market vendor location tracking.

---
*Developed for Ransom City Tactical Industrial Infrastructure.*
