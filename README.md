<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=gradient&customColorList=12,20,24&height=220&section=header&text=Claude%20ESP&fontSize=64&fontColor=ffffff&animation=twinkling&fontAlignY=36&desc=pixel%20snow%20%E2%80%A2%20config%20menu%20%E2%80%A2%20Clawd%20%F0%9F%A6%80&descAlignY=58&descSize=18" alt="Claude ESP" />

<a href="https://git.io/typing-svg"><img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=20&pause=1200&color=D97757&center=true&vCenter=true&width=640&lines=ESP+that+works+without+the+Drawing+library;Tracers+%C2%B7+Boxes+%C2%B7+Names+%C2%B7+Health+%C2%B7+Chams;Your+own+configs%2C+chosen+on+startup;Meet+Clawd%2C+your+tiny+pixel+assistant;%F0%9F%8E%84+Now+with+pixel+snow" alt="Typing SVG" /></a>

<br/>

![Roblox](https://img.shields.io/badge/Roblox-Luau-E2231A?style=for-the-badge&logo=roblox&logoColor=white)
![Rayfield](https://img.shields.io/badge/UI-Rayfield%20Gen2-7C3AED?style=for-the-badge)
![Orion](https://img.shields.io/badge/Config%20menu-Orion-0EA5E9?style=for-the-badge)
![Version](https://img.shields.io/badge/version-4.1%20Christmas-D97757?style=for-the-badge)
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

This whole project is **vibecoded**. I (a human with ideas, testing and opinions) described what I wanted, and **Claude** (made by Anthropic) wrote the code, one prompt at a time: the ESP, the menus, the config system, Clawd, all of it. I'm learning C++, Python and HTML on the side, so treat this as a "vibes first" project, not a polished software product.

If something breaks, that's part of the fun: open an issue and describe what happened.

> Not affiliated with or endorsed by Roblox or Anthropic.

---

## 🎄 Latest update: v4.1 — Christmas Update

Released **2026-12-03**

- ❄️ **Pixel snow**: blocky square snowflakes that fall and sway side to side. Off by default.
- 🎅 **Santa Clawd**: a Santa hat and a "Merry Christmas!" greeting.
- 🎛️ Snow settings: amount, fall speed, pixel size, wind sway, opacity, color, twinkle.
- 💾 Everything is saved in your configs like the rest of the settings.

Find it all in **Settings → Christmas**.

---

## ✨ Features

| | |
|---|---|
| 📦 **Boxes** | Corner or full boxes, fill, team color, width, wall check |
| 📏 **Tracers** | Aim at torso / head / feet, 4 color modes, max players, fade, wall check |
| 🏷️ **Names** | Display names, distance, team names, above or below the box |
| ❤️ **Health** | Left/right bar, gradient or solid, optional HP number |
| 🟣 **Chams** | Fill + outline, team color, see-through-walls, wall check |
| 🎯 **Crosshair** | Center or follow cursor, hit brackets with a lock-on animation |
| 🔔 **Behind alert** | Notification when someone is behind you |
| 🤖 **Bots** | Optional ESP for NPCs |
| 🔪 **MM2** | Murderer / sheriff / innocent colors + optimized highlights |
| 🦀 **Clawd** | A pixel mascot that reacts to what's happening |
| 🎵 **Music** | Vibe mode plays songs (ids or your own files) |
| 🗂️ **Configs** | Pick or create a config on startup |
| 📊 **FPS counter** | Any corner of the screen |
| 🎄 **Pixel snow** | Seasonal, optional |

**No Drawing library needed.** Everything is built from regular Roblox GUI objects and `Highlight`s, so it works on executors that fail the Drawing test.

**Less clutter:** every feature has its own opacity slider, plus a master opacity and a "max players shown" limit in Settings.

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
loadstring(game:HttpGet("https://raw.githubusercontent.com/Shedeggsky/ClaudeESP/main/ClaudeESP.lua"))()
```

<details>
<summary><b>📋 Executor requirements</b></summary>

<br/>

| Needed for | Functions |
|---|---|
| Running at all | `loadstring`, `game:HttpGet` |
| Configs | `writefile`, `readfile`, `isfile`, `listfiles`, `delfile`, `makefolder`, `isfolder` |
| Local songs | `getcustomasset` |
| Hiding the UI better | `gethui` (optional) |

Written and tested by the author on **Arceus X Neo** (mobile). Other executors should work if they have the functions above, but they aren't tested. Without the file functions the script still runs, you just can't save configs.

</details>

---

## 🗂️ Config menu

When the script starts, a **Choose config** menu appears (it uses the Orion library). It shows for everyone, every time.

| Button | What it does |
|---|---|
| **New Config** | Starts the regular Claude ESP with default settings |
| **Config selector → Use** | Loads the config you picked |
| **Rename / Duplicate / Delete** | Manage your saved configs |

The list always starts with **MM2 (built-in)**, a ready-made config for Murder Mystery 2. It can't be renamed or deleted, but you can duplicate it.

Once you choose, the Rayfield UI opens with that config applied. There's also a **Config** tab in the UI:

`selector` · `Use` · `Save over selected` · `Save as new` · `Rename` · `Duplicate` · `Delete` · `Reset to defaults`

**Nothing saves automatically.** Settings are only written when you press Save. Your configs are plain JSON files in `ClaudeESP/Configs/`.

---

## 🦀 Meet Clawd

Clawd is a tiny pixel assistant who lives in the bottom corner of your screen. He stays out of the way and reacts to what's going on.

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

He also blinks, chats, greets you on load, and wears hats:
`Party hat` · `Crown` · `Headphones` · `Top hat` · `Santa hat` · `Cat ears` · `Bunny ears` · `Halo` · `Wizard hat` · `Cap` · `Sunglasses` · `Propeller`

*(He has at least one rare secret. Good luck.)*

### 🎵 Music

- Vibe mode plays a default song and lets you add more.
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
- Roles come from the game's `GetPlayerData` remote. If a game update changes it, this feature may stop working.

Both are **off by default**.

---

## 📜 Changelog

### v4.1 — Christmas Update *(2026-12-03)*
- ➕ Pixel snow with amount, speed, size, wind, opacity, color and twinkle settings
- ➕ Santa Clawd toggle

### v4.0 — Config menu
- ➕ Startup **Choose config** menu (Orion) with New / Use / Rename / Duplicate / Delete
- ➕ Built-in **MM2** config
- ➕ **Config** tab inside the Rayfield UI
- ➖ Removed automatic saving, so configs only save when you press Save

### v3.2 — Bots
- ➕ Optional **bot (NPC) detection** with its own tab, color, tag and limit
- 🔧 MM2 role colors are now off by default

<details>
<summary><b>Older versions</b></summary>

<br/>

### v3.1 — MM2 highlights
- ➕ Optimized MM2 role highlights (cached, one check per second)
- 🔧 The hero is yellow only when the sheriff is dead

### v3.0 — Quality of life
- ➕ Team colors for boxes, chams and tracers, and team names in the Names tab
- ➕ Wall check toggles in Boxes, Tracers and Chams
- ➕ FPS counter
- ➕ Opacity sliders everywhere, plus master opacity and a max players limit
- ➕ MM2 role colors
- ➕ 9 more hats for Clawd
- ➕ Hit brackets with their own size, arm length, thickness, opacity and lock-on animation
- 🔧 Tracers no longer show players behind you at the screen edges
- 🔧 Clawd no longer flickers (pixels are reused instead of rebuilt)
- 🔧 Clawd only says "Oof!" after a real fall

### v2.3 — Clawd can be grabbed
- ➕ Drag Clawd and watch him fall and bounce
- ➕ Per-feature tabs (Boxes, Tracers, Names, Health, Chams)
- ➕ Custom songs are saved

### v2.2 — Music & personality
- ➕ Vibe mode with music, custom songs, volume and playlist controls
- ➕ Blinking, sleeping, chatter, reactions to damage, petting
- ➕ Tracer settings: color modes, max distance, max players, opacity

### v2.1 — Clawd becomes an assistant
- ➕ Clawd moved to the bottom corner: points at targets, sits in vibe mode, walks around
- ➕ Behind alert uses Rayfield notifications
- ➕ Corner brackets when you can hit someone

### v2.0 — Rayfield rewrite
- ➕ Rebuilt on **Rayfield Gen2**
- ➕ Tracers, boxes, names, health and chams as toggles
- ➕ Sliders for refresh rate and max distance
- ➕ Crosshair tab (color, size, center / follow cursor)
- ➕ First version of Clawd

### v1.0 — First version
- ➕ ESP and crosshair that work without the Drawing library

</details>

---

## ❓ Troubleshooting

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

## ⚠️ Disclaimer

This project is for **educational and entertainment purposes**. Using scripts in Roblox experiences can break Roblox's Terms of Service and may get your account banned. **Use at your own risk**, and don't use it to ruin other people's games.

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
