<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=gradient&customColorList=12,20,24&height=220&section=header&text=Claude%20ESP&fontSize=64&fontColor=ffffff&animation=twinkling&fontAlignY=36&desc=ESP%20%E2%80%A2%20aim%20assist%20%E2%80%A2%20configs%20%E2%80%A2%20Clawd%20%F0%9F%A6%80&descAlignY=58&descSize=18" alt="Claude ESP" />

<a href="https://git.io/typing-svg"><img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=20&pause=1200&color=D97757&center=true&vCenter=true&width=660&lines=ESP+that+works+without+the+Drawing+library;Aim+assist+and+a+mobile+friendly+trigger+bot;Pick+your+config+on+startup;Meet+Clawd%2C+your+tiny+pixel+assistant;%F0%9F%8E%84+Pixel+snow+included" alt="Typing SVG" /></a>

<br/>

![Roblox](https://img.shields.io/badge/Roblox-Luau-E2231A?style=for-the-badge&logo=roblox&logoColor=white)
![Rayfield](https://img.shields.io/badge/UI-Rayfield%20Gen2-7C3AED?style=for-the-badge)
![Orion](https://img.shields.io/badge/Config%20menu-Orion-0EA5E9?style=for-the-badge)
![Version](https://img.shields.io/badge/version-6.0-D97757?style=for-the-badge)
![Mobile](https://img.shields.io/badge/mobile-friendly-22C55E?style=for-the-badge)
![Vibecoded](https://img.shields.io/badge/vibecoded-100%25-ff69b4?style=for-the-badge)
![Made with Claude](https://img.shields.io/badge/made%20with-Claude-D97757?style=for-the-badge&logo=anthropic&logoColor=white)

</div>

```text
      ❄    ·    ✦    ❄         ·     ❄
   ·        ❄         ·    ✦        ·

          ███████
          █ ███ █         "Hi! I'm Clawd."
          █ ███ █
        ███████████
        ███████████
          ███████
          █ █ █ █
```

---

## 🤖 Vibecoded, made with Claude

This whole project is **vibecoded**. I (a human with ideas, testing and opinions) describe what I want, and **Claude** (made by Anthropic) writes the code, one prompt at a time: the ESP, the aim assist, the menus, the config system, Clawd, all of it. I'm still learning C++, Python and HTML, so this is a "vibes first" project, not polished software.

Newer features are written faster than they're tested, so expect rough edges. If something breaks, open an issue and say which game, which executor and what you did.

> Not affiliated with or endorsed by Roblox or Anthropic.

---

## 🆕 Latest update: v6.0

Released **2026-12-15**

- 🦴 **Skeleton ESP** (R15 and R6) with its own tab: color, thickness, opacity, max distance and a wall check.
- 🎨 **Custom friend highlights.** Your Roblox friends get their own color and a `[Friend]` tag, plus a custom list like `Bob=FF0000, Alice`.
- ⚡ **Performance mode** (new Performance tab): 30Hz ESP, fewer players, no chams, slower wall checks, Clawd/snow/mini player at 30Hz, and an optional graphics boost (shadows, post effects, particles, quality).
- 📦 **Performance (built-in) config**: boxes + faint tracers out to 10000 studs, everything else off, aim assist off at 35% strength.
- ⌨️ **Keybinds tab**: pick a feature, a key (or a combination like F3+E), create it, then search and delete your keybinds from a list. Keybinds are saved with your configs.
- 🔘 **Floating buttons**: a draggable, phone friendly button for any feature, switched on at the bottom of each feature tab (off by default).
- ✏️ **Drawing library toggle** in Settings (chams stay highlights). It falls back to the normal ESP when the executor has no Drawing support.
- 📏 Max distance sliders now go up to **10000 studs**.

---

## ✨ Features

| | |
|---|---|
| 📦 **Boxes** | Corner or full boxes that follow the torso or root, fill, team color, width, wall check |
| 📏 **Tracers** | Torso / head / feet, 4 color modes, max players, fade, wall check |
| 🏷️ **Names** | Display names, distance, team names, above or below the box |
| ❤️ **Health** | Left/right bar, gradient or solid, optional HP number |
| 🙋 **Show myself** | ESP on your own character (on by default) |
| 🦴 **Skeleton** | R15 and R6 bones, color, thickness, distance, wall check |
| 🎨 **Friend highlights** | Friends and a custom list get their own color and tag |
| ⚡ **Performance mode** | Big FPS boost, plus a Performance (built-in) config |
| ⌨️ **Keybinds** | Any feature on a key or a combination like F3+E |
| 🔘 **Floating buttons** | Draggable on-screen toggle buttons for phones |
| 🟣 **Chams** | Fill + outline, team color, see-through-walls, wall check |
| 🎯 **Crosshair** | Center or follow cursor, hit brackets with a lock-on animation |
| 🧲 **Aim assist** | Head / torso / root, prediction, ping compensation, bots, auto trigger, FOV circle or auto detection |
| 🔘 **Aim button** | Floating on/off button for phones, draggable, changes color |
| 🔔 **Behind alert** | Notification when someone is behind you |
| 🤖 **Bots** | Optional ESP for NPCs |
| 🔪 **MM2** | Role colors, murderer-only aim, dropped gun ESP + notification |
| 🦀 **Clawd** | A pixel mascot with emotes, props and a cage |
| 🎵 **Music** | Vibe mode, custom songs, a customizable mini player and a visualizer |
| 🧰 **Universal** | WalkSpeed / JumpPower / Gravity / FOV (never saved) and a list of well-known scripts |
| 🗂️ **Configs** | Pick or create a config on startup, set a default |
| ➡️ **Arrows** | Edge-of-screen arrows to players you can't see |
| 🎮 **Profiles** | Each game can load its own config |
| 📊 **FPS counter** | Any corner of the screen, with your ping |
| 🎄 **Pixel snow** | Seasonal, optional |

**No Drawing library needed** (but there's an optional Drawing mode in Settings if you want it). Everything is built from regular Roblox GUI objects and `Highlight`s, so it works on executors that fail the Drawing test.

**Less clutter:** every feature has its own opacity slider, plus a master opacity and a "max players shown" limit, a refresh rate and a wall-check rate in Settings.

---

## 🚀 Quick start

1. Download `ClaudeESP.lua`.
2. Put it in your executor's **workspace** folder.
3. Run:

```lua
loadstring(readfile("ClaudeESP.lua"))()
```

Or load it straight from GitHub:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Shedeggsky/Claude-ESP/main/ClaudeESP.lua"))()
```

<details>
<summary><b>📋 Executor requirements</b></summary>

<br/>

| Needed for | Functions |
|---|---|
| Running at all | `loadstring`, `game:HttpGet` |
| Configs | `writefile`, `readfile`, `isfile`, `listfiles`, `delfile`, `makefolder`, `isfolder` |
| Local songs | `getcustomasset` |
| Trigger bot (touch) | `VirtualInputManager` |
| Trigger bot (mouse) | `mouse1click` (or `VirtualInputManager`), optional `mousemoveabs` / `mouse1press` |
| Hiding the UI better | `gethui` (optional) |

Written and tested by the author on **Arceus X Neo** (mobile). Other executors should work if they have the functions above, but they aren't tested. Without the file functions the script still runs, you just can't save configs.

</details>

---

## 🗂️ Config menu

When the script starts, a **Choose config** menu appears (it uses the Orion library). It shows for everyone, every time, unless you set a default.

| Button | What it does |
|---|---|
| **New Config** | Starts the regular Claude ESP with default settings |
| **Config selector → Use** | Loads the config you picked |
| **Rename / Duplicate / Delete** | Manage your saved configs |
| **Use as default config** | Loads that config automatically every session and skips this menu |

The list always starts with **MM2 (built-in)**, a ready-made config for Murder Mystery 2. It can't be renamed or deleted, but you can duplicate it.

Once you choose, the Rayfield UI opens with that config applied. Inside it there's a **Config** tab with the same tools: `selector` · `Use` · `Save over selected` · `Save as new` · `Rename` · `Duplicate` · `Delete` · `Reset to defaults` · `Use as default config`.

To see the startup menu again after setting a default, turn off **Use as default config** in the Config tab.

**Nothing saves automatically.** Settings are only written when you press Save. Your configs are plain JSON files in `ClaudeESP/Configs/`.

---

## 🧲 Aim assist

Find everything in the **Aim Assist** tab. It's off by default.

**Aiming**
- **Aim at:** Head, Torso or HumanoidRootPart.
- **Target priority:** closest to crosshair, closest distance, or lowest health.
- **Strength:** 100 is a hard lock. Lower values gently pull your view toward the target while you can still steer.
- **Wall Check:** ignores players behind walls.
- **Team Check:** ignores teammates.
- **Skip teams:** a toggle for every team in the game. Switch on the ones the aim assist and the trigger should never target.
- **Prediction:** leads moving targets. *Zigzag smoothing* averages out sudden direction changes, so a player zigzagging gets aimed at in the middle.
- **Switching targets:** it re-picks the closest player as you move your camera. **Switch sensitivity** controls how clearly and how long another player has to be better before it switches, so small camera movements don't swap targets.

**FOV**
- **FOV Circle:** only players inside a fixed circle are picked.
- **Auto detection:** an adaptive range. The circle stretches to find the nearest player and shrinks onto your target.

**🔘 Floating aim button (mobile)**
- Tap it to turn aim assist on or off. It's green when on, red when off.
- Drag it to move it. It only reacts to the finger that touched it, so using the camera or joystick won't drag it around. You can also lock its position.

**🎯 Auto Trigger**

| Setting | What it does |
|---|---|
| Trigger mode | **Crosshair Mode** fires when a player is in the crosshair. **Cursor Mode** fires when a player is under the cursor. |
| Trigger taps their | **Any visible part**, **Head**, **Torso** or **HumanoidRootPart**. The head / torso / root hit area scales with their size, so small avatars work. |
| Tap / click position | **At the target**, **Screen center**, or **Custom point**. Drag the **TAP** marker onto your game's shoot button. |
| Trigger input | Auto (touch on phones, mouse click on PC), Touch, Mouse click, or Tool Activate |
| Keep firing if they stay inside for | Default 300 ms. After this time it stops single shots and keeps firing. |
| Keep-firing style | **Spam tap** or **Hold**, because some games tap and some hold |
| Spam tap rate / Delay between shots / Leeway | Fine tuning |
| Test fire | Sends one shot at the screen center so you can check your input |

The trigger works with or without aim assist turned on.

**🔪 In MM2:** if you're the sheriff or hero, aim assist and the trigger only lock onto the **murderer**, never innocents. Other games are untouched (it detects MM2 by its place id, with a *Force MM2 mode* toggle for private servers).

---

## 🦀 Meet Clawd

Clawd is a tiny pixel assistant who lives in the bottom corner of your screen.

| State | When |
|---|---|
| 😌 Idle / walking | Wanders along the bottom of the screen (optional) |
| 👉 Pointing | Your crosshair can hit a player |
| ❗ Alert | Someone is behind you |
| 😖 Hurt | You took damage |
| 🥰 Happy | Click him to pet him |
| 😴 Sleeping | You've been idle for a while |
| 🎧 Vibing | Vibe mode: he sits down and plays music |
| 🪂 Grabbed | Drag him around, let go and he falls and bounces |

He also blinks, chats and greets you on load.

**Emotes:** `Wave` · `Cheer` · `Jump` · `Spin` · `Dizzy` · `Laugh` · `Think` · `Salute` · `Heart`. Play one from the Clawd Settings tab, or let him do random ones.

**Hats:** `Party hat` · `Crown` · `Headphones` · `Top hat` · `Santa hat` · `Cat ears` · `Bunny ears` · `Halo` · `Wizard hat` · `Cap` · `Sunglasses` · `Propeller`

**Props:** spawn things for him to play with from the Clawd Settings tab. You can drag them around, and they fall to the floor.

| Prop | What Clawd does |
|---|---|
| 📦 Box, Table | Hops on top and tells you he owns it now |
| 🪑 Chair | Sits down |
| 🛏️ Bed | Sleeps |
| 🧱 Wall | Walks into it and complains |
| 🔒 Cage | Gets locked in if you drop it on him, and keeps apologizing ("I'm sorry!") |
| 🌱 Plant, 💡 Lamp, 📺 TV, 🎄 Christmas tree | Wanders over and comments |
| ⚽ Ball | Kicks it (tap it to kick it yourself) |

*(He has at least one rare secret. Good luck.)*

### 🧰 Universal tab

- **Sliders:** WalkSpeed, JumpPower, Gravity and Camera FOV. They start at the game's own values and do nothing until you move them. WalkSpeed and JumpPower are put back after you respawn.
- **Not saved:** these sliders are not part of any config, so every session starts clean. A **Reset** button, and unloading the script, put everything back to the game's defaults.
- **Scripts (loaded only when you press the button):** Infinite Yield (the official source), SimpleSpy, Dex Explorer, Reviz Admin, Cobalt and an Executor Test.
- These run third-party code with your executor's full access. Only load scripts you trust.

> Not saving a setting does not make it invisible. Many games check WalkSpeed, JumpPower and gravity on the server, so changing them can still get you flagged.

### 🎵 Music, the mini player and the visualizer

- Vibe mode plays a default song and lets you add more. The **mini player** shows the song, a progress bar and prev / play / next buttons. Drag it anywhere or snap it to a corner, and change its opacity, size, roundness, border and colors. You can show a volume slider, tap the bar to seek, or hide it when nothing is playing.
- The **visualizer** reacts to the song's loudness (Roblox only exposes loudness, not a real frequency spectrum, so the bars each move a little differently to look like one).
- **Add by id:** type an asset id, or `id|name`. Custom songs are always saved in `ClaudeESP/songs.json`.
- **Add your own files:** drop them in `workspace/ClaudeESP/Songs`, then press **Rescan songs folder**.
- Roblox only plays **mp3** and **ogg**. For `.m4a` or `.opus`, convert first: `ffmpeg -i song.m4a song.mp3`.
- Some audio ids are blocked from playing in games you don't own. Clawd will tell you if a song doesn't load.

---

## 🔪 Murder Mystery 2

Open the **MM2** tab (or load the built-in MM2 config):

- 🟢 Innocent · 🔴 Murderer · 🔵 Sheriff · 🟡 Hero (once the sheriff is dead)
- **Role colors** tint boxes, tracers, names and chams.
- **Role highlights** are an optimized version with one network check per second, and only recolor when a role changes.
- **Dropped gun ESP** highlights the gun when the sheriff dies, and there's an optional **notification** when it drops. It reacts to the gun appearing, so it isn't checking every frame.
- Roles come from the game's `GetPlayerData` remote. If a game update changes it, this may stop working.

All of it is **off by default**.

---

## 📜 Changelog

### v6.0 — Skeleton, keybinds and performance *(2026-12-15)*
- ➕ **Skeleton** tab, **Friends** tab, **Performance** tab and **Keybinds** tab
- ➕ **Performance mode**, the **Performance (built-in)** config and an optional graphics boost
- ➕ **Floating buttons** for every feature tab (off by default) with size, opacity and lock settings
- ➕ **Draw the ESP with the Drawing library** toggle in Settings
- 🔧 Max distance sliders go up to 10000 studs

### v5.9 — Show myself and performance *(2026-12-15)*
- ➕ **Show myself** ESP option, on by default
- ⚡ Cached property writes, flicker-free show/hide, cached player parts
- ⚡ Throttled wall checks (new **Wall-check rate** slider), hit check and behind alert
- 🔧 Clawd's sprite check no longer builds a string every frame

### v5.8 — Skip teams *(2026-12-13)*
- ➕ Per-team **Skip** toggles for the aim assist and the trigger bot

### v5.7 — Profiles, hold to aim and quality of life *(2026-12-09)*
- ➕ Per-game config profiles
- ➕ Hold-to-aim mode, ignore friends / ignore list, off-screen arrows, held item in names
- ➕ Auto performance mode, music ducking, shuffle and repeat
- ➕ Clawd lag reactions and break reminders
- ➕ Update checker (reads `version.txt` from the repo)

### v5.6 — Dropped gun fix *(2026-12-08)*
- 🔧 Dropped gun ESP now finds the gun inside the map model
- ➕ "Dropped gun!" label and an off-screen arrow, plus a **Check game detection** button

### v5.5 — Visualizer, mini player options and the Universal tab *(2026-12-07)*
- ➕ **Visualizer** (bars / mirrored / dots) in the mini player or at the bottom of the screen
- ➕ Mini player: drag to move, roundness, border, title size, bar thickness, seek by tapping, volume slider, hide when idle
- ➕ **Universal** tab: WalkSpeed, JumpPower, Gravity, Camera FOV (not saved), plus Infinite Yield, SimpleSpy, Dex Explorer and more
- 🔧 Universal values are restored to the game's own values when you unload

### v5.4 — Any visible part, tap point, ping and bots *(2026-12-07)*
- ➕ **Any visible part** trigger target, and instant touch / click sending
- ➕ **Tap / click position** with a draggable **TAP** marker (for custom shoot buttons)
- ➕ **Ping compensation** (auto) and a ping readout on the FPS counter
- ➕ **Aim at bots (NPCs)** with ragdoll / dead body detection (bots that stop moving)
- 🔧 Default vibe song replaced with Lo-Fi Chill A

### v5.3 — Small avatars, boxes and autoplay *(2026-12-06)*
- ➕ **Trigger taps their** Head / Torso / HumanoidRootPart, with a hit area that scales with size on screen
- ➕ **Box follows** HumanoidRootPart or Torso
- 🔧 Boxes use head / hip height instead of the bounding box, so thrown knives and effects can't stretch them
- 🔧 Autoplay now also watches the song position, so custom songs advance on every executor

### v5.2 — Trigger bot rewrite *(2026-12-05)*
- ➕ Trigger modes: **Crosshair Mode** and **Cursor Mode**
- ➕ Fires a touch (mobile) or a mouse click (PC), with a **Trigger input** picker
- ➕ If a target stays inside for a set time (default 300 ms), it keeps firing with **spam tap** or **hold**
- ➕ **Follow cursor** is available on mobile again (the cursor is your last touch)
- ➕ **Test fire** button, plus leeway, shot delay and spam rate sliders
- 🔧 The trigger no longer needs a Tool or aim assist to be on

### v5.1 — Aim assist overhaul, MM2 and Clawd
- ➕ Aim assist: **Wall Check**, **Team Check**, **Prediction**, **Auto Trigger**
- ➕ MM2 rules: sheriff / hero only lock the murderer, and only inside MM2
- ➕ FOV Circle or **Auto detection**, plus **Switch sensitivity**
- ➕ Dropped gun ESP and notification on the MM2 tab
- ➕ Clawd **emotes**, **props** (box, table, chair, wall, cage, bed and more) and the cage lines
- 🔧 The aim button only follows the finger that grabbed it
- 🔧 Aim assist re-picks the closest player as you move the camera

### v5.0 — Aim assist and the mini player
- ➕ **Aim Assist** tab with a floating on/off button
- ➕ **Mini music player** in any corner

### v4.2 — Default config
- ➕ **Use as default config** toggle in the startup menu and the Config tab
- 🔧 Autoplay now moves to the next custom song

### v4.1 — Christmas Update
- ➕ Pixel snow and Santa Clawd

<details>
<summary><b>Older versions</b></summary>

<br/>

### v4.0 — Config menu
- ➕ Startup **Choose config** menu (Orion) with New / Use / Rename / Duplicate / Delete
- ➕ Built-in **MM2** config and a **Config** tab
- ➖ Removed automatic saving, so configs only save when you press Save

### v3.2 — Bots
- ➕ Optional **bot (NPC) detection**
- 🔧 MM2 role colors are now off by default

### v3.1 — MM2 highlights
- ➕ Optimized MM2 role highlights (cached, one check per second)

### v3.0 — Quality of life
- ➕ Team colors, wall checks, FPS counter, opacity sliders, hit brackets customization
- ➕ MM2 role colors and 9 more Clawd hats
- 🔧 Clawd no longer flickers, tracers no longer show players behind you

### v2.x — Clawd and music
- ➕ Clawd moves to the bottom corner, gets grabbed, plays music, blinks and sleeps
- ➕ Per-feature tabs, custom songs, tracer settings

### v2.0 — Rayfield rewrite
- ➕ Rebuilt on **Rayfield Gen2** with tracers, boxes, names, health and chams

### v1.0 — First version
- ➕ ESP and crosshair that work without the Drawing library

</details>

---

## 🔔 Update check

On load the script reads `version.txt` from the repo (`https://raw.githubusercontent.com/Shedeggsky/Claude-ESP/main/version.txt`) and compares it with its own version. If it's newer you get a notification. To use it, put a file named `version.txt` next to `ClaudeESP.lua` that contains only the version number (for example `5.9`) and update it with each release. You can turn the check off in Settings.

---

## ❓ Troubleshooting

<details>
<summary><b>The trigger bot doesn't shoot</b></summary>

<br/>

Open the Aim Assist tab and press **Test fire** while trying each **Trigger input** (Touch, Mouse click, Tool Activate). Games read shots in different ways, so one of them usually works. If a game wants you to hold, set **Keep-firing style** to **Hold**.

</details>

<details>
<summary><b>The aim button moves when I use the camera</b></summary>

<br/>

Turn on **Lock button position** in the Aim Assist tab.

</details>

<details>
<summary><b>Nothing happens / the menu doesn't appear</b></summary>

<br/>

Check that your executor supports `loadstring` and `game:HttpGet`. If a game blocks HTTP requests, the UI libraries can't load.

</details>

<details>
<summary><b>Configs don't save</b></summary>

<br/>

Your executor probably doesn't have `writefile` / `delfile` / `listfiles`. The script still works, you just can't keep configs.

</details>

<details>
<summary><b>A song won't play</b></summary>

<br/>

Roblox only plays mp3/ogg, and some audio ids are blocked outside of games you own. Try another id, or convert your file to mp3.

</details>

<details>
<summary><b>Chams disappear on some players</b></summary>

<br/>

Roblox only allows about 31 `Highlight`s at once. Lower the **max players shown** limit in Settings.

</details>

---

## 📁 Files it creates

| Path (in your executor's workspace) | What |
|---|---|
| `ClaudeESP/Configs/*.json` | Your saved configs |
| `ClaudeESP/default.txt` | Which config loads automatically |
| `ClaudeESP/profiles.json` | Which config each game loads |
| `ClaudeESP/songs.json` | Custom songs you added by id |
| `ClaudeESP/Songs/` | Drop your own mp3/ogg files here |

---

## ⚠️ Disclaimer

This project is for **educational and entertainment purposes**. Using scripts in Roblox experiences can break Roblox's Terms of Service and may get your account banned. Aim assist and trigger bots give an unfair advantage and can ruin other people's games. **Use at your own risk**, and don't use it to spoil the fun for others.

## 🙏 Credits

- **[Rayfield](https://docs.sirius.menu/rayfield-gen2)** by Sirius, the main UI
- **[Orion](https://github.com/jensonhirst/Orion)** by jensonhirst, the startup config menu
- **Claude** by Anthropic, which wrote the code 🦀
- Everything else: vibes

<div align="center">

<br/>

<img src="https://capsule-render.vercel.app/api?type=waving&color=gradient&customColorList=12,20,24&height=120&section=footer&animation=twinkling" alt="footer" />

*Vibecoded with Claude ·  🎄 Merry Christmas*

</div>
