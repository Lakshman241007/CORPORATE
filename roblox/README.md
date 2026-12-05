# CORPORATE — Native Roblox Studio Main Menu (Luau + Rojo)

A native **Roblox Studio (`Luau` + `Rojo`)** implementation of the **CORPORATE — Company Management Simulator** main menu, preserving the exact visual theme, palette, layout, animations, and content.

---

## Project Structure

```text
roblox/
├── default.project.json
├── CORPORATE.rbxl              # Pre-built Roblox Studio place file (ready to open & Play)
├── README.md
└── src/
    ├── server/
    │   └── MainMenuSetup.server.luau
    ├── client/
    │   └── MainMenuBoot.client.luau
    └── shared/
        └── MainMenu/
            ├── MainMenuController.luau
            ├── SettingsManager.luau
            ├── AudioManager.luau
            ├── AudioConfig.luau
            ├── Theme.luau
            ├── PixelSprites.luau
            ├── PixelBox.luau
            ├── OfficeBackground.luau
            ├── CorporateLogo.luau
            ├── PixelMenuButton.luau
            ├── EarlyAccessPanel.luau
            ├── BottomDock.luau
            └── MenuModal.luau
```

---

## How to Open & Run in Roblox Studio

### Option A — Open the Pre-Built Place File Directly (Fastest)
1. Open **Roblox Studio**.
2. Open [CORPORATE.rbxl](file:///c:/Users/laksh/OneDrive/Desktop/CORPORATE/CORPORATE/roblox/CORPORATE.rbxl) (`File -> Open from File...` or double-click it).
3. Press **F5** (**Play**) to run the main menu directly inside Roblox Studio.

### Option B — Live Sync with Rojo
```powershell
# Serve live changes into Roblox Studio
rojo serve roblox/default.project.json

# Or rebuild CORPORATE.rbxl after editing .luau files
rojo build roblox/default.project.json -o roblox/CORPORATE.rbxl
```

---

## Audio Configuration
Verified free Creator Store assets (`APMOfficial` ambient synth loop + official `Roblox` UI SFX) are configured out of the box in `roblox/src/shared/MainMenu/AudioConfig.luau`. You can replace any `rbxassetid://<ID>` value there with custom uploaded sounds at any time.
