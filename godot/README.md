# CORPORATE — Native Godot 4 Main Menu

A native **Godot 4.7.2** (GDScript) recreation of the **CORPORATE — Company Management Simulator** main menu, preserving the handcrafted 640×360 modern HD pixel-art sunset executive office, animated UI components, procedural stereo ambient music, synthesized pixel SFX, and responsive desktop/compact layouts.

---

## Godot Version

- **Engine:** Godot Engine `4.7.2-stable` (`4.7.2.stable.official.ed1daf0bf`)
- **Language:** GDScript
- **Renderer:** `gl_compatibility` with nearest-neighbor canvas texture filtering and pixel snapping enabled

---

## Project Structure

```text
godot/
├── project.godot
├── default_bus_layout.tres
├── .gitignore
├── README.md
├── scenes/
│   ├── main/
│   │   └── main_menu.tscn
│   ├── office/
│   │   └── office_background.tscn
│   ├── components/
│   │   ├── corporate_logo.tscn
│   │   ├── pixel_box.tscn
│   │   ├── pixel_sprite.tscn
│   │   ├── pixel_menu_button.tscn
│   │   ├── early_access_panel.tscn
│   │   └── bottom_dock.tscn
│   │   └── menu_modal.tscn
│   └── modals/
│       ├── play_modal.tscn
│       ├── company_modal.tscn
│       ├── leaderboard_modal.tscn
│       ├── updates_modal.tscn
│       ├── settings_modal.tscn
│       ├── credits_modal.tscn
│       ├── early_access_modal.tscn
│       └── pillar_modal.tscn
├── scripts/
│   ├── main/
│   │   └── main_menu.gd
│   ├── office/
│   │   ├── office_background.gd
│   │   ├── pixel_primitives.gd
│   │   ├── office_skyline.gd
│   │   ├── office_bookshelf.gd
│   │   └── office_furniture.gd
│   ├── components/
│   │   ├── corporate_logo.gd
│   │   ├── pixel_box.gd
│   │   ├── pixel_sprite.gd
│   │   ├── pixel_menu_button.gd
│   │   ├── early_access_panel.gd
│   │   ├── bottom_dock.gd
│   │   └── menu_modal.gd
│   ├── modals/
│   │   ├── play_modal.gd
│   │   ├── company_modal.gd
│   │   ├── leaderboard_modal.gd
│   │   ├── updates_modal.gd
│   │   ├── settings_modal.gd
│   │   ├── credits_modal.gd
│   │   ├── early_access_modal.gd
│   │   └── pillar_modal.gd
│   ├── audio/
│   │   └── audio_manager.gd
│   └── utilities/
│       ├── fonts.gd
│       ├── pixel_sprites.gd
│       ├── settings_manager.gd
│       └── ui_styles.gd
└── assets/
    ├── audio/
    │   ├── ambient_menu_loop.wav
    │   ├── sfx_hover_primary.wav
    │   ├── sfx_hover.wav
    │   ├── sfx_dock_hover.wav
    │   ├── sfx_click.wav
    │   ├── sfx_play_start.wav
    │   └── sfx_close.wav
    ├── fonts/
    │   ├── Outfit-Medium.ttf
    │   ├── Outfit-SemiBold.ttf
    │   ├── Outfit-Bold.ttf
    │   ├── Outfit-ExtraBold.ttf
    │   ├── Outfit-Black.ttf
    │   └── PixelifySans.ttf
    └── sprites/
        ├── play.png
        ├── company.png
        ├── trophy.png
        ├── megaphone.png
        ├── settings.png
        ├── credits.png
        ├── hire.png
        ├── develop.png
        ├── grow.png
        └── crown.png
```

---

## How to Open in Godot

1. Launch **Godot Engine 4.7.2** (or newer Godot 4.x).
2. Click **Import** in the Project Manager.
3. Select `godot/project.godot` and click **Import & Edit**.
4. Press **F5** (or click the **Play** button) to run `res://scenes/main/main_menu.tscn`.

---

## How to Run from Command Line

```powershell
# Launch the main menu directly
godot --path godot

# Launch at a specific resolution (e.g. compact portrait test)
godot --path godot --resolution 480x800
```

---

## Controls

- **Mouse / Pointer:**
  - Move cursor across the viewport for pixel-snapped skyline depth parallax.
  - Hover and click any of the 6 primary buttons (`Play`, `My Company`, `Leaderboards`, `Updates`, `Settings`, `Credits`), the **Early Access** card, or the 5 **Bottom Dock** pillars (`Build`, `Hire`, `Develop`, `Grow`, `Compete`).
  - Click outside an open modal (or click **ESC** / **Return to Menu**) to close it.
- **Keyboard:**
  - `Arrow Down` / `Arrow Up` — Navigate the 6 primary menu buttons.
  - `Enter` — Activate the currently focused button.
  - `Escape` — Close the active modal.

---

## Settings

Settings are persisted locally using Godot's `ConfigFile` (`user://settings.cfg`) via `SettingsManager` and apply immediately across audio, background parallax, logo, buttons, and modals:

- **Music & Pixel Sound Effects** (`sfx_enabled`) — Toggles the 16-second ambient lounge loop (`Music` bus) and UI SFX chimes (`SFX` bus).
- **Office Depth Parallax** (`parallax_enabled`) — Toggles pointer-driven pixel-snapped skyline parallax (`skyShiftX`).
- **Reduced Motion** (`reduced_motion`) — Disables or minimizes ambient scene animations, logo float, shine sweeps, corner sparks, and modal entrance transitions.

---

## Asset Information

- **Office Background (`640×360`):** Rendered natively in GDScript via `Image` / `ImageTexture` baking (`PixelPrimitives`, `OfficeSkyline`, `OfficeBookshelf`, `OfficeFurniture`) plus per-frame animated overlays inside a nearest-neighbor `SubViewport`—including the 4×4 Bayer-dithered sunset sky, twinkling stars, drifting clouds, flying jetliner with contrail, skyline beacons, bookcase spotlights & trailing ivy, ceiling fixtures, diamond-tufted CEO chair, mahogany desk with warm under-counter LED strip, and all 9 animated desktop props.
- **Sprite Sheets (`assets/sprites/*.png`):** 4-frame crisp pixel-art icon strips generated directly from the original sprite definitions (`play`, `company`, `trophy`, `megaphone`, `settings`, `credits`, `hire`, `develop`, `grow`, `crown`).
- **Audio (`assets/audio/*.wav`):** 16-second stereo WAV ambient loop (`Fmaj9 → Em7 → Dm9 → Cmaj9`) and 6 synthesized retro pixel UI SFX WAVs generated directly from the original synthesizer parameters.
- **Fonts (`assets/fonts/*.ttf`):** Static weights `500`–`900` of Google Fonts `Outfit` (OFL) and `Pixelify Sans` (OFL).

---

## Validation Commands

```powershell
# 1. Headless project import & editor check
godot --headless --path godot --editor --quit

# 2. Headless main scene smoke run
godot --headless --path godot --quit-after 5
```

---

## Known Limitations

- **Game Simulation & Backend Sync:** The main menu implements local Career slot selection (`Continue Career` / `New Company` feedback banner), `My Company` preview stats, and offline NPC rival `Leaderboards` preview standings (`Offline Preview Standings — Live Global CEO Leaderboards require online backend sync`). Full gameplay systems and online multiplayer services are outside the main menu scope.
- **Headless Audio Exit Notice:** Running `--headless --quit-after` terminates the main loop while Godot's headless `DummyAudioDriver` has `ambient_menu_loop.wav` active, which can log a benign `2 ObjectDB instances were leaked at exit` notice on forced headless exit; normal GUI runtime shutdown frees all resources cleanly (`0` leaks).
