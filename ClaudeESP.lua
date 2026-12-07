local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

local FORCE_DANCE = false -- set true to test Clawd's secret 1/256 dance

local Rayfield
local ORANGE = Color3.fromRGB(217, 119, 87)
local RED, GREEN = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0)
local WALK_SPEED, WALK_RANGE = 40, 240

local S = {
    masterOp = 100, espMax = 15,
    -- boxes
    boxes = true, boxColor = ORANGE, boxThick = 1, boxStyle = "Corners", boxFill = false,
    boxAnchor = "HumanoidRootPart", boxFillOp = 15, boxWidth = 55, boxMax = 600, boxOp = 80, boxTeam = false, boxWall = false,
    -- tracers
    tracers = true, tracerColor = Color3.new(1, 1, 1), trThick = 1, trDist = 500, trMax = 5,
    trOpacity = 50, trMode = "Solid", trFade = true, origin = "Bottom", trTarget = "Torso",
    trOnScreen = true, trWall = false,
    -- names
    names = true, nameColor = Color3.new(1, 1, 1), nameSize = 12, nameShowDist = false,
    nameDisplay = true, namePos = "Above box", nameMax = 600, nameStroke = true, nameOp = 100,
    nameTeam = false, nameTeamColor = false,
    -- health
    health = true, hpPos = "Left", hpWidth = 2, hpMode = "Gradient", hpColor = GREEN,
    hpNum = false, hpMax = 600, hpOp = 80,
    -- chams
    chams = false, chamsColor = ORANGE, chamsOutline = Color3.new(1, 1, 1), chamsFill = 30,
    chamsOutOp = 70, chamsThru = true, chamsMax = 600, chamsTeam = false, chamsWall = false,
    -- mm2
    bots = false, botColor = Color3.fromRGB(255, 200, 60), botMax = 10, botTag = true,
    mm2 = false, mmHL = false, mmHLOp = 50, mmHideDead = true,
    mmInnocent = Color3.fromRGB(0, 225, 0), mmMurderer = Color3.fromRGB(225, 0, 0),
    mmSheriff = Color3.fromRGB(0, 0, 225), mmHero = Color3.fromRGB(255, 250, 0),
    -- general
    refresh = 0, vol = 50,
    -- christmas
    snow = false, snowAmount = 60, snowSpeed = 60, snowSize = 3, snowWind = 20, snowOp = 80,
    snowColor = Color3.new(1, 1, 1), snowTwinkle = true, santa = false,
    -- aim assist
    aim = false, aimPart = "Torso", aimPriority = "Closest to crosshair", aimStrength = 35, aimDist = 500,
    aimTeam = true, aimWall = true, aimFovOn = true, aimFov = 150, aimFovShow = true,
    aimFovColor = Color3.new(1, 1, 1), aimFovOp = 40,
    aimBtn = true, aimBtnSize = 56, aimBtnOp = 80, aimBtnX = 0.9, aimBtnY = 0.55,
    aimOnColor = Color3.fromRGB(60, 200, 90), aimOffColor = Color3.fromRGB(220, 60, 60),
    aimPred = false, aimPredMs = 120, aimPredSmooth = 4,
    aimTrigMethod = "Auto", aimTrigMove = true,
    aimBots = false, aimBotRag = true, botStillSec = 3, aimPing = true, aimPingPct = 100, fpsPing = true,
    aimBtnLock = false, aimSwitch = 40, aimFovMode = "FOV Circle", aimAutoMax = 600,
    aimTrig = false, aimTrigTol = 6, aimTrigDelay = 120, aimEquip = true, aimMM2 = true,
    aimTrigMode = "Crosshair Mode", aimTrigPart = "Any visible part", aimTrigPoint = "At the target",
    aimTapX = 0.85, aimTapY = 0.6, aimTapEdit = false, aimTrigHoldMs = 300, aimTrigRapid = "Spam tap", aimTrigSpamMs = 90,
    -- mm2 gun + detection
    mmForce = false, gunEsp = false, gunNotify = false,
    gunFill = Color3.fromRGB(255, 180, 29), gunOutline = Color3.fromRGB(0, 255, 0), gunFillOp = 50, gunOutOp = 100,
    -- clawd emotes + props
    emote = "Wave", emoteAuto = false, emoteEvery = 45,
    props = false, propPick = "Box", propInteract = true, propEvery = 20, propMax = 8, propOp = 100,
    -- mini player
    mp = false, mpCorner = "Top right", mpOp = 85, mpScale = 100, mpMargin = 12, mpBar = true, mpTime = true,
    mpBg = Color3.fromRGB(30, 30, 36), mpAccent = ORANGE, mpText = Color3.new(1, 1, 1),
    fps = true, fpsCorner = "Bottom right", fpsSize = 12, fpsOp = 70, fpsColor = Color3.new(1, 1, 1),
    alert = true, alertDist = 40, alertHold = 2, alertRepeat = 5, alertDuration = 4,
    -- clawd
    cShow = true, vibe = false, walk = true, point = true, bubbles = true, bob = true,
    pet = true, grab = true, bounce = true, gravity = 2200, greet = true, react = true,
    blink = true, sleep = true, sleepAfter = 30, chatter = true, quipEvery = 25, hat = "Auto",
    cSize = 4, cOpacity = 100, cColor = ORANGE, corner = "Bottom right", margin = 26, hitDist = 1000,
}
local X = {
    on = true, mode = "Center", color = Color3.fromRGB(0, 255, 0), alpha = 1, opacity = 100,
    size = 8, gap = 4, thick = 2, dot = true, outline = true,
    brackets = true, bracketBox = 16, bracketLen = 7, bracketThick = 2, bracketOp = 100,
    bracketAnim = true, hitColor = Color3.fromRGB(255, 60, 60), recolor = false,
}
local M = { autoNext = true }

local MOBILE = UIS.TouchEnabled and not UIS.MouseEnabled
local Net = { ping = 0 } -- your ping in ms, measured twice a second
local Cursor = { pos = nil } -- phones have no mouse: the cursor is wherever you last touched the game
local function cursorPos()
    if MOBILE then return Cursor.pos or workspace.CurrentCamera.ViewportSize / 2 end
    return UIS:GetMouseLocation()
end
local function followCursor() return X.mode == "Follow cursor" end

------------------------------------------------------------------ configs (chosen on startup with Orion)
local Cfg = { cur = nil, BUILTIN = "MM2 (built-in)", DIR = "ClaudeESP/Configs", elems = {} }
Cfg.MM2 = { S = { mm2 = true, mmHL = true, mmHideDead = true, boxes = true, names = true,
    health = true, tracers = true, chams = false, gunEsp = true, gunNotify = true }, X = {}, M = {} }
do
    local function copyT(t) local c = {} for k, v in pairs(t) do c[k] = v end return c end
    Cfg.def = { S = copyT(S), X = copyT(X), M = copyT(M) }
end
pcall(function()
    if makefolder and isfolder then
        if not isfolder("ClaudeESP") then makefolder("ClaudeESP") end
        if not isfolder(Cfg.DIR) then makefolder(Cfg.DIR) end
    end
end)

function Cfg.reset()
    for k, v in pairs(Cfg.def.S) do S[k] = v end
    for k, v in pairs(Cfg.def.X) do X[k] = v end
    for k, v in pairs(Cfg.def.M) do M[k] = v end
end
function Cfg.path(n) return Cfg.DIR .. "/" .. n .. ".json" end
function Cfg.exists(n) return (isfile and isfile(Cfg.path(n))) and true or false end

-- "Use as default config": remembered between sessions, skips the startup menu
Cfg.DEFAULT_FILE = "ClaudeESP/default.txt"
function Cfg.getDefault()
    local ok, v = pcall(function()
        if isfile and isfile(Cfg.DEFAULT_FILE) then return readfile(Cfg.DEFAULT_FILE) end
    end)
    if ok and type(v) == "string" then
        v = v:gsub("%s+$", "")
        if v ~= "" then return v end
    end
    return nil
end
function Cfg.setDefault(name)
    if not writefile then return false end
    return (pcall(function() writefile(Cfg.DEFAULT_FILE, name or "") end))
end
function Cfg.list()
    local out = {}
    pcall(function()
        if listfiles and isfolder and isfolder(Cfg.DIR) then
            for _, f in ipairs(listfiles(Cfg.DIR)) do
                local n = f:match("([^/\\]+)%.json$")
                if n then out[#out + 1] = n end
            end
        end
    end)
    table.sort(out)
    return out
end
function Cfg.options()
    local o = { Cfg.BUILTIN }
    for _, n in ipairs(Cfg.list()) do o[#o + 1] = n end
    return o
end
function Cfg.ser(t)
    local o = {}
    for k, v in pairs(t) do
        if typeof(v) == "Color3" then o[k] = { r = v.R, g = v.G, b = v.B }
        elseif type(v) ~= "function" then o[k] = v end
    end
    return o
end
function Cfg.de(dst, src)
    for k, v in pairs(src) do
        local cur = dst[k]
        if cur ~= nil then
            if typeof(cur) == "Color3" and type(v) == "table" then dst[k] = Color3.new(v.r, v.g, v.b)
            elseif type(cur) == type(v) then dst[k] = v end
        end
    end
end
function Cfg.read(name)
    if name == Cfg.BUILTIN then return Cfg.MM2 end
    local ok, d = pcall(function() return HttpService:JSONDecode(readfile(Cfg.path(name))) end)
    if ok and type(d) == "table" then return d end
    return nil
end
function Cfg.write(name, d)
    if not writefile then return false end
    local ok = pcall(function() writefile(Cfg.path(name), HttpService:JSONEncode(d)) end)
    return ok
end
function Cfg.save(name)
    local d = { S = Cfg.ser(S), X = Cfg.ser(X), M = Cfg.ser(M) }
    d.S.vibe = nil
    return Cfg.write(name, d)
end
function Cfg.apply(d)
    Cfg.reset()
    Cfg.de(S, d.S or {})
    Cfg.de(X, d.X or {})
    Cfg.de(M, d.M or {})
    S.vibe = false
end
function Cfg.clean(n)
    n = tostring(n or "")
    n = n:gsub("[^%w _%-]", "")
    n = n:gsub("^%s+", "")
    n = n:gsub("%s+$", "")
    if n == "" or n:lower() == Cfg.BUILTIN:lower() then return nil end
    return n:sub(1, 32)
end
function Cfg.rename(old, new)
    if old == Cfg.BUILTIN then return false, "The built-in config can't be renamed." end
    local n = Cfg.clean(new)
    if not n then return false, "Pick a different name." end
    if Cfg.exists(n) then return false, "That name is taken." end
    local d = Cfg.read(old)
    if not (d and delfile and Cfg.write(n, d)) then return false, "Rename isn't supported here." end
    pcall(delfile, Cfg.path(old))
    if Cfg.cur == old then Cfg.cur = n end
    if Cfg.getDefault() == old then Cfg.setDefault(n) end
    return true, n
end
function Cfg.delete(name)
    if name == Cfg.BUILTIN then return false, "The built-in config can't be deleted." end
    if not (delfile and Cfg.exists(name)) then return false, "Delete isn't supported here." end
    pcall(delfile, Cfg.path(name))
    if Cfg.cur == name then Cfg.cur = nil end
    if Cfg.getDefault() == name then Cfg.setDefault(nil) end
    return true
end
function Cfg.duplicate(name)
    local d = Cfg.read(name)
    if not d then return false, "Couldn't read that config." end
    local base = (name == Cfg.BUILTIN) and "MM2 copy" or (name .. " copy")
    local n, i = base, 1
    while Cfg.exists(n) do i += 1 n = base .. " " .. i end
    if not Cfg.write(n, d) then return false, "Saving isn't supported by this executor." end
    return true, n
end

-- startup menu (Orion): returns { new = true } or { name = "config name" }
function Cfg.choose()
    local choice
    local ok, Orion = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/jensonhirst/Orion/main/source"))()
    end)
    if not ok or not Orion then return { new = true } end

    local function note(title, text)
        pcall(function() Orion:MakeNotification({ Name = title, Content = text, Time = 4 }) end)
    end
    local sel = Cfg.BUILTIN
    local dd

    local win = Orion:MakeWindow({ Name = "Claude ESP - Choose config", HidePremium = true,
        SaveConfig = false, IntroEnabled = false })
    local tab = win:MakeTab({ Name = "Choose config" })

    tab:AddSection({ Name = "Start" })
    tab:AddButton({ Name = "New Config", Callback = function() choice = { new = true } end })

    tab:AddSection({ Name = "Your configs" })
    local tg
    local syncing = false
    local function syncTg() -- keep the toggle in step with the selected config
        if not tg then return end
        syncing = true
        pcall(function() tg:Set(Cfg.getDefault() == sel) end)
        syncing = false
    end
    dd = tab:AddDropdown({ Name = "Config", Default = Cfg.BUILTIN, Options = Cfg.options(),
        Callback = function(v) sel = v syncTg() end })
    local function refresh(name)
        sel = name
        dd:Refresh(Cfg.options(), true)
        dd:Set(name)
        syncTg()
    end
    syncing = true -- Orion fires the callback once on creation
    tg = tab:AddToggle({ Name = "Use as default config", Default = false, Callback = function(v)
        if syncing then return end
        if v then
            if Cfg.setDefault(sel) then
                note("Default config", sel .. " will load automatically.")
            else
                note("Default config", "Saving isn't supported by this executor.")
            end
        else
            Cfg.setDefault(nil)
            note("Default config", "This menu will show on startup.")
        end
    end })
    syncing = false
    tab:AddButton({ Name = "Use selected config", Callback = function()
        if Cfg.read(sel) then choice = { name = sel } else note("Config", "Couldn't read " .. sel) end
    end })
    tab:AddTextbox({ Name = "Rename selected config", Default = "", TextDisappear = true,
        Callback = function(text)
            if tostring(text) == "" then return end
            local good, res = Cfg.rename(sel, text)
            if good then refresh(res) note("Renamed", res) else note("Config", res) end
        end })
    tab:AddButton({ Name = "Duplicate selected config", Callback = function()
        local good, res = Cfg.duplicate(sel)
        if good then refresh(res) note("Duplicated", res) else note("Config", res) end
    end })
    tab:AddButton({ Name = "Delete selected config", Callback = function()
        local good, res = Cfg.delete(sel)
        if good then
            note("Deleted", sel)
            refresh(Cfg.BUILTIN)
        else
            note("Config", res)
        end
    end })

    Orion:Init()
    repeat task.wait() until choice
    pcall(function() Orion:Destroy() end)
    return choice
end

do
    local def = Cfg.getDefault()
    local choice
    if def and Cfg.read(def) then
        choice = { name = def }
        Cfg.auto = true
    else
        choice = Cfg.choose()
    end
    if choice.name then
        local d = Cfg.read(choice.name)
        if d then
            Cfg.apply(d)
            Cfg.cur = choice.name
        end
    end
end

local window, songDD
local conns = {}

local function notify(title, content)
    pcall(function() window:Notify({ title = title, content = content, duration = 4 }) end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "ClaudeESP"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 998
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

------------------------------------------------------------------ music
local DIR, SONGS = "ClaudeESP", "ClaudeESP/songs.json"
pcall(function()
    if makefolder and isfolder then
        if not isfolder(DIR) then makefolder(DIR) end
        if not isfolder(DIR .. "/Songs") then makefolder(DIR .. "/Songs") end
    end
end)

local sound = Instance.new("Sound")
sound.Name = "ClawdVibes"
sound.Volume = S.vol / 100
sound.Parent = SoundService

local songs = { { name = "Lo-Fi Chill A", id = "rbxassetid://9043887091" } }
local songIdx = 1

local function uniqueName(n)
    local base, k, taken = n, 1, true
    while taken do
        taken = false
        for _, s in ipairs(songs) do
            if s.name == n then taken = true break end
        end
        if taken then k += 1 n = base .. " (" .. k .. ")" end
    end
    return n
end

local function saveSongs()
    local out = {}
    for _, s in ipairs(songs) do
        if s.custom then out[#out + 1] = { name = s.name, id = s.id } end
    end
    pcall(function() writefile(SONGS, HttpService:JSONEncode(out)) end)
end

pcall(function()
    if isfile and isfile(SONGS) then
        for _, s in ipairs(HttpService:JSONDecode(readfile(SONGS))) do
            songs[#songs + 1] = { name = uniqueName(s.name), id = s.id, custom = true }
        end
    end
end)

-- local files in <executor workspace>/ClaudeESP/Songs (Roblox only really plays mp3/ogg)
local EXT = { mp3 = true, ogg = true, wav = true, opus = true, m4a = true, flac = true, aac = true }
local known = {}
local function scanLocal()
    local added = 0
    pcall(function()
        if not (listfiles and getcustomasset and isfolder and isfolder(DIR .. "/Songs")) then return end
        for _, f in ipairs(listfiles(DIR .. "/Songs")) do
            if not known[f] then
                local n = f:match("([^/\\]+)$") or f
                local ext = n:match("%.(%w+)$")
                if ext and EXT[ext:lower()] then
                    known[f] = true
                    songs[#songs + 1] = { name = uniqueName((n:gsub("%.%w+$", ""))),
                        id = getcustomasset(f), file = true, ext = ext:lower() }
                    added += 1
                end
            end
        end
    end)
    return added
end
scanLocal()

local function songNames()
    local n = {}
    for _, s in ipairs(songs) do n[#n + 1] = s.name end
    return n
end

local songPlaying, songStart, songSaw, songLastPos, songStall = false, 0, false, 0, 0

local function playSong()
    local s = songs[songIdx]
    if not s then return end
    sound:Stop()
    sound.Looped = false
    sound.SoundId = s.id
    sound:Play()
    songPlaying, songStart, songSaw, songLastPos, songStall = true, tick(), false, 0, 0
    task.delay(6, function()
        if S.vibe and sound.SoundId == s.id and not sound.IsLoaded then
            if s.file and s.ext ~= "mp3" and s.ext ~= "ogg" then
                notify("Can't play ." .. s.ext, "Roblox only plays mp3/ogg. Convert: ffmpeg -i in." .. s.ext .. " out.mp3")
            else
                notify("Song didn't load", "Roblox may block this audio here. Try another id.")
            end
        end
    end)
end

local function nextSong()
    songPlaying = false
    songIdx = songIdx % #songs + 1
    if songDD then pcall(function() songDD:Set(songs[songIdx].name, true) end) end
    playSong()
end

conns[#conns + 1] = sound.Ended:Connect(function()
    if songPlaying and S.vibe and M.autoNext then nextSong() end
end)

-- Autoplay backup for custom / local songs: many executors never fire Sound.Ended for them,
-- and some never flip IsPlaying either. So this checks three ways: the position reached the end,
-- the sound stopped by itself, or the position stopped moving. It only counts after the song really played.
local function songWatch(now, dt)
    if not (songPlaying and S.vibe and M.autoNext) then return end
    if sound.IsPaused then songStall = 0 return end
    local pos, len = sound.TimePosition, sound.TimeLength
    if sound.IsPlaying then songSaw = true end
    if not songSaw or now - songStart < 1 then songLastPos = pos return end
    local done = false
    if len > 1 and pos >= len - 0.3 then
        done = true
    elseif not sound.IsPlaying then
        done = true
    else
        if math.abs(pos - songLastPos) < 0.02 then songStall += dt else songStall = 0 end
        if songStall > 1.5 then done = true end
    end
    songLastPos = pos
    if done then nextSong() end
end

------------------------------------------------------------------ crosshair
local xh = Instance.new("Frame")
xh.Name = "Crosshair"
xh.BackgroundTransparency = 1
xh.AnchorPoint = Vector2.new(0.5, 0.5)
xh.Size = UDim2.fromOffset(0, 0)
xh.Position = UDim2.fromScale(0.5, 0.5)
xh.Parent = gui

local bars, brackets = {}, {}
local hitState, lockT = false, 0

local function applyHit()
    for _, b in ipairs(brackets) do b.f.Visible = hitState and X.brackets end
    for _, b in ipairs(bars) do
        b.BackgroundColor3 = (hitState and X.recolor) and X.hitColor or X.color
    end
end

local function layoutBrackets(scale)
    local B, L, t = X.bracketBox * scale, X.bracketLen, X.bracketThick
    for _, b in ipairs(brackets) do
        if b.h then
            b.f.Size = UDim2.fromOffset(L, t)
            b.f.Position = UDim2.fromOffset(b.sx * (B - L / 2), b.sy * B)
        else
            b.f.Size = UDim2.fromOffset(t, L)
            b.f.Position = UDim2.fromOffset(b.sx * B, b.sy * (B - L / 2))
        end
    end
end

local function buildXH()
    xh:ClearAllChildren()
    bars, brackets = {}, {}
    xh.Visible = X.on
    if not followCursor() then xh.Position = UDim2.fromScale(0.5, 0.5) end
    local tr = 1 - X.alpha * X.opacity / 100
    local function piece(w, h, x, y)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Size = UDim2.fromOffset(w, h)
        f.Position = UDim2.fromOffset(x, y)
        f.BackgroundColor3 = X.color
        f.BackgroundTransparency = tr
        f.BorderSizePixel = 0
        if X.outline then
            local s = Instance.new("UIStroke")
            s.Color = Color3.new(0, 0, 0)
            s.Transparency = tr
            s.Parent = f
        end
        f.Parent = xh
        bars[#bars + 1] = f
    end
    local o = X.gap + X.size / 2
    piece(X.thick, X.size, 0, -o)
    piece(X.thick, X.size, 0, o)
    piece(X.size, X.thick, -o, 0)
    piece(X.size, X.thick, o, 0)
    if X.dot then piece(X.thick, X.thick, 0, 0) end
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            for _, hz in ipairs({ true, false }) do
                local f = Instance.new("Frame")
                f.AnchorPoint = Vector2.new(0.5, 0.5)
                f.BorderSizePixel = 0
                f.BackgroundColor3 = X.hitColor
                f.BackgroundTransparency = 1 - X.bracketOp / 100
                f.Visible = false
                f.Parent = xh
                brackets[#brackets + 1] = { f = f, sx = sx, sy = sy, h = hz }
            end
        end
    end
    layoutBrackets(1)
    applyHit()
end
buildXH()

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local hitPlayer, hitDist

local function hitCheck()
    local cam = workspace.CurrentCamera
    local pt = followCursor() and cursorPos() or cam.ViewportSize / 2
    local ray = cam:ViewportPointToRay(pt.X, pt.Y)
    rp.FilterDescendantsInstances = { lp.Character }
    local res = workspace:Raycast(ray.Origin, ray.Direction * S.hitDist, rp)
    local found, fd
    if res then
        local m = res.Instance
        while m and m ~= workspace do
            local pl = Players:GetPlayerFromCharacter(m)
            if pl then
                local h = m:FindFirstChildOfClass("Humanoid")
                if pl ~= lp and h and h.Health > 0 then
                    found, fd = pl, (res.Position - ray.Origin).Magnitude
                end
                break
            end
            m = m.Parent
        end
    end
    hitPlayer, hitDist = found, fd
    local now = found ~= nil
    if now ~= hitState then
        hitState = now
        if now then lockT = tick() end
        applyHit()
    end
end

------------------------------------------------------------------ clawd sprite
local CW, CH, OX, OY = 15, 12, 4, 4
local BASE = {
    "..#######..",
    "..#e###e#..",
    "..#e###e#..",
    "###########",
    "###########",
    "..#######..",
    "..#.#.#.#..",
}
-- hat rows: { y above/below head top, x from, x to (relative to centre), colour }
local HATS = {
    ["Party hat"] = { { -4, 0, 0, "y" }, { -3, 0, 0, "p" }, { -2, -1, 1, "p" }, { -1, -2, 2, "p" } },
    ["Crown"] = { { -2, -2, -2, "y" }, { -2, 0, 0, "y" }, { -2, 2, 2, "y" }, { -1, -2, 2, "y" } },
    ["Headphones"] = { { -1, -3, 3, "g" }, { 0, -4, -4, "g" }, { 1, -4, -4, "g" }, { 2, -4, -4, "g" },
        { 0, 4, 4, "g" }, { 1, 4, 4, "g" }, { 2, 4, 4, "g" } },
    ["Top hat"] = { { -4, -2, 2, "k" }, { -3, -2, 2, "k" }, { -2, -2, 2, "r" }, { -1, -3, 3, "k" } },
    ["Santa hat"] = { { -4, 1, 1, "r" }, { -4, 2, 2, "w" }, { -3, -1, 1, "r" }, { -2, -2, 2, "r" }, { -1, -3, 3, "w" } },
    ["Cat ears"] = { { -2, -3, -3, "#" }, { -1, -3, -2, "#" }, { -2, 3, 3, "#" }, { -1, 2, 3, "#" } },
    ["Bunny ears"] = { { -4, -2, -2, "#" }, { -3, -2, -2, "#" }, { -2, -2, -2, "#" }, { -1, -2, -2, "#" },
        { -4, 2, 2, "#" }, { -3, 2, 2, "#" }, { -2, 2, 2, "#" }, { -1, 2, 2, "#" } },
    ["Halo"] = { { -4, -1, 1, "h" }, { -3, -2, -2, "h" }, { -3, 2, 2, "h" }, { -2, -1, 1, "h" } },
    ["Wizard hat"] = { { -4, 0, 0, "b" }, { -3, -1, 1, "b" }, { -2, -2, 2, "b" }, { -1, -3, 3, "b" }, { -2, 0, 0, "y" } },
    ["Cap"] = { { -2, -2, 2, "r" }, { -1, -3, 5, "r" } },
    ["Sunglasses"] = { { 1, -3, 3, "k" }, { 2, -2, -2, "k" }, { 2, 2, 2, "k" } },
    ["Propeller"] = { { -3, -2, 2, "b" }, { -2, 0, 0, "y" }, { -1, -2, 2, "r" } },
}
local HAT_NAMES = { "Auto", "None" }
for name in pairs(HATS) do HAT_NAMES[#HAT_NAMES + 1] = name end
table.sort(HAT_NAMES, function(a, b)
    if a == "Auto" then return true elseif b == "Auto" then return false end
    if a == "None" then return true elseif b == "None" then return false end
    return a < b
end)

local cl = Instance.new("Frame")
cl.Name = "Clawd"
cl.BackgroundTransparency = 1
cl.Parent = gui
local sprite = Instance.new("Frame")
sprite.BackgroundTransparency = 1
sprite.Size = UDim2.fromScale(1, 1)
sprite.Parent = cl

local petBtn = Instance.new("TextButton") -- click = pet, drag = grab
petBtn.BackgroundTransparency = 1
petBtn.Text = ""
petBtn.Size = UDim2.fromScale(1, 1)
petBtn.ZIndex = 5
petBtn.Parent = cl

local bub = Instance.new("TextLabel")
bub.AutomaticSize = Enum.AutomaticSize.X
bub.Size = UDim2.fromOffset(0, 20)
bub.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
bub.BackgroundTransparency = 0.1
bub.TextColor3 = Color3.new(1, 1, 1)
bub.Font = Enum.Font.GothamMedium
bub.TextSize = 12
bub.Visible = false
bub.Parent = cl
Instance.new("UICorner", bub).CornerRadius = UDim.new(0, 6)
local pad = Instance.new("UIPadding", bub)
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 8)

local note = Instance.new("TextLabel")
note.BackgroundTransparency = 1
note.Size = UDim2.fromOffset(40, 18)
note.TextColor3 = ORANGE
note.Font = Enum.Font.GothamBold
note.TextSize = 14
note.Visible = false
note.Parent = cl

local ver, curKey = 0, ""
local pool = {} -- sprite pixels are reused, never destroyed (no flicker)

local function pixels(state, frame, eyes, hat)
    local list = {}
    local low = state == "sit" or state == "sleep" or state == "sad" or state == "rest"
    local air = state == "grab" or state == "fall"
    local dy = low and 1 or 0
    for r, row in ipairs(BASE) do
        local line = row
        if r == 7 then
            if low then line = "..#######.."
            elseif air then line = frame == 1 and "..#.#.#.#.." or ".#.#.#.#.#."
            elseif (state == "walk" or state == "dance") and frame % 2 == 0 then line = ".#..#.#..#." end
        elseif r == 2 and eyes ~= "open" then
            line = "..#######.."
        elseif r == 3 and eyes == "shut" then
            line = "..#######.."
        end
        for c = 1, #line do
            local ch = line:sub(c, c)
            if ch ~= "." then list[#list + 1] = { OX + c - 1, OY + r - 1 + dy, ch } end
        end
    end
    if air then
        local ln = frame == 1 and ".#.#.#.#.#." or "..#.#.#.#.."
        for c = 1, #ln do
            if ln:sub(c, c) == "#" then list[#list + 1] = { OX + c - 1, OY + 7, "#" } end
        end
    end
    local cx = OX + 5
    local spec = HATS[hat]
    if spec then
        for _, r in ipairs(spec) do
            for x = cx + r[2], cx + r[3] do list[#list + 1] = { x, OY + r[1] + dy, r[4] } end
        end
    end
    local function arm(pts) for _, p in ipairs(pts) do list[#list + 1] = { p[1], p[2], "#" } end end
    local LUP = { { OX - 1, OY + 2 }, { OX - 2, OY + 1 }, { OX - 3, OY } }
    local RUP = { { OX + 11, OY + 2 }, { OX + 12, OY + 1 }, { OX + 13, OY } }
    if state == "point" then
        arm(LUP)
    elseif state == "dance" then
        if frame == 1 or frame == 3 then arm(LUP) end
        if frame == 2 or frame == 3 then arm(RUP) end
    elseif state == "wave" then
        if frame == 1 then arm(RUP) else arm({ { OX + 11, OY + 3 }, { OX + 12, OY + 2 }, { OX + 13, OY + 1 } }) end
    elseif state == "cheer" then
        arm(LUP)
        arm(RUP)
    elseif state == "salute" then
        arm({ { OX + 11, OY + 2 }, { OX + 11, OY + 1 }, { OX + 10, OY } })
    elseif state == "alert" then
        list[#list + 1] = { cx, OY - 4, "!" }
        list[#list + 1] = { cx, OY - 3, "!" }
        list[#list + 1] = { cx, OY - 1, "!" }
    end
    return list
end

local COLORS = {
    e = Color3.fromRGB(25, 25, 25), ["!"] = Color3.fromRGB(255, 220, 0), p = Color3.fromRGB(190, 90, 255),
    y = Color3.fromRGB(255, 200, 60), g = Color3.fromRGB(70, 70, 80), k = Color3.fromRGB(20, 20, 20),
    r = Color3.fromRGB(220, 60, 60), w = Color3.new(1, 1, 1), b = Color3.fromRGB(80, 110, 255),
    h = Color3.fromRGB(255, 240, 150),
}
local function colorOf(c, state)
    return COLORS[c] or (state == "hurt" and Color3.fromRGB(255, 90, 90) or S.cColor)
end

local function render(state, frame, flip, eyes, hat)
    local key = table.concat({ state, frame, tostring(flip), eyes, hat, ver }, "|")
    if key == curKey then return end
    curKey = key
    local K = S.cSize
    local size = UDim2.fromOffset(CW * K, CH * K)
    if cl.Size ~= size then cl.Size = size end
    local list = pixels(state, frame, eyes, hat)
    for i, p in ipairs(list) do
        local f = pool[i]
        if not f then
            f = Instance.new("Frame")
            f.BorderSizePixel = 0
            f.Parent = sprite
            pool[i] = f
        end
        local pos = UDim2.fromOffset((flip and (CW - 1 - p[1]) or p[1]) * K, p[2] * K)
        local sz = UDim2.fromOffset(K, K)
        local col = colorOf(p[3], state)
        local tr = 1 - S.cOpacity / 100
        if f.Position ~= pos then f.Position = pos end
        if f.Size ~= sz then f.Size = sz end
        if f.BackgroundColor3 ~= col then f.BackgroundColor3 = col end
        if f.BackgroundTransparency ~= tr then f.BackgroundTransparency = tr end
        if not f.Visible then f.Visible = true end
    end
    for i = #list + 1, #pool do
        if pool[i].Visible then pool[i].Visible = false end
    end
end

------------------------------------------------------------------ behind alert (Rayfield notification)
local behindSet, lastNotify = {}, {}
local behindUntil, behindText = 0, ""

local function behindTick(now)
    local cam = workspace.CurrentCamera
    local my = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local base = my and my.Position or cam.CFrame.Position
    local look = cam.CFrame.LookVector
    local cur, nearest, nd = {}, nil, nil

    if S.alert then
        for _, p in ipairs(Players:GetPlayers()) do
            local ch = p ~= lp and p.Character
            local root = ch and ch:FindFirstChild("HumanoidRootPart")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if root and hum and hum.Health > 0 then
                local d = root.Position - base
                local m = d.Magnitude
                if m > 0 and m <= S.alertDist and look:Dot(d / m) < -0.25 then
                    cur[p] = m
                    if not nd or m < nd then nearest, nd = p, m end
                end
            end
        end
    end

    for p, m in pairs(cur) do
        behindUntil = now + S.alertHold
        behindText = nearest and nearest.DisplayName or p.DisplayName
        local fresh = not behindSet[p]
        local again = S.alertRepeat > 0 and now - (lastNotify[p] or 0) >= S.alertRepeat
        if window and (fresh or again) then
            lastNotify[p] = now
            pcall(function()
                window:Notify({
                    title = "Behind you!",
                    content = p.DisplayName .. " is " .. math.floor(m) .. " studs behind you.",
                    duration = S.alertDuration,
                })
            end)
        end
    end
    behindSet = cur
end

------------------------------------------------------------------ clawd behavior
local posX, posY, vy = S.margin, 0, 0
local homeX = S.margin + WALK_RANGE / 2
local walkDir, moving, nextSwitch = -1, false, 0
local lastHp, hurtUntil, petUntil, landUntil = nil, 0, 0, 0
local grabbing, grabMoved, falling, bounced, fallFrom = false, false, false, false, 0
local grabStart, pointer, grabInput = Vector2.new(), Vector2.new(), nil
local greetUntil = S.greet and tick() + 5 or 0
local quipText, quipUntil, nextQuip = "", 0, tick() + S.quipEvery
local lastInput = tick()
local dancer, danceMsgUntil = false, 0
local QUIPS = {
    "Hydrate!", "Nice aim.", "I'm watching.", "Vibes: immaculate.",
    "Stay behind cover.", "*adjusts claws*", "Don't forget to blink.", "Pet me?",
}

local function ptr(i)
    return Vector2.new(i.Position.X, i.Position.Y) + GuiService:GetGuiInset()
end
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
-- true when `i` is the same finger / mouse press as `press` (other touches, like the camera or joystick, are ignored)
local function sameInput(press, i)
    if i == press then return true end
    return press.UserInputType == Enum.UserInputType.MouseButton1
        and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.MouseButton1)
end

conns[#conns + 1] = UIS.InputBegan:Connect(function() lastInput = tick() end)
conns[#conns + 1] = petBtn.InputBegan:Connect(function(i)
    if isPress(i) and not grabbing then
        grabbing, grabMoved, grabInput = true, false, i
        pointer = ptr(i)
        grabStart = pointer
    end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    lastInput = tick()
    if grabbing and grabInput and sameInput(grabInput, i) then
        pointer = ptr(i)
        if S.grab and (pointer - grabStart).Magnitude > 10 then grabMoved = true end
    end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    if grabbing and grabInput and sameInput(grabInput, i) and isPress(i) then
        grabbing, grabInput = false, nil
        if grabMoved then
            homeX = posX
            if posY > 8 then
                falling, bounced, vy, fallFrom = true, false, 0, posY
            else
                posY = 0 -- dropped right at the floor: no fall, no "Oof"
            end
        elseif S.pet then
            petUntil = tick() + 1.2
        end
        grabMoved = false
    end
end)

local function startVibe()
    dancer = FORCE_DANCE or math.random(256) == 1
    if dancer then danceMsgUntil = tick() + 3 end
end

------------------------------------------------------------------ clawd: emotes, props and the cage
local Clawd = { emote = nil, emoteUntil = 0, nextEmote = tick() + 40,
    cageWas = nil, cageText = "", cageUntil = 0, cageNext = 0 }
Clawd.emotes = {
    Wave   = { state = "wave",   dur = 2.6, text = "Hi there!" },
    Cheer  = { state = "cheer",  dur = 2.2, text = "Yay!", hop = true, eyes = "squint" },
    Jump   = { state = "idle",   dur = 1.6, text = "Boing!", hop = true },
    Spin   = { state = "idle",   dur = 2.0, text = "Wheee!", spin = true, hop = true },
    Dizzy  = { state = "idle",   dur = 2.6, text = "@_@", eyes = "shut", sway = true },
    Laugh  = { state = "idle",   dur = 2.4, text = "Ha ha ha!", eyes = "squint", shake = true, hop = true },
    Think  = { state = "idle",   dur = 3.0, text = "Hmm..." },
    Salute = { state = "salute", dur = 2.4, text = "Aye aye!" },
    Heart  = { state = "idle",   dur = 2.4, text = "♥", eyes = "squint" },
}
Clawd.emoteNames = { "Wave", "Cheer", "Jump", "Spin", "Dizzy", "Laugh", "Think", "Salute", "Heart" }
function Clawd.play(name)
    local sp = Clawd.emotes[name]
    if not sp then return end
    Clawd.emote = name
    Clawd.emoteUntil = tick() + sp.dur
end

Clawd.CAGE_LINES = {
    "I'm sorry!", "I didn't mean to!", "Let me out...", "Was it something I said?",
    "I'll behave, I promise.", "It's cozy... too cozy.", "Is this about the snow?", "I can explain!",
}
function Clawd.cageSay(cage, now) -- what he says while he's locked in
    if Clawd.cageWas ~= cage then
        Clawd.cageWas = cage
        Clawd.cageText, Clawd.cageUntil, Clawd.cageNext = "I'm sorry!", now + 4, now + 5
    elseif now >= Clawd.cageNext then
        Clawd.cageText = Clawd.CAGE_LINES[math.random(#Clawd.CAGE_LINES)]
        Clawd.cageUntil, Clawd.cageNext = now + 4, now + 6 + math.random() * 4
    end
    return now < Clawd.cageUntil and Clawd.cageText or nil
end

local Props = { list = {}, act = nil, nextAct = 0, drag = nil }
Props.gui = Instance.new("ScreenGui")
Props.gui.Name = "ClaudeProps"
Props.gui.IgnoreGuiInset = true
Props.gui.ResetOnSpawn = false
Props.gui.DisplayOrder = 989 -- behind Clawd
Props.gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
Props.front = Instance.new("ScreenGui") -- cage bars are drawn in front of Clawd
Props.front.Name = "ClaudePropsFront"
Props.front.IgnoreGuiInset = true
Props.front.ResetOnSpawn = false
Props.front.DisplayOrder = 999
Props.front.Parent = (gethui and gethui()) or game:GetService("CoreGui")

Props.PAL = {
    b = Color3.fromRGB(150, 100, 60), d = Color3.fromRGB(100, 65, 35), l = Color3.fromRGB(190, 140, 90),
    g = Color3.fromRGB(150, 150, 160), G = Color3.fromRGB(85, 85, 95), w = Color3.new(1, 1, 1),
    r = Color3.fromRGB(210, 60, 60), n = Color3.fromRGB(70, 170, 90), N = Color3.fromRGB(35, 115, 55),
    y = Color3.fromRGB(255, 210, 70), k = Color3.fromRGB(25, 25, 30), c = Color3.fromRGB(100, 190, 230),
    p = Color3.fromRGB(255, 150, 190),
}
-- kind: hop (jumps on top) / sit / sleep / look / kick / none.  solid blocks him, plat can be stood on.
Props.TYPES = {
    ["Box"] = { solid = true, plat = true, kind = "hop",
        lines = { "King of the box!", "This box is mine now.", "Box fort!" },
        art = { "ddddddd", "dbbbbbd", "dbbwbbd", "dbbbbbd", "dbbbbbd", "ddddddd" } },
    ["Table"] = { solid = true, plat = true, kind = "hop",
        lines = { "Don't tell anyone I'm up here.", "Table's a bit wobbly." },
        art = { "llllllllllllll", "bbbbbbbbbbbbbb", ".d..........d.", ".d..........d.", ".d..........d.",
            ".d..........d.", ".d..........d.", ".d..........d." } },
    ["Chair"] = { kind = "sit", seat = 5, lines = { "Ahh, comfy.", "Just resting my legs." },
        art = { "dd......", "db......", "db......", "db......", "dbbbbbbb", ".d....d.", ".d....d.", ".d....d.", ".d....d." } },
    ["Wall"] = { solid = true, kind = "none", art = {} },
    ["Cage"] = { solid = true, kind = "none", front = true, art = {} },
    ["Plant"] = { kind = "look", lines = { "Hello, plant.", "You're doing great.", "Needs water?" },
        art = { ".n..n.", "nNnnNn", ".nNNn.", "..nn..", "..dd..", "..dd..", ".rrrr.", ".rrrr.", "..rr.." } },
    ["Lamp"] = { kind = "look", lines = { "Nice lighting.", "Let there be light!" },
        art = { ".yyy.", "yyyyy", "yyyyy", "..g..", "..g..", "..g..", "..g..", "..g..", "..g..", "..g..", ".GGG.", "GGGGG" } },
    ["Ball"] = { kind = "kick", lines = { "Goal!", "Nice kick." },
        art = { ".rr.", "rwrr", "rrrr", ".rr." } },
    ["Christmas tree"] = { kind = "look", lines = { "Merry Christmas!", "Ooh, shiny." },
        art = { "....yy....", "....nn....", "...nnnn...", "..nnrnnn..", "...nnnn...", "..nnnnyn..", ".nnrnnnnn.",
            "..nnnnnn..", ".nnnnynnn.", "nnnrnnnnnn", "....dd....", "....dd....", "....dd....", "....dd...." } },
    ["Bed"] = { kind = "sleep", seat = 5, lines = { "zzz..." },
        art = { "dd............dd", "dwwccccccccccccd", "dccccccccccccccd", "bbbbbbbbbbbbbbbb",
            "d..............d", "d..............d" } },
    ["TV"] = { kind = "look", lines = { "Static... my favorite show.", "Nothing's on." },
        art = { "kkkkkkkkk", "kccccccck", "kccccccck", "kccccccck", "kccccccck", "kkkkkkkkk", "...kkk...", "..kkkkk.." } },
}
do
    local wall = {}
    for i = 1, 14 do wall[i] = (i % 2 == 1) and "ggG" or "GGg" end
    Props.TYPES["Wall"].art = wall
    local cage = { string.rep("G", 16) }
    for _ = 1, 9 do cage[#cage + 1] = "g..g..g..g..g..g" end
    cage[#cage + 1] = string.rep("G", 16)
    Props.TYPES["Cage"].art = cage
end
Props.NAMES = { "Box", "Table", "Chair", "Wall", "Cage", "Plant", "Lamp", "Ball", "Christmas tree", "Bed", "TV" }

function Props.leftOf(vs, w) -- screen x of Clawd's sprite
    return (S.corner == "Bottom right") and (vs.X - posX - w) or posX
end
function Props.setLeft(vs, w, left)
    left = math.clamp(left, 0, math.max(vs.X - w, 0))
    posX = (S.corner == "Bottom right") and (vs.X - left - w) or left
end

function Props.setOpacity()
    for _, pr in ipairs(Props.list) do
        for _, px in ipairs(pr.px) do px.BackgroundTransparency = 1 - S.propOp / 100 end
    end
end

function Props.clear()
    for _, pr in ipairs(Props.list) do
        pr.gone = true
        pr.f:Destroy()
    end
    Props.list, Props.act, Props.drag = {}, nil, nil
end

function Props.spawn(name)
    local T = Props.TYPES[name]
    if not T then return false end
    if #Props.list >= S.propMax then return false end
    local K = S.cSize
    local vs = workspace.CurrentCamera.ViewportSize
    local pr = { type = name, T = T, w = #T.art[1] * K, h = #T.art * K, y = 140, vy = 0, vx = 0, px = {} }
    pr.x = math.random(20, math.max(21, math.floor(vs.X - pr.w - 20)))
    local f = Instance.new("Frame")
    f.BackgroundTransparency = 1
    f.Size = UDim2.fromOffset(pr.w, pr.h)
    f.Parent = T.front and Props.front or Props.gui
    for ry, row in ipairs(T.art) do
        for cx = 1, #row do
            local c = row:sub(cx, cx)
            if c ~= "." then
                local px = Instance.new("Frame")
                px.BorderSizePixel = 0
                px.Size = UDim2.fromOffset(K, K)
                px.Position = UDim2.fromOffset((cx - 1) * K, (ry - 1) * K)
                px.BackgroundColor3 = Props.PAL[c] or Color3.new(1, 0, 1)
                px.BackgroundTransparency = 1 - S.propOp / 100
                px.Parent = f
                pr.px[#pr.px + 1] = px
            end
        end
    end
    local btn = Instance.new("TextButton") -- drag handle (the cage only has one on its top bar so Clawd stays clickable)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Size = T.front and UDim2.new(1, 0, 0, K * 2) or UDim2.fromScale(1, 1)
    btn.ZIndex = 5
    btn.Parent = f
    btn.InputBegan:Connect(function(i)
        if isPress(i) and not Props.drag then
            local p = ptr(i)
            local top = (workspace.CurrentCamera.ViewportSize.Y - S.margin) - pr.y - pr.h
            Props.drag = { pr = pr, input = i, grab = Vector2.new(pr.x, top) - p, start = p, moved = false }
            pr.vy = 0
        end
    end)
    pr.f = f
    Props.list[#Props.list + 1] = pr
    Props.nextAct = tick() + 6
    return true
end

conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    local d = Props.drag
    if d and sameInput(d.input, i) then -- only the finger that grabbed the prop
        local p = ptr(i)
        if (p - d.start).Magnitude > 10 then d.moved = true end
        if d.moved then
            local vs = workspace.CurrentCamera.ViewportSize
            d.pr.x = math.clamp(p.X + d.grab.X, 0, math.max(vs.X - d.pr.w, 0))
            d.pr.y = math.clamp((vs.Y - S.margin) - (p.Y + d.grab.Y) - d.pr.h, 0, vs.Y)
            d.pr.vy = 0
        end
    end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    local d = Props.drag
    if d and sameInput(d.input, i) and isPress(i) then
        Props.drag = nil
        if not d.moved and d.pr.type == "Ball" then -- a tap kicks the ball
            d.pr.vx = (math.random() < 0.5 and -1 or 1) * 320
            d.pr.vy = -300
        end
    end
end)

function Props.tick(dt, now)
    Props.gui.Enabled = S.props
    Props.front.Enabled = S.props
    if not S.props then return end
    local vs = workspace.CurrentCamera.ViewportSize
    local floorY = vs.Y - S.margin
    for _, pr in ipairs(Props.list) do
        if not (Props.drag and Props.drag.pr == pr) then
            if pr.y > 0 or pr.vy ~= 0 then
                pr.vy += S.gravity * dt
                pr.y -= pr.vy * dt
                if pr.y <= 0 then
                    pr.y = 0
                    if pr.type == "Ball" and pr.vy > 250 then pr.vy = -pr.vy * 0.55 else pr.vy = 0 end
                end
            end
            if pr.vx ~= 0 then
                pr.x += pr.vx * dt
                pr.vx *= (1 - math.min(1, dt * 0.9))
                if math.abs(pr.vx) < 8 then pr.vx = 0 end
                if pr.x < 0 then pr.x, pr.vx = 0, -pr.vx * 0.6
                elseif pr.x > vs.X - pr.w then pr.x, pr.vx = vs.X - pr.w, -pr.vx * 0.6 end
            end
        end
        pr.f.Position = UDim2.fromOffset(pr.x, floorY - pr.y - pr.h)
    end
end

-- solid props stop him
Props.BUMP = { Wall = "Oof, a wall.", Cage = "Hello, cage.", Box = "A box. In my way.", Table = "Table. Rude." }
function Props.collide(left, nl, w)
    if not S.props then return nl end
    local K = S.cSize
    local bl, bw = OX * K, 11 * K
    for _, pr in ipairs(Props.list) do
        if pr.T.solid and pr.y + pr.h > posY + 4 then
            local nbl, nbr = nl + bl, nl + bl + bw
            if nbr > pr.x and nbl < pr.x + pr.w then
                if nl > left then nl = pr.x - bl - bw else nl = pr.x + pr.w - bl end
                return nl, pr
            end
        end
    end
    return nl
end

function Props.floorAt(vs, w, fromY) -- height of whatever he'd land on
    if not S.props then return 0 end
    local cx = Props.leftOf(vs, w) + w / 2
    local best = 0
    for _, pr in ipairs(Props.list) do
        if pr.T.plat and cx > pr.x - 4 and cx < pr.x + pr.w + 4 then
            local top = pr.y + pr.h
            if top <= fromY + 6 and top > best then best = top end
        end
    end
    return best
end

function Props.cageAt(vs, w) -- the cage he's inside, if any
    if not S.props then return nil end
    local K = S.cSize
    local cx = Props.leftOf(vs, w) + w / 2
    for _, pr in ipairs(Props.list) do
        if pr.type == "Cage" and cx > pr.x + K and cx < pr.x + pr.w - K
            and posY >= pr.y - 4 and posY < pr.y + pr.h - K then
            return pr
        end
    end
end

function Props.begin(now, vs, w) -- pick something to go and play with
    local cands = {}
    for _, pr in ipairs(Props.list) do
        if pr.T.kind ~= "none" and not (Props.drag and Props.drag.pr == pr) then cands[#cands + 1] = pr end
    end
    if #cands == 0 then return end
    local pr = cands[math.random(#cands)]
    local left = Props.leftOf(vs, w)
    local tx = pr.x + pr.w / 2 - w / 2
    local lo, hi = math.min(left, tx), math.max(left, tx) + w
    for _, o in ipairs(Props.list) do -- don't try if a wall / cage / box is in the way
        if o ~= pr and o.T.solid and o.x < hi and o.x + o.w > lo then return end
    end
    Props.act = { pr = pr, phase = "walk", t0 = now }
end

function Props.actTick(dt, now, vs, w) -- returns state, frame, text
    local a = Props.act
    local pr = a and a.pr
    if not (S.props and pr and not pr.gone) or (Props.drag and Props.drag.pr == pr) then
        Props.act = nil
        return "idle", 1, nil
    end
    local K = S.cSize
    local kind = pr.T.kind
    local left = Props.leftOf(vs, w)
    local tx
    if kind == "look" or kind == "kick" then -- stand next to it
        if a.side == nil then a.side = (left + w / 2 < pr.x + pr.w / 2) and -1 or 1 end
        tx = a.side < 0 and (pr.x - (OX + 11) * K - 4) or (pr.x + pr.w - OX * K + 4)
    else
        tx = pr.x + pr.w / 2 - w / 2
    end

    if a.phase == "walk" then
        local dx = tx - left
        local step = WALK_SPEED * 1.5 * dt
        local reach = (kind == "hop") and (pr.w / 2 + 11 * K / 2 + 6) or 0
        if math.abs(dx) <= math.max(step, reach) + 1 then
            if kind == "hop" then
                a.phase, a.t0, a.left0, a.from = "jump", now, left, posY
            else
                Props.setLeft(vs, w, tx)
                a.phase, a.t0, a.dur = "do", now, 3 + math.random() * 4
                a.text = pr.T.lines and pr.T.lines[math.random(#pr.T.lines)] or nil
                if kind == "kick" then pr.vx = (a.side < 0 and 1 or -1) * (220 + math.random(140)) end
            end
        else
            Props.setLeft(vs, w, left + (dx > 0 and step or -step))
        end
        return "walk", math.floor(now / 0.2) % 2 + 1, nil
    elseif a.phase == "jump" then
        local t = (now - a.t0) / 0.5
        local top = pr.y + pr.h
        if t >= 1 then
            Props.setLeft(vs, w, tx)
            posY = top
            a.phase, a.t0, a.dur = "do", now, 3 + math.random() * 4
            a.text = pr.T.lines and pr.T.lines[math.random(#pr.T.lines)] or nil
            return "idle", 1, a.text
        end
        Props.setLeft(vs, w, a.left0 + (tx - a.left0) * t)
        posY = a.from + (top - a.from) * t + math.sin(t * math.pi) * 22
        return "fall", math.floor(now / 0.12) % 2 + 1, nil
    end

    -- doing the thing
    if kind == "sit" or kind == "sleep" then posY = pr.T.seat * K
    elseif kind == "hop" then posY = pr.y + pr.h end
    if now - a.t0 >= a.dur then
        Props.act = nil
        Props.nextAct = now + S.propEvery * (0.7 + math.random() * 0.6)
        homeX = posX
        if kind == "hop" then
            falling, bounced, vy, fallFrom = true, true, 0, posY -- hops back down
        else
            posY = 0
        end
        return "idle", 1, nil
    end
    local st = (kind == "sit" and "rest") or (kind == "sleep" and "sleep") or "idle"
    return st, 1, a.text
end

local function clawdTick(dt, now)
    cl.Visible = S.cShow
    if not S.cShow then return end
    local right = S.corner == "Bottom right"
    local vs = workspace.CurrentCamera.ViewportSize
    local w, h = CW * S.cSize, CH * S.cSize
    local state, frame, text = "idle", 1, nil
    local emoteSpec
    local cageP = Props.cageAt(vs, w)

    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        if lastHp and S.react and hum.Health < lastHp - 0.5 then hurtUntil = now + 0.7 end
        lastHp = hum.Health
    end

    if grabbing and grabMoved then
        state, text, frame = "grab", "Hey!", math.floor(now / 0.12) % 2 + 1
        Props.act = nil
        posX = right and (vs.X - pointer.X - w / 2) or (pointer.X - w / 2)
        posX = math.clamp(posX, 0, math.max(vs.X - w, 0))
        posY = math.clamp((vs.Y - S.margin) - (pointer.Y + h), 0, math.max(vs.Y - h, 0))
        vy = 0
    elseif falling then
        state, text, frame = "fall", "Wheee!", math.floor(now / 0.12) % 2 + 1
        local fl = Props.floorAt(vs, w, posY) -- lands on boxes and tables too
        vy += S.gravity * dt
        posY -= vy * dt
        if posY <= fl then
            posY = fl
            if S.bounce and not bounced and vy > 350 and fallFrom - fl > 30 then
                vy, bounced = -vy * 0.3, true
            else
                falling, vy = false, 0
                if fallFrom - fl > 30 then landUntil = now + 0.5 end
            end
        end
    elseif now < landUntil then
        state, text = "happy", "Oof!"
    elseif now < hurtUntil then
        state, text = "hurt", "Ouch!"
    elseif now < petUntil then
        state, text = "happy", "♥"
    elseif now < behindUntil then
        state, text = "alert", "Behind you: " .. behindText
    elseif cageP then
        state, text = "sad", Clawd.cageSay(cageP, now)
    elseif hitPlayer and S.point then
        state, text = "point", "Target: " .. hitPlayer.DisplayName .. " (" .. math.floor(hitDist) .. ")"
    elseif now < Clawd.emoteUntil and Clawd.emotes[Clawd.emote] then
        emoteSpec = Clawd.emotes[Clawd.emote]
        state, text, frame = emoteSpec.state, emoteSpec.text, math.floor(now / 0.25) % 2 + 1
    elseif S.vibe then
        if dancer then state, frame = "dance", math.floor(now * 4) % 4 + 1 else state = "sit" end
        if now < danceMsgUntil then
            text = "Dance mode unlocked!"
        else
            text = songs[songIdx] and ("♪ " .. songs[songIdx].name) or nil
        end
    elseif Props.act then
        state, frame, text = Props.actTick(dt, now, vs, w)
    elseif S.sleep and now - lastInput > S.sleepAfter then
        state = "sleep"
    elseif S.walk then
        if now >= nextSwitch then
            moving = not moving
            nextSwitch = now + (moving and (2 + math.random() * 3) or (1 + math.random() * 2))
            if moving then walkDir = math.random() < 0.5 and -1 or 1 end
        end
        if moving then
            local lo = math.max(S.margin, homeX - WALK_RANGE / 2)
            local hi = math.min(vs.X - w - S.margin, homeX + WALK_RANGE / 2)
            local left = Props.leftOf(vs, w)
            local nl, bumped = Props.collide(left, left + (right and -walkDir or walkDir) * WALK_SPEED * dt, w)
            Props.setLeft(vs, w, nl)
            if bumped then
                walkDir = -walkDir
                quipText, quipUntil = Props.BUMP[bumped.type] or "Oof.", now + 2
            elseif posX <= lo then posX, walkDir = lo, 1
            elseif posX >= hi then posX, walkDir = hi, -1 end
            state, frame = "walk", math.floor(now / 0.2) % 2 + 1
        end
    end

    -- walked off a box / table: fall
    if not (grabbing and grabMoved) and not falling and not Props.act
        and posY > Props.floorAt(vs, w, posY) + 1 then
        falling, bounced, vy, fallFrom = true, true, 0, posY
    end
    if Clawd.cageWas and not cageP then -- got out
        Clawd.cageWas = nil
        quipText, quipUntil = "Free at last!", now + 3
    end
    if (state == "idle" or state == "walk") and not Props.act then
        if S.props and S.propInteract and #Props.list > 0 and now >= Props.nextAct then
            Props.nextAct = now + S.propEvery * (0.7 + math.random() * 0.6)
            Props.begin(now, vs, w)
        end
        if S.emoteAuto and now >= Clawd.nextEmote then
            Clawd.nextEmote = now + S.emoteEvery * (0.8 + math.random() * 0.4)
            Clawd.play(Clawd.emoteNames[math.random(#Clawd.emoteNames)])
        end
    end

    if S.chatter and (state == "idle" or state == "walk") and now >= nextQuip then
        quipText = QUIPS[math.random(#QUIPS)]
        quipUntil = now + 4
        nextQuip = now + S.quipEvery * (0.8 + math.random() * 0.4)
    end
    if not text then
        if now < greetUntil then text = S.santa and "Merry Christmas!" or "Hi! I'm Clawd."
        elseif now < quipUntil then text = quipText end
    end

    local eyes = "open"
    if emoteSpec and emoteSpec.eyes then eyes = emoteSpec.eyes
    elseif state == "sit" or state == "rest" or state == "sad" or state == "happy" or state == "sleep" or state == "dance" then eyes = "squint"
    elseif state == "hurt" then eyes = "shut"
    elseif S.blink and now % 4 < 0.15 then eyes = "shut" end

    local hat = S.hat
    if hat == "Auto" then
        if (state == "sit" or state == "dance") and sound.IsPlaying then hat = "Headphones"
        elseif S.santa then hat = "Santa hat"
        else hat = "None" end
    end

    local flip = (state == "point" and not right) or (emoteSpec and emoteSpec.spin and math.floor(now / 0.12) % 2 == 0) or false
    render(state, frame, flip, eyes, hat)

    local bob = (S.bob and (state == "idle" or state == "sit")) and math.sin(now * 3) * 1.5 or 0
    local jit = (state == "alert" or state == "hurt" or (emoteSpec and emoteSpec.shake)) and math.random(-1, 1) or 0
    local sway = (state == "dance" or (emoteSpec and emoteSpec.sway)) and math.sin(now * 8) * 3 or 0
    local hop = 0
    if state == "happy" then hop = -math.abs(math.sin((petUntil - now) * 10)) * 6
    elseif state == "dance" then hop = -math.abs(math.sin(now * 8)) * 5
    elseif emoteSpec and emoteSpec.hop then hop = -math.abs(math.sin(now * 9)) * 8 end
    cl.AnchorPoint = Vector2.new(right and 1 or 0, 1)
    cl.Position = UDim2.new(right and 1 or 0, (right and -posX or posX) + jit + sway, 1,
        -(S.margin + posY) + bob + hop)

    bub.AnchorPoint = Vector2.new(right and 1 or 0, 1)
    bub.Position = UDim2.new(right and 1 or 0, 0, 0, -4)
    bub.Visible = S.bubbles and text ~= nil
    if text and bub.Text ~= text then bub.Text = text end

    note.Visible = state == "sit" or state == "sleep" or state == "dance"
    if note.Visible then
        local t = state == "sleep" and "z Z z" or "♪ ♫"
        if note.Text ~= t then note.Text = t end
        note.Position = UDim2.new(0.5, math.sin(now * 2) * 10 - 20, 0, -22 + math.sin(now * 3) * 3)
    end
end

------------------------------------------------------------------ fps counter
local fpsLbl = Instance.new("TextLabel")
fpsLbl.BackgroundTransparency = 1
fpsLbl.Size = UDim2.fromOffset(90, 16)
fpsLbl.Font = Enum.Font.GothamBold
fpsLbl.TextStrokeTransparency = 0.5
fpsLbl.Parent = gui
local fpsFrames, fpsT = 0, 0

local function fpsTick(dt)
    fpsLbl.Visible = S.fps
    if not S.fps then return end
    fpsFrames += 1
    fpsT += dt
    if fpsT >= 0.5 then
        local t = "FPS: " .. math.floor(fpsFrames / fpsT + 0.5)
        if S.fpsPing and Net.ping > 0 then t = t .. "  " .. math.floor(Net.ping + 0.5) .. " ms" end
        fpsLbl.Text = t
        fpsFrames, fpsT = 0, 0
    end
    local c = S.fpsCorner
    local right = c == "Bottom right" or c == "Top right"
    local bottom = c == "Bottom right" or c == "Bottom left"
    fpsLbl.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
    fpsLbl.Position = UDim2.new(right and 1 or 0, right and -6 or 6, bottom and 1 or 0, bottom and -4 or 6)
    fpsLbl.TextXAlignment = right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
    fpsLbl.TextSize = S.fpsSize
    fpsLbl.TextColor3 = S.fpsColor
    fpsLbl.TextTransparency = 1 - S.fpsOp / 100
end

------------------------------------------------------------------ christmas: pixel snow
local snowGui = Instance.new("ScreenGui")
snowGui.Name = "ClaudeSnow"
snowGui.IgnoreGuiInset = true
snowGui.ResetOnSpawn = false
snowGui.DisplayOrder = 990 -- under the ESP and Clawd
snowGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
local flakes = {}

local function newFlake(f, vsx, vsy, anywhere)
    f.x = math.random() * vsx
    f.y = anywhere and math.random() * vsy or -10
    f.v = 0.6 + math.random() * 0.8 -- fall speed factor
    f.s = math.random(1, 2)         -- 1x or 2x pixel size
    f.p = math.random() * 6.28      -- sway phase
    f.t = math.random() * 6.28      -- twinkle phase
end

local function snowTick(dt, now)
    snowGui.Enabled = S.snow
    if not S.snow then return end
    local vs = workspace.CurrentCamera.ViewportSize
    local K = S.snowSize
    for i = #flakes + 1, S.snowAmount do -- grow the pool when the slider goes up
        local fr = Instance.new("Frame")
        fr.BorderSizePixel = 0
        fr.Parent = snowGui
        local f = { fr = fr }
        newFlake(f, vs.X, vs.Y, true)
        flakes[i] = f
    end
    local base = S.snowOp / 100
    for i = 1, #flakes do
        local f = flakes[i]
        local fr = f.fr
        if i > S.snowAmount then
            if fr.Visible then fr.Visible = false end
        else
            f.y += S.snowSpeed * f.v * dt
            if f.y > vs.Y then newFlake(f, vs.X, vs.Y, false) end
            local px = K * f.s
            local x = f.x + math.sin(now * 0.8 + f.p) * S.snowWind
            local sz = UDim2.fromOffset(px, px)
            local pos = UDim2.fromOffset(math.floor(x / K) * K, math.floor(f.y / K) * K) -- snapped = pixel look
            local op = base
            if S.snowTwinkle then op = op * (0.55 + 0.45 * math.sin(now * 3 + f.t)) end
            if not fr.Visible then fr.Visible = true end
            if fr.Size ~= sz then fr.Size = sz end
            if fr.Position ~= pos then fr.Position = pos end
            if fr.BackgroundColor3 ~= S.snowColor then fr.BackgroundColor3 = S.snowColor end
            fr.BackgroundTransparency = 1 - op
        end
    end
end

------------------------------------------------------------------ mm2 roles + optimized highlights
local roleOf, deadOf = {}, {}

local Mm2 = { gun = {} }
-- is this actually Murder Mystery 2? (so none of the MM2 logic runs in other games, like Flick)
function Mm2.inGame()
    return S.mmForce or game.PlaceId == 142823291 or game.GameId == 66654135
end
function Mm2.rules() return S.aimMM2 and Mm2.inGame() end
function Mm2.need() return (S.aim or S.aimTrig) and Mm2.rules() end -- the role check only runs when aim assist needs it
function Mm2.role(p)
    local r = roleOf[p.Name]
    if r then return r end
    local ch, bp = p.Character, p:FindFirstChild("Backpack")
    local function has(n) return (ch and ch:FindFirstChild(n)) or (bp and bp:FindFirstChild(n)) end
    if has("Knife") then return "Murderer" end
    if has("Gun") then return "Sheriff" end
    return "Innocent"
end
function Mm2.iAmShooter()
    local r = Mm2.role(lp)
    return r == "Sheriff" or r == "Hero"
end

-- dropped gun: event based (no per-frame polling), one Highlight on the GunDrop
function Mm2.gunOff()
    if Mm2.gun.hl then Mm2.gun.hl:Destroy() end
    Mm2.gun.hl, Mm2.gun.obj = nil, nil
end
function Mm2.gunStyle()
    local hl = Mm2.gun.hl
    if not hl then return end
    hl.FillColor = S.gunFill
    hl.OutlineColor = S.gunOutline
    hl.FillTransparency = 1 - S.gunFillOp / 100
    hl.OutlineTransparency = 1 - S.gunOutOp / 100
end
function Mm2.gunOn(obj, fresh)
    if not Mm2.inGame() then return end
    Mm2.gun.obj = obj
    if S.gunEsp and not Mm2.gun.hl then
        local hl = Instance.new("Highlight")
        hl.Name = "MM2MDG"
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = obj
        Mm2.gun.hl = hl
        Mm2.gunStyle()
    end
    if fresh and S.gunNotify then notify("Gun dropped!", "The sheriff is down. Grab the gun!") end
end
function Mm2.gunRefresh() -- after the ESP toggle changes
    if S.gunEsp then
        local obj = Mm2.gun.obj or workspace:FindFirstChild("GunDrop")
        if obj then Mm2.gunOn(obj, false) end
    elseif Mm2.gun.hl then
        Mm2.gun.hl:Destroy()
        Mm2.gun.hl = nil
    end
end
conns[#conns + 1] = workspace.ChildAdded:Connect(function(c)
    if c.Name == "GunDrop" and Mm2.inGame() then Mm2.gunOn(c, true) end
end)
conns[#conns + 1] = workspace.ChildRemoved:Connect(function(c)
    if c == Mm2.gun.obj then Mm2.gunOff() end
end)
do
    local g0 = workspace:FindFirstChild("GunDrop") -- already on the ground when the script starts
    if g0 and Mm2.inGame() then Mm2.gunOn(g0, false) end
end
local sheriffAlive = false
local mmBusy, mmRemote, mmWarned = false, nil, false
local mmHL, mmKeys = {}, {}

local function mmKey(p)
    if deadOf[p.Name] then return "Dead" end
    local r = roleOf[p.Name]
    if r == "Murderer" then return "Murderer" end
    if r == "Sheriff" then return "Sheriff" end
    if r == "Hero" and not sheriffAlive then return "Hero" end
    return "Innocent"
end

local function mmColor(key)
    if key == "Murderer" then return S.mmMurderer end
    if key == "Sheriff" then return S.mmSheriff end
    if key == "Hero" then return S.mmHero end
    return S.mmInnocent
end

local function mmApply(force) -- only touches a highlight when its role changed
    if not S.mmHL then return end
    if force then mmKeys = {} end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local ch = p.Character
            local hl = mmHL[p]
            if not hl or hl.Parent ~= ch then
                if hl then hl:Destroy() end
                hl = Instance.new("Highlight")
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillTransparency = 1 - S.mmHLOp / 100
                hl.Parent = ch
                mmHL[p] = hl
                mmKeys[p] = nil
            end
            local key = mmKey(p)
            if mmKeys[p] ~= key then
                mmKeys[p] = key
                if key == "Dead" then
                    hl.Enabled = false
                else
                    local c = mmColor(key)
                    hl.Enabled = true
                    hl.FillColor = c
                    hl.OutlineColor = c
                end
            end
        end
    end
end

local function mmClear()
    for _, h in pairs(mmHL) do h:Destroy() end
    mmHL, mmKeys = {}, {}
end

local function mmOpacity()
    for _, h in pairs(mmHL) do h.FillTransparency = 1 - S.mmHLOp / 100 end
end

local function mmRefresh() -- one network call per second, off the render thread
    if mmBusy or not (S.mm2 or S.mmHL or Mm2.need()) then return end
    mmBusy = true
    task.spawn(function()
        pcall(function()
            if not (mmRemote and mmRemote.Parent) then
                mmRemote = ReplicatedStorage:FindFirstChild("GetPlayerData", true)
            end
            if mmRemote and mmRemote:IsA("RemoteFunction") then
                local data = mmRemote:InvokeServer()
                if type(data) == "table" then
                    local nr, nd, sa = {}, {}, false
                    for name, info in pairs(data) do
                        if type(info) == "table" then
                            nr[name] = info.Role
                            local dead = info.Dead or info.Killed
                            if dead then nd[name] = true end
                            if info.Role == "Sheriff" and not dead then sa = true end
                        end
                    end
                    roleOf, deadOf, sheriffAlive = nr, nd, sa
                    mmApply(false)
                end
            elseif S.mmHL and not mmWarned then
                mmWarned = true
                notify("MM2 roles", "GetPlayerData remote not found in this game.")
            end
        end)
        mmBusy = false
    end)
end

local function roleColor(p, ch)
    if not S.mm2 then return nil end
    local r = roleOf[p.Name]
    if not r then -- fallback: whatever tool they're holding
        local bp = p:FindFirstChild("Backpack")
        local function has(n) return (ch and ch:FindFirstChild(n)) or (bp and bp:FindFirstChild(n)) end
        if has("Knife") then r = "Murderer" elseif has("Gun") then r = "Sheriff" end
    end
    if r == "Murderer" then return S.mmMurderer end
    if r == "Sheriff" then return S.mmSheriff end
    if r == "Hero" and not sheriffAlive then return S.mmHero end
    return S.mmInnocent
end

local function pick(base, teamOn, p, rc)
    if rc then return rc end
    if teamOn and p and p.Team then return p.TeamColor.Color end
    return base
end

local function mmHook(plr)
    conns[#conns + 1] = plr.CharacterAdded:Connect(function()
        task.wait(0.3)
        mmApply(false)
    end)
end
for _, p in ipairs(Players:GetPlayers()) do mmHook(p) end
conns[#conns + 1] = Players.PlayerAdded:Connect(mmHook)
conns[#conns + 1] = Players.PlayerRemoving:Connect(function(plr)
    if mmHL[plr] then mmHL[plr]:Destroy() end
    mmHL[plr], mmKeys[plr] = nil, nil
end)

------------------------------------------------------------------ bots (NPCs)
local botSet, botScanned = {}, false
local function considerBot(inst)
    if inst:IsA("Humanoid") then
        local m = inst.Parent
        if m and m:IsA("Model") and m ~= lp.Character and not Players:GetPlayerFromCharacter(m) then
            botSet[m] = true
        end
    end
end
conns[#conns + 1] = workspace.DescendantAdded:Connect(considerBot)
local function scanBots() -- one-time scan of what's already in the game
    if botScanned then return end
    botScanned = true
    task.spawn(function()
        for i, d in ipairs(workspace:GetDescendants()) do
            pcall(considerBot, d)
            if i % 1500 == 0 then task.wait() end
        end
    end)
end

local Bots = { info = {} }
function Bots.sample(now) -- every 0.25s: remember when each bot last moved
    for m in pairs(botSet) do
        if m:IsDescendantOf(workspace) then
            local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
            if root then
                local inf = Bots.info[m]
                local pos = root.Position
                if not inf then Bots.info[m] = { pos = pos, t = now }
                elseif (pos - inf.pos).Magnitude > 0.2 then inf.pos, inf.t = pos, now end
            end
        else
            botSet[m], Bots.info[m] = nil, nil
        end
    end
end
function Bots.ragdoll(m, now) -- a "bot" that stopped moving is most likely a dead body / ragdoll
    if not S.aimBotRag then return false end
    local inf = Bots.info[m]
    return inf ~= nil and now - inf.t >= S.botStillSec
end
function Bots.list(now) -- live bots the aim assist and trigger may use
    local out = {}
    for m in pairs(botSet) do
        local hum = m:FindFirstChildOfClass("Humanoid")
        local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        if hum and root and hum.Health > 0 and m.Parent and m ~= lp.Character
            and not Players:GetPlayerFromCharacter(m) and not Bots.ragdoll(m, now) then
            out[#out + 1] = m
        end
    end
    return out
end

------------------------------------------------------------------ esp
local objs = {}

local function mk()
    local o = {}
    o.box = Instance.new("Frame")
    o.box.BackgroundTransparency = 1
    o.box.BorderSizePixel = 0
    o.box.AnchorPoint = Vector2.new(0.5, 0)
    o.box.Visible = false
    o.box.Parent = gui
    o.stroke = Instance.new("UIStroke")
    o.stroke.Parent = o.box

    o.cor = {}
    for i = 1, 8 do
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.Visible = false
        f.Parent = gui
        o.cor[i] = f
    end

    o.name = Instance.new("TextLabel")
    o.name.BackgroundTransparency = 1
    o.name.Size = UDim2.fromOffset(260, 16)
    o.name.Font = Enum.Font.GothamBold
    o.name.Visible = false
    o.name.Parent = gui

    o.hbg = Instance.new("Frame")
    o.hbg.BackgroundColor3 = Color3.new(0, 0, 0)
    o.hbg.BorderSizePixel = 0
    o.hbg.Visible = false
    o.hbg.Parent = gui
    o.hfill = Instance.new("Frame")
    o.hfill.AnchorPoint = Vector2.new(0, 1)
    o.hfill.Position = UDim2.fromScale(0, 1)
    o.hfill.BorderSizePixel = 0
    o.hfill.Parent = o.hbg

    o.hp = Instance.new("TextLabel")
    o.hp.BackgroundTransparency = 1
    o.hp.Size = UDim2.fromOffset(30, 12)
    o.hp.Font = Enum.Font.GothamBold
    o.hp.TextSize = 11
    o.hp.TextColor3 = Color3.new(1, 1, 1)
    o.hp.Visible = false
    o.hp.Parent = gui

    o.line = Instance.new("Frame")
    o.line.AnchorPoint = Vector2.new(0.5, 0.5)
    o.line.BorderSizePixel = 0
    o.line.Visible = false
    o.line.Parent = gui

    o.hl = Instance.new("Highlight")
    o.hl.Parent = gui
    return o
end

local function hide(o)
    o.box.Visible, o.name.Visible, o.hbg.Visible, o.hp.Visible, o.line.Visible = false, false, false, false, false
    for _, f in ipairs(o.cor) do f.Visible = false end
    o.hl.Adornee = nil
end

local function destroyObj(p)
    local o = objs[p]
    if not o then return end
    o.box:Destroy() o.name:Destroy() o.hbg:Destroy() o.hp:Destroy() o.line:Destroy() o.hl:Destroy()
    for _, f in ipairs(o.cor) do f:Destroy() end
    objs[p] = nil
end

local function clearBots()
    for k in pairs(objs) do
        if typeof(k) == "Instance" and k:IsA("Model") then destroyObj(k) end
    end
end

local rp2 = RaycastParams.new()
rp2.FilterType = Enum.RaycastFilterType.Exclude
rp2.RespectCanCollide = true
local function visibleFrom(camPos, ch, root)
    rp2.FilterDescendantsInstances = { lp.Character, ch }
    local head = ch:FindFirstChild("Head")
    if not workspace:Raycast(camPos, root.Position - camPos, rp2) then return true end
    if head and not workspace:Raycast(camPos, head.Position - camPos, rp2) then return true end
    return false
end

-- top and bottom of a player from their head / root / hip height (never from GetBoundingBox, which also counts
-- tools and effects, like a thrown knife flying out of the map). X and Z come from the root or torso.
local function charBounds(ch, hum, root)
    local anchor = root
    if S.boxAnchor == "Torso" then
        anchor = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or root
    end
    local head = ch:FindFirstChild("Head")
    local top = head and (head.Position.Y + head.Size.Y / 2) or (root.Position.Y + root.Size.Y * 1.3)
    local bottom = root.Position.Y - hum.HipHeight - root.Size.Y / 2
    if bottom >= top - 1 then bottom = root.Position.Y - 3 end
    local x, z = anchor.Position.X, anchor.Position.Z
    return Vector3.new(x, top, z), Vector3.new(x, bottom, z)
end

local function drawBox(o, cx, ty, w, h, col, mo)
    local op = S.boxOp / 100 * mo
    o.box.Position = UDim2.fromOffset(cx, ty)
    o.box.Size = UDim2.fromOffset(w, h)
    o.box.BackgroundColor3 = col
    o.box.BackgroundTransparency = S.boxFill and (1 - S.boxFillOp / 100 * op) or 1
    o.stroke.Enabled = S.boxStyle == "Full"
    o.stroke.Color = col
    o.stroke.Thickness = S.boxThick
    o.stroke.Transparency = 1 - op
    o.box.Visible = S.boxStyle == "Full" or S.boxFill
    if S.boxStyle == "Corners" then
        local L = math.clamp(math.min(w, h) * 0.3, 4, 40)
        local t = S.boxThick
        local l, tp, r, b = cx - w / 2, ty, cx + w / 2, ty + h
        local specs = {
            { l, tp, L, t }, { l, tp, t, L },
            { r - L, tp, L, t }, { r - t, tp, t, L },
            { l, b - t, L, t }, { l, b - L, t, L },
            { r - L, b - t, L, t }, { r - t, b - L, t, L },
        }
        for i, sp in ipairs(specs) do
            local f = o.cor[i]
            f.Position = UDim2.fromOffset(sp[1], sp[2])
            f.Size = UDim2.fromOffset(sp[3], sp[4])
            f.BackgroundColor3 = col
            f.BackgroundTransparency = 1 - op
            f.Visible = true
        end
    end
end

local function espUpdate()
    local cam = workspace.CurrentCamera
    local vs = cam.ViewportSize
    local ctr = vs / 2
    local camPos = cam.CFrame.Position
    local mo = S.masterOp / 100
    local origin
    if S.origin == "Center" then origin = ctr
    elseif S.origin == "Mouse" then origin = cursorPos()
    else origin = Vector2.new(ctr.X, vs.Y) end

    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp then
            local o = objs[p]
            if not o then o = mk() objs[p] = o end
            hide(o)
            local ch = p.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local root = ch and ch:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.Health > 0 and not (S.mm2 and S.mmHideDead and deadOf[p.Name]) then
                list[#list + 1] = { p = p, o = o, ch = ch, hum = hum, root = root,
                    dist = (root.Position - camPos).Magnitude }
            end
        end
    end
    if S.bots then
        local blist = {}
        for m in pairs(botSet) do
            local bo = objs[m]
            if bo then hide(bo) end
            if not m:IsDescendantOf(workspace) then
                botSet[m] = nil
                if bo then destroyObj(m) end
            else
                local hum = m:FindFirstChildOfClass("Humanoid")
                local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                if hum and root and hum.Health > 0 and m ~= lp.Character
                    and not Players:GetPlayerFromCharacter(m) and not Bots.ragdoll(m, tick()) then
                    blist[#blist + 1] = { m = m, hum = hum, root = root,
                        dist = (root.Position - camPos).Magnitude }
                end
            end
        end
        table.sort(blist, function(a, b) return a.dist < b.dist end)
        for i = 1, math.min(#blist, S.botMax) do
            local b = blist[i]
            local o = objs[b.m]
            if not o then o = mk() objs[b.m] = o end
            list[#list + 1] = { p = nil, o = o, ch = b.m, hum = b.hum, root = b.root, dist = b.dist }
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)

    local needVis = (S.boxes and S.boxWall) or (S.tracers and S.trWall) or (S.chams and S.chamsWall)
    local cand = {}
    for i = 1, math.min(#list, S.espMax) do
        local e = list[i]
        local p, o, ch, hum, root, dist = e.p, e.o, e.ch, e.hum, e.root, e.dist
        local rc = p and roleColor(p, ch) or (not p and S.botColor) or nil
        local vis = true
        if needVis then vis = visibleFrom(camPos, ch, root) end

        local doBox = S.boxes and dist <= S.boxMax and (vis or not S.boxWall)
        local doName = S.names and dist <= S.nameMax
        local doHp = S.health and dist <= S.hpMax

        if S.chams and dist <= S.chamsMax and (vis or not S.chamsWall) then
            local c = pick(S.chamsColor, S.chamsTeam, p, rc)
            o.hl.Adornee = ch
            o.hl.FillColor = c
            o.hl.OutlineColor = S.chamsTeam and c or S.chamsOutline
            o.hl.FillTransparency = 1 - S.chamsFill / 100 * mo
            o.hl.OutlineTransparency = 1 - S.chamsOutOp / 100 * mo
            o.hl.DepthMode = S.chamsThru and Enum.HighlightDepthMode.AlwaysOnTop
                or Enum.HighlightDepthMode.Occluded
        end

        if doBox or doName or doHp then
            local topW, botW = charBounds(ch, hum, root)
            local top = cam:WorldToViewportPoint(topW)
            local bot = cam:WorldToViewportPoint(botW)
            if top.Z > 0 and bot.Z > 0 then
                local h = math.abs(bot.Y - top.Y)
                local w = h * S.boxWidth / 100
                local cx = (top.X + bot.X) / 2
                local ty = math.min(top.Y, bot.Y)

                if doBox then drawBox(o, cx, ty, w, h, pick(S.boxColor, S.boxTeam, p, rc), mo) end

                if doName then
                    local txt
                    if p then
                        txt = S.nameDisplay and p.DisplayName or p.Name
                    else
                        txt = hum.DisplayName ~= "" and hum.DisplayName or ch.Name
                        if S.botTag then txt = "[BOT] " .. txt end
                    end
                    if S.nameShowDist then txt ..= " [" .. math.floor(dist) .. "]" end
                    if S.nameTeam and p and p.Team then txt ..= " (" .. p.Team.Name .. ")" end
                    local op = S.nameOp / 100 * mo
                    o.name.Text = txt
                    o.name.TextColor3 = pick(S.nameColor, S.nameTeamColor, p, rc)
                    o.name.TextSize = S.nameSize
                    o.name.TextTransparency = 1 - op
                    o.name.TextStrokeTransparency = S.nameStroke and (1 - op * 0.8) or 1
                    if S.namePos == "Below box" then
                        o.name.AnchorPoint = Vector2.new(0.5, 0)
                        o.name.Position = UDim2.fromOffset(cx, ty + h + 3)
                    else
                        o.name.AnchorPoint = Vector2.new(0.5, 1)
                        o.name.Position = UDim2.fromOffset(cx, ty - 3)
                    end
                    o.name.Visible = true
                end

                if doHp then
                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    local bw = S.hpWidth
                    local rightSide = S.hpPos == "Right"
                    local bx = rightSide and (cx + w / 2 + 3) or (cx - w / 2 - 3 - bw)
                    local op = S.hpOp / 100 * mo
                    o.hbg.Position = UDim2.fromOffset(bx, ty)
                    o.hbg.Size = UDim2.fromOffset(bw, h)
                    o.hbg.BackgroundTransparency = 1 - 0.7 * op
                    o.hfill.Size = UDim2.fromScale(1, pct)
                    o.hfill.BackgroundColor3 = S.hpMode == "Solid" and S.hpColor or RED:Lerp(GREEN, pct)
                    o.hfill.BackgroundTransparency = 1 - op
                    o.hbg.Visible = true
                    if S.hpNum then
                        o.hp.Text = tostring(math.floor(hum.Health))
                        o.hp.TextTransparency = 1 - op
                        o.hp.TextStrokeTransparency = 1 - op * 0.8
                        o.hp.AnchorPoint = Vector2.new(rightSide and 0 or 1, 0.5)
                        o.hp.Position = UDim2.fromOffset(rightSide and (bx + bw + 2) or (bx - 2), ty + h * (1 - pct))
                        o.hp.Visible = true
                    end
                end
            end
        end

        if S.tracers and dist <= S.trDist and (vis or not S.trWall) then
            local tpos
            if S.trTarget == "Head" then
                tpos = (ch:FindFirstChild("Head") or root).Position
            elseif S.trTarget == "Feet" then
                tpos = root.Position - Vector3.new(0, 3, 0)
            else
                tpos = (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or root).Position
            end
            local sp = cam:WorldToViewportPoint(tpos)
            local onScreen = sp.X >= 0 and sp.X <= vs.X and sp.Y >= 0 and sp.Y <= vs.Y
            if sp.Z > 0 and (onScreen or not S.trOnScreen) then
                cand[#cand + 1] = { o = o, sp = sp, dist = dist, hum = hum, p = p, rc = rc }
            end
        end
    end

    for i = 1, math.min(#cand, S.trMax) do
        local c = cand[i]
        local pt = Vector2.new(math.clamp(c.sp.X, 0, vs.X), math.clamp(c.sp.Y, 0, vs.Y))
        local d = pt - origin
        local t = math.clamp(c.dist / S.trDist, 0, 1)
        local col = S.tracerColor
        if c.rc then col = c.rc
        elseif S.trMode == "Health" then
            col = RED:Lerp(GREEN, math.clamp(c.hum.Health / math.max(c.hum.MaxHealth, 1), 0, 1))
        elseif S.trMode == "Distance" then
            col = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 200, 255), t)
        elseif S.trMode == "Team" and c.p and c.p.Team then
            col = c.p.TeamColor.Color
        end
        local op = S.trOpacity / 100 * mo
        if S.trFade then op = op * (1 - 0.7 * t) end
        local l = c.o.line
        l.Size = UDim2.fromOffset(d.Magnitude, S.trThick)
        l.Position = UDim2.fromOffset((origin.X + pt.X) / 2, (origin.Y + pt.Y) / 2)
        l.Rotation = math.deg(math.atan2(d.Y, d.X))
        l.BackgroundColor3 = col
        l.BackgroundTransparency = 1 - op
        l.Visible = true
    end
end

------------------------------------------------------------------ aim assist (+ floating button)
local Aim = { target = nil, drag = false, moved = false, dragStart = Vector2.new(), grab = Vector2.new() }
do
    local g = Instance.new("ScreenGui")
    g.Name = "ClaudeAim"
    g.IgnoreGuiInset = true
    g.ResetOnSpawn = false
    g.DisplayOrder = 997
    g.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    Aim.gui = g

    local ring = Instance.new("Frame") -- FOV circle
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.BackgroundTransparency = 1
    ring.Visible = false
    ring.Parent = g
    Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
    Aim.ring = ring
    Aim.ringStroke = Instance.new("UIStroke", ring)

    local btn = Instance.new("TextButton") -- draggable on/off button
    btn.AnchorPoint = Vector2.new(0.5, 0.5)
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Parent = g
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local st = Instance.new("UIStroke", btn)
    st.Color = Color3.new(1, 1, 1)
    st.Transparency = 0.6
    st.Thickness = 2
    Aim.btn = btn
end

do
    local m = Instance.new("TextButton") -- drag it onto your game's shoot button
    m.AnchorPoint = Vector2.new(0.5, 0.5)
    m.AutoButtonColor = false
    m.Text = "TAP"
    m.Font = Enum.Font.GothamBold
    m.TextSize = 12
    m.TextColor3 = Color3.new(1, 1, 1)
    m.BackgroundColor3 = Color3.fromRGB(255, 170, 40)
    m.BackgroundTransparency = 0.25
    m.Size = UDim2.fromOffset(52, 52)
    m.Visible = false
    m.Parent = Aim.gui
    Instance.new("UICorner", m).CornerRadius = UDim.new(1, 0)
    local st = Instance.new("UIStroke", m)
    st.Color = Color3.new(1, 1, 1)
    st.Thickness = 2
    Aim.mark = m
end
conns[#conns + 1] = Aim.mark.InputBegan:Connect(function(i)
    if isPress(i) and not Aim.mIn then
        local vs = workspace.CurrentCamera.ViewportSize
        Aim.mIn = i
        Aim.mGrab = Vector2.new(S.aimTapX * vs.X, S.aimTapY * vs.Y) - ptr(i)
    end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    if Aim.mIn and sameInput(Aim.mIn, i) then -- only the finger on the marker
        local vs = workspace.CurrentCamera.ViewportSize
        local p = ptr(i)
        S.aimTapX = math.clamp((p.X + Aim.mGrab.X) / vs.X, 0.02, 0.98)
        S.aimTapY = math.clamp((p.Y + Aim.mGrab.Y) / vs.Y, 0.02, 0.98)
    end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    if Aim.mIn and sameInput(Aim.mIn, i) and isPress(i) then Aim.mIn = nil end
end)

function Aim.set(v)
    pcall(function() if Aim.el then Aim.el:Set(v) end end) -- keeps the Rayfield toggle in sync
    S.aim = v
end

conns[#conns + 1] = Aim.btn.InputBegan:Connect(function(i)
    if isPress(i) and not Aim.input then -- only the finger that touched the button counts
        local vs = workspace.CurrentCamera.ViewportSize
        Aim.input, Aim.drag, Aim.moved = i, true, false
        Aim.dragStart = ptr(i)
        Aim.grab = Vector2.new(S.aimBtnX * vs.X, S.aimBtnY * vs.Y) - Aim.dragStart
    end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    if Aim.drag and Aim.input and sameInput(Aim.input, i) then -- camera / joystick fingers are ignored
        local p = ptr(i)
        if not S.aimBtnLock and (p - Aim.dragStart).Magnitude > 12 then Aim.moved = true end
        if Aim.moved then
            local vs = workspace.CurrentCamera.ViewportSize
            S.aimBtnX = math.clamp((p.X + Aim.grab.X) / vs.X, 0.03, 0.97)
            S.aimBtnY = math.clamp((p.Y + Aim.grab.Y) / vs.Y, 0.03, 0.97)
        end
    end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    if Aim.drag and Aim.input and sameInput(Aim.input, i) and isPress(i) then
        Aim.drag, Aim.input = false, nil
        if not Aim.moved then Aim.set(not S.aim) end -- a tap toggles, a drag just moves it
    end
end)

conns[#conns + 1] = UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.UserInputType == Enum.UserInputType.Touch then Cursor.pos = ptr(i) end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i, gp)
    if not gp and i.UserInputType == Enum.UserInputType.Touch then Cursor.pos = ptr(i) end
end)

function Aim.part(ch)
    if S.aimPart == "Head" then return ch:FindFirstChild("Head") end
    if S.aimPart == "Torso" then
        return ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("HumanoidRootPart")
    end
    return ch:FindFirstChild("HumanoidRootPart")
end

function Aim.fov() -- radius (px) a player has to be inside to be picked
    if not S.aimFovOn then return math.huge end
    if S.aimFovMode == "Auto detection" then return S.aimAutoMax end
    return S.aimFov
end

-- ping: measured twice a second. The aim leads by half of it (that's how old the positions you see are).
function Aim.pingTick(dt)
    Aim.pingT = (Aim.pingT or 0) + dt
    if Aim.pingT < 0.5 then return end
    Aim.pingT = 0
    local ms
    pcall(function() ms = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if not ms then pcall(function() ms = lp:GetNetworkPing() * 2000 end) end
    if ms and ms > 0 then Net.ping = Net.ping == 0 and ms or (Net.ping * 0.7 + ms * 0.3) end
end
function Aim.lead() -- seconds to lead a moving target by
    local t = S.aimPred and S.aimPredMs / 1000 or 0
    if S.aimPing then t += math.min(Net.ping, 400) / 2000 * (S.aimPingPct / 100) end
    return t
end

function Aim.entities() -- players, plus bots when "Aim at bots" is on
    local list = Players:GetPlayers()
    if S.aimBots then
        for _, m in ipairs(Bots.list(tick())) do list[#list + 1] = m end
    end
    return list
end

function Aim.valid(p, cam, center, camPos, noWall)
    if p == lp then return end
    local isPlr = p:IsA("Player")
    local ch = isPlr and p.Character or p
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local part = ch and Aim.part(ch)
    if not (hum and part and hum.Health > 0) then return end
    if not isPlr and (not S.aimBots or Bots.ragdoll(p, tick())) then return end
    if isPlr and S.aimTeam and p.Team and lp.Team and p.Team == lp.Team then return end
    if isPlr and S.mm2 and S.mmHideDead and deadOf[p.Name] then return end
    if Mm2.rules() and (not isPlr or deadOf[p.Name] or Mm2.role(p) ~= "Murderer") then return end
    local dist = (part.Position - camPos).Magnitude
    if dist > S.aimDist then return end
    local sp = cam:WorldToViewportPoint(part.Position)
    if sp.Z <= 0 then return end
    local px = (Vector2.new(sp.X, sp.Y) - center).Magnitude
    if px > Aim.fovR then return end
    if S.aimWall and not noWall and not visibleFrom(camPos, ch, part) then return end
    return part, px, dist, hum
end

function Aim.scoreOf(px, dist, hum)
    if S.aimPriority == "Closest distance" then return dist end
    if S.aimPriority == "Lowest health" then return hum.Health end
    return px
end

function Aim.pick(cam, center, camPos)
    local list = {}
    for _, p in ipairs(Aim.entities()) do
        local part, px, dist, hum = Aim.valid(p, cam, center, camPos, true)
        if part then list[#list + 1] = { p = p, score = Aim.scoreOf(px, dist, hum) } end
    end
    table.sort(list, function(a, b) return a.score < b.score end)
    for _, e in ipairs(list) do -- wall check only on the best few, not everyone
        if Aim.valid(e.p, cam, center, camPos, false) then return e.p, e.score end
    end
end

function Aim.better(new, cur)
    local sens = S.aimSwitch
    if S.aimPriority == "Closest to crosshair" then return new < cur - (8 + (100 - sens) * 0.9) end
    return new < cur * (0.5 + sens / 200)
end
function Aim.delay() return 0.08 + (100 - S.aimSwitch) / 100 * 0.4 end

function Aim.ui(center)
    local btn = Aim.btn
    btn.Visible = S.aimBtn
    if not S.aimBtn then Aim.drag, Aim.input = false, nil end
    if S.aimBtn then
        local sz = S.aimBtnSize
        btn.Size = UDim2.fromOffset(sz, sz)
        btn.Position = UDim2.fromScale(S.aimBtnX, S.aimBtnY)
        btn.BackgroundColor3 = S.aim and S.aimOnColor or S.aimOffColor
        btn.BackgroundTransparency = 1 - S.aimBtnOp / 100
        btn.TextTransparency = (1 - S.aimBtnOp / 100) * 0.5
        local t = S.aim and "AIM\nON" or "AIM\nOFF"
        if btn.Text ~= t then btn.Text = t end
    end
    Aim.mark.Visible = S.aimTapEdit
    if S.aimTapEdit then Aim.mark.Position = UDim2.fromScale(S.aimTapX, S.aimTapY) else Aim.mIn = nil end
    local show = S.aim and S.aimFovShow and S.aimFovOn
    Aim.ring.Visible = show
    if show then
        local r = S.aimFovMode == "Auto detection" and Aim.autoR or S.aimFov
        Aim.ring.Size = UDim2.fromOffset(r * 2, r * 2)
        Aim.ring.Position = UDim2.fromOffset(center.X, center.Y)
        Aim.ringStroke.Color = S.aimFovColor
        Aim.ringStroke.Transparency = 1 - S.aimFovOp / 100
    end
end

-- how the trigger "presses fire": Auto = a touch on phones, a mouse click on PC
function Aim.method()
    local m = S.aimTrigMethod
    if m == "Auto" then return MOBILE and "Touch" or "Mouse click" end
    return m
end

local okVIM, vim = pcall(game.GetService, game, "VirtualInputManager")
Aim.VIM = okVIM and vim or nil

function Aim.overButton(x, y) -- never tap our own aim button
    local b = Aim.btn
    if not (b and b.Visible) then return false end
    local p, sz = b.AbsolutePosition, b.AbsoluteSize
    return x >= p.X and x <= p.X + sz.X and y >= p.Y and y <= p.Y + sz.Y
end

function Aim.tap(x, y) -- imitates a finger tapping the screen; the touch starts immediately
    if Aim.overButton(x, y) then return end
    local vim = Aim.VIM
    if not vim then return end
    Aim.touchId = ((Aim.touchId or 0) + 1) % 50
    local id = 100 + Aim.touchId
    if pcall(function() vim:SendTouchEvent(id, 0, x, y) end) then -- 0 = touch begins
        task.delay(0.03, function() pcall(function() vim:SendTouchEvent(id, 2, x, y) end) end) -- 2 = ends
    else -- no touch events here: a virtual mouse press is also read as a tap
        pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
        task.delay(0.03, function() pcall(function() vim:SendMouseButtonEvent(x, y, 0, false, game, 0) end) end)
    end
end

function Aim.click(x, y) -- a real mouse click, sent right away
    if S.aimTrigMove then
        if mousemoveabs then pcall(mousemoveabs, x, y)
        elseif Aim.VIM then pcall(function() Aim.VIM:SendMouseMoveEvent(x, y, game) end) end
    end
    if mouse1click then
        pcall(mouse1click)
    elseif Aim.VIM then
        pcall(function() Aim.VIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
        task.delay(0.02, function() pcall(function() Aim.VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end) end)
    end
end

-- where the touch / click goes: on the target, the screen center, or the point you set (your game's shoot button)
function Aim.firePoint(vs, sx, sy)
    if S.aimTrigPoint == "Custom point" then return S.aimTapX * vs.X, S.aimTapY * vs.Y end
    if S.aimTrigPoint == "Screen center" then return vs.X / 2, vs.Y / 2 end
    return sx, sy
end

function Aim.fire(method, x, y, tool)
    if method == "Touch" then Aim.tap(x, y)
    elseif method == "Tool Activate" then
        if tool then pcall(function() tool:Activate() end) end
    else Aim.click(x, y) end
end

-- start / stop holding the fire input (for games where you hold to shoot)
function Aim.pressDown(x, y)
    if Aim.holding then return end
    Aim.holding, Aim.holdPos, Aim.holdKind = true, Vector2.new(x, y), nil
    local method = Aim.method()
    if method == "Touch" then
        local vim = Aim.VIM
        if not vim then return end
        Aim.touchId = ((Aim.touchId or 0) + 1) % 50
        Aim.holdId = 100 + Aim.touchId
        if pcall(function() vim:SendTouchEvent(Aim.holdId, 0, x, y) end) then
            Aim.holdKind = "touch"
        else
            pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
            Aim.holdKind = "vmouse"
        end
    elseif method == "Mouse click" then
        if S.aimTrigMove and mousemoveabs then pcall(mousemoveabs, x, y) end
        if mouse1press then
            pcall(mouse1press)
            Aim.holdKind = "mouse1"
        elseif Aim.VIM then
            pcall(function() Aim.VIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
            Aim.holdKind = "vmouse"
        end
    end
end
function Aim.release()
    if not Aim.holding then return end
    Aim.holding = false
    local k, x, y = Aim.holdKind, Aim.holdPos.X, Aim.holdPos.Y
    if k == "touch" then pcall(function() Aim.VIM:SendTouchEvent(Aim.holdId, 2, x, y) end)
    elseif k == "mouse1" then pcall(mouse1release)
    elseif k == "vmouse" then pcall(function() Aim.VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end) end
    Aim.holdKind = nil
end

function Aim.okPlayer(p) -- can the trigger shoot this player / bot?
    if p == lp then return false end
    local isPlr = p:IsA("Player")
    local ch = isPlr and p.Character or p
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not (hum and hum.Health > 0) then return false end
    if not isPlr and (not S.aimBots or Bots.ragdoll(p, tick())) then return false end
    if isPlr and S.aimTeam and p.Team and lp.Team and p.Team == lp.Team then return false end
    if Mm2.rules() and (not isPlr or deadOf[p.Name] or Mm2.role(p) ~= "Murderer") then return false end
    return true
end

function Aim.trigPart(ch) -- the body part the trigger taps
    if S.aimTrigPart == "Head" then return ch:FindFirstChild("Head") end
    if S.aimTrigPart == "Torso" then
        return ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("HumanoidRootPart")
    end
    return ch:FindFirstChild("HumanoidRootPart")
end

-- "Any visible part": a ray through the point; invisible hitboxes are skipped, so only what you can see counts
function Aim.cast(cam, x, y)
    local ray = cam:ViewportPointToRay(x, y)
    local ignore = { lp.Character }
    for _ = 1, 4 do
        rp.FilterDescendantsInstances = ignore
        local res = workspace:Raycast(ray.Origin, ray.Direction * S.aimDist, rp)
        if not res then return nil end
        if res.Instance.Transparency >= 0.9 then ignore[#ignore + 1] = res.Instance else return res end
    end
end
function Aim.entityAt(inst)
    local m = inst
    while m and m ~= workspace do
        local pl = Players:GetPlayerFromCharacter(m)
        if pl then return pl end
        if S.aimBots and botSet[m] then return m end
        m = m.Parent
    end
end
Aim.RING = { { 1, 0 }, { 0.7, 0.7 }, { 0, 1 }, { -0.7, 0.7 }, { -1, 0 }, { -0.7, -0.7 }, { 0, -1 }, { 0.7, -0.7 } }
function Aim.underAny(cam, ref)
    local l = S.aimTrigTol
    for i = 0, (l > 0) and 8 or 0 do -- the point itself, then a ring of points around it (leeway)
        local ox, oy = 0, 0
        if i > 0 then ox, oy = Aim.RING[i][1] * l, Aim.RING[i][2] * l end
        local res = Aim.cast(cam, ref.X + ox, ref.Y + oy)
        if res then
            local e = Aim.entityAt(res.Instance)
            if e and Aim.okPlayer(e) then
                local sp = cam:WorldToViewportPoint(res.Position)
                return e, sp.X, sp.Y
            end
        end
    end
end

-- Finds who is on the point (crosshair or cursor) and where to tap. The head / torso / root options use the part's
-- size on screen, so small avatars still count; your ping is added as a lead so a moving target isn't missed.
function Aim.under(cam, ref, vs)
    if S.aimTrigPart == "Any visible part" then return Aim.underAny(cam, ref) end
    local camPos = cam.CFrame.Position
    local tanHalf = math.tan(math.rad(cam.FieldOfView) / 2)
    local lead = Aim.lead()
    local best, bx, by, bd
    for _, pl in ipairs(Aim.entities()) do
        if Aim.okPlayer(pl) then
            local ch = pl:IsA("Player") and pl.Character or pl
            local part = Aim.trigPart(ch)
            if part then
                local pos = part.Position
                if lead > 0 then
                    local v = (ch:FindFirstChild("HumanoidRootPart") or part).AssemblyLinearVelocity
                    pos += Vector3.new(v.X, 0, v.Z) * lead
                end
                local dist = (pos - camPos).Magnitude
                if dist <= S.aimDist then
                    local sp = cam:WorldToViewportPoint(pos)
                    if sp.Z > 0 then
                        local px = (Vector2.new(sp.X, sp.Y) - ref).Magnitude
                        local pxPerStud = vs.Y / (2 * tanHalf * math.max(dist, 1))
                        local r = math.max(S.aimTrigTol, part.Size.Magnitude * pxPerStud * 0.5)
                        if px <= r and (not bd or px < bd) and (not S.aimWall or visibleFrom(camPos, ch, part)) then
                            best, bx, by, bd = pl, sp.X, sp.Y, px
                        end
                    end
                end
            end
        end
    end
    return best, bx, by
end

-- Crosshair Mode: fires when someone is in the crosshair.  Cursor Mode: when someone is under the cursor.
-- One shot when they appear; if they stay there long enough it keeps firing (spam tap or hold).
function Aim.trigTick(cam, vs, now)
    if not S.aimTrig or (Mm2.rules() and not Mm2.iAmShooter()) then
        Aim.release()
        Aim.inPlayer, Aim.inSince = nil, nil
        return
    end
    local ref = (S.aimTrigMode == "Cursor Mode" or followCursor()) and cursorPos() or vs / 2
    local pl, sx, sy = Aim.under(cam, ref, vs)
    if not pl then
        Aim.release()
        Aim.inPlayer, Aim.inSince, Aim.entryShot = nil, nil, false
        return
    end
    if Aim.inPlayer ~= pl then Aim.inPlayer, Aim.inSince, Aim.entryShot = pl, now, false end

    local ch = lp.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local tool = ch:FindFirstChildOfClass("Tool")
    local bp = lp:FindFirstChild("Backpack")
    if Mm2.rules() then -- MM2: the gun has to be in your hand
        if not tool then
            local gun = bp and bp:FindFirstChild("Gun")
            if gun and S.aimEquip then hum:EquipTool(gun) end
            return
        end
        if tool.Name ~= "Gun" then return end
    elseif not tool and S.aimEquip then -- other games: equip a tool if you have one (games without tools just fire)
        local t = bp and bp:FindFirstChildOfClass("Tool")
        if t then hum:EquipTool(t) return end
    end

    local method = Aim.method()
    local x, y = Aim.firePoint(vs, sx, sy)
    if (now - Aim.inSince) * 1000 < S.aimTrigHoldMs then
        if not Aim.entryShot and now - (Aim.lastShot or 0) >= S.aimTrigDelay / 1000 then
            Aim.entryShot, Aim.lastShot = true, now
            Aim.fire(method, x, y, tool)
        end
    elseif S.aimTrigRapid == "Hold" and method ~= "Tool Activate" then
        Aim.pressDown(x, y)
    elseif now - (Aim.lastSpam or 0) >= S.aimTrigSpamMs / 1000 then
        Aim.lastSpam, Aim.lastShot = now, now
        Aim.fire(method, x, y, tool)
    end
end

function Aim.step(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vs = cam.ViewportSize
    local center = followCursor() and cursorPos() or vs / 2
    Aim.fovR = Aim.fov()
    Aim.autoR = Aim.autoR or S.aimAutoMax * 0.6
    Aim.pingTick(dt)
    local locked = false

    if S.aim and not (Mm2.rules() and not Mm2.iAmShooter()) then
        local now = tick()
        local camPos = cam.CFrame.Position -- at this point the camera is still the player's own view
        local part, px, curScore
        if Aim.target then
            local dist, hum
            part, px, dist, hum = Aim.valid(Aim.target, cam, center, camPos, false)
            if part then curScore = Aim.scoreOf(px, dist, hum) else Aim.target = nil end
        end

        -- re-pick every frame, so turning the camera toward someone else changes the target
        local best, bestScore = Aim.pick(cam, center, camPos)
        local switchTo
        if not Aim.target then
            switchTo = best
        elseif best and best ~= Aim.target and Aim.better(bestScore, curScore) then
            if not Aim.pend or Aim.pend.p ~= best then Aim.pend = { p = best, t = now } end
            if now - Aim.pend.t >= Aim.delay() then switchTo = best end
        else
            Aim.pend = nil
        end
        if switchTo then
            Aim.target, Aim.pend = switchTo, nil
            part, px = Aim.valid(switchTo, cam, center, camPos, false)
        end

        if Aim.target and part then
            locked = true
            local pos = part.Position
            local lead = Aim.lead()
            if lead > 0 then
                if Aim.pTarget ~= Aim.target then Aim.pTarget, Aim.vel, Aim.lastPos = Aim.target, Vector3.zero, pos end
                if dt > 0 then
                    local raw = (pos - Aim.lastPos) / dt
                    if raw.Magnitude > 150 then raw = Vector3.zero end -- ignore teleports
                    Aim.vel = Aim.vel:Lerp(raw, 1 - math.exp(-dt * S.aimPredSmooth)) -- smoothing averages out zigzags
                end
                Aim.lastPos = pos
                pos += Vector3.new(Aim.vel.X, 0, Aim.vel.Z) * lead
            else
                Aim.pTarget = nil
            end
            -- strength 100 = hard lock, lower = a pull toward the target while you can still steer
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(camPos, pos), S.aimStrength / 100)
            Aim.autoR += ((px + 18) - Aim.autoR) * math.min(1, dt * 10)
        end
    else
        Aim.target, Aim.pend = nil, nil
    end
    if not locked then Aim.autoR += (S.aimAutoMax * 0.6 - Aim.autoR) * math.min(1, dt * 4) end
    Aim.trigTick(cam, vs, tick()) -- works with or without aim assist
    Aim.ui(center)
end

-- runs right after the default camera script so it isn't overwritten
RS:BindToRenderStep("ClaudeESP_Aim", Enum.RenderPriority.Camera.Value + 1, function(dt)
    pcall(Aim.step, dt)
end)

------------------------------------------------------------------ mini music player
local Mini = {}
do
    local g = Instance.new("ScreenGui")
    g.Name = "ClaudeMini"
    g.IgnoreGuiInset = true
    g.ResetOnSpawn = false
    g.DisplayOrder = 996
    g.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    Mini.gui = g

    local root = Instance.new("CanvasGroup") -- GroupTransparency fades everything at once
    root.Size = UDim2.fromOffset(230, 76)
    root.BorderSizePixel = 0
    root.Visible = false
    root.Parent = g
    Instance.new("UICorner", root).CornerRadius = UDim.new(0, 10)
    Mini.root = root
    Mini.scale = Instance.new("UIScale", root)

    local function label(x, y, w, h, size, font)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Position = UDim2.fromOffset(x, y)
        l.Size = UDim2.fromOffset(w, h)
        l.Font = font
        l.TextSize = size
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = root
        return l
    end
    Mini.title = label(10, 6, 210, 16, 13, Enum.Font.GothamBold)
    Mini.title.TextTruncate = Enum.TextTruncate.AtEnd
    Mini.time = label(10, 23, 210, 14, 11, Enum.Font.GothamMedium)

    Mini.barBg = Instance.new("Frame")
    Mini.barBg.Position = UDim2.fromOffset(10, 41)
    Mini.barBg.Size = UDim2.fromOffset(210, 4)
    Mini.barBg.BorderSizePixel = 0
    Mini.barBg.Parent = root
    Instance.new("UICorner", Mini.barBg).CornerRadius = UDim.new(1, 0)
    Mini.fill = Instance.new("Frame")
    Mini.fill.BorderSizePixel = 0
    Mini.fill.Size = UDim2.fromScale(0, 1)
    Mini.fill.Parent = Mini.barBg
    Instance.new("UICorner", Mini.fill).CornerRadius = UDim.new(1, 0)

    local function button(x, text)
        local b = Instance.new("TextButton")
        b.Position = UDim2.fromOffset(x, 50)
        b.Size = UDim2.fromOffset(40, 22)
        b.BackgroundTransparency = 1
        b.Text = text
        b.Font = Enum.Font.GothamBold
        b.TextSize = 15
        b.Parent = root
        return b
    end
    Mini.prev = button(45, "<<")
    Mini.play = button(95, ">")
    Mini.next = button(145, ">>")
    Mini.btns = { Mini.prev, Mini.play, Mini.next }
end

function Mini.fmt(t)
    t = math.max(0, math.floor(t))
    return string.format("%d:%02d", t // 60, t % 60)
end

function Mini.go(d)
    songIdx = (songIdx - 1 + d) % #songs + 1
    if songDD then pcall(function() songDD:Set(songs[songIdx].name, true) end) end
    if S.vibe then playSong() end
end

function Mini.setVibe(v) -- goes through the Clawd Settings toggle so the UI stays in sync
    if S.vibe == v then return end
    pcall(function() if Mini.vibeEl then Mini.vibeEl:Set(v) end end)
    if S.vibe ~= v then
        S.vibe = v
        if v then startVibe() playSong() else dancer = false sound:Stop() end
    end
end

function Mini.toggle()
    if not S.vibe then Mini.setVibe(true)
    elseif sound.IsPaused then sound:Resume()
    elseif sound.IsPlaying then sound:Pause()
    else playSong() end
end

conns[#conns + 1] = Mini.prev.MouseButton1Click:Connect(function() Mini.go(-1) end)
conns[#conns + 1] = Mini.next.MouseButton1Click:Connect(function() Mini.go(1) end)
conns[#conns + 1] = Mini.play.MouseButton1Click:Connect(Mini.toggle)

function Mini.tick()
    local root = Mini.root
    root.Visible = S.mp
    if not S.mp then return end
    local right = S.mpCorner == "Top right" or S.mpCorner == "Bottom right"
    local bottom = S.mpCorner == "Bottom right" or S.mpCorner == "Bottom left"
    local m = S.mpMargin
    root.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
    root.Position = UDim2.new(right and 1 or 0, right and -m or m, bottom and 1 or 0, bottom and -m or m)
    Mini.scale.Scale = S.mpScale / 100
    root.GroupTransparency = 1 - S.mpOp / 100
    root.BackgroundColor3 = S.mpBg
    Mini.title.TextColor3 = S.mpText
    Mini.time.TextColor3 = S.mpText
    Mini.barBg.BackgroundColor3 = S.mpBg:Lerp(S.mpText, 0.2)
    Mini.fill.BackgroundColor3 = S.mpAccent
    for _, b in ipairs(Mini.btns) do b.TextColor3 = S.mpAccent end

    local s = songs[songIdx]
    local name = s and s.name or "No song"
    if Mini.title.Text ~= name then Mini.title.Text = name end
    Mini.barBg.Visible = S.mpBar
    Mini.time.Visible = S.mpTime
    local len, pos = sound.TimeLength, sound.TimePosition
    Mini.fill.Size = UDim2.fromScale(len > 0 and math.clamp(pos / len, 0, 1) or 0, 1)
    local tt = Mini.fmt(pos) .. " / " .. Mini.fmt(len)
    if Mini.time.Text ~= tt then Mini.time.Text = tt end
    local pt = sound.IsPlaying and "||" or ">"
    if Mini.play.Text ~= pt then Mini.play.Text = pt end
end

------------------------------------------------------------------ main loop
local acc, mmAcc = 0, 0
conns[#conns + 1] = RS.RenderStepped:Connect(function(dt)
    local now = tick()
    if followCursor() then
        local m = cursorPos()
        xh.Position = UDim2.fromOffset(m.X, m.Y)
    end
    pcall(hitCheck)
    if hitState and X.brackets then
        local sc = 1
        if X.bracketAnim then
            sc = 1 + 0.5 * math.max(0, 1 - (now - lockT) / 0.15) + 0.05 * math.sin(now * 10)
        end
        pcall(layoutBrackets, sc)
    end
    pcall(behindTick, now)
    pcall(clawdTick, dt, now)
    pcall(fpsTick, dt)
    pcall(snowTick, dt, now)
    pcall(songWatch, now, dt)
    if S.bots or S.aimBots then
        Bots.acc = (Bots.acc or 0) + dt
        if Bots.acc > 0.25 then Bots.acc = 0 pcall(Bots.sample, now) end
    end
    pcall(Mini.tick)
    pcall(Props.tick, dt, now)
    mmAcc += dt
    if mmAcc > 1 then mmAcc = 0 mmRefresh() end
    acc += dt
    if acc >= S.refresh / 1000 then
        acc = 0
        pcall(espUpdate)
    end
end)
conns[#conns + 1] = Players.PlayerRemoving:Connect(destroyObj)

------------------------------------------------------------------ ui (Rayfield saves every element)
function Cfg.reg(kind, el, t, k, alphaKey)
    Cfg.elems[#Cfg.elems + 1] = { kind = kind, el = el, t = t, k = k, alphaKey = alphaKey }
end
local function toggle(tab, name, t, k, cb)
    Cfg.reg("toggle", tab:CreateToggle({ name = name, value = t[k],
        callback = function(v) t[k] = v if cb then cb() end end }), t, k)
end
local function slider(tab, name, t, k, lo, hi, suffix, cb)
    Cfg.reg("slider", tab:CreateSlider({ name = name, range = { lo, hi }, increment = 1, value = t[k],
        suffix = suffix, callback = function(v) t[k] = v if cb then cb() end end }), t, k)
end
local function color(tab, name, t, k, cb)
    Cfg.reg("color", tab:CreateColorPicker({ name = name, color = t[k],
        callback = function(c) t[k] = c if cb then cb() end end }), t, k)
end
local function dropdown(tab, name, opts, t, k, cb)
    Cfg.reg("dropdown", tab:CreateDropdown({ name = name, options = opts, value = t[k],
        callback = function(v) t[k] = v if cb then cb() end end }), t, k)
end
local function clawdChanged() ver += 1 end

-- after "Use config" in the Config tab: refresh everything that depends on settings
function Cfg.post()
    S.vibe = false
    dancer = false
    sound:Stop()
    sound.Volume = S.vol / 100
    ver += 1
    buildXH()
    if S.mmHL then mmWarned = false mmRefresh() mmApply(true) else mmClear() end
    if S.bots then scanBots() else clearBots() end
end
-- push the current settings into every Rayfield element
function Cfg.sync()
    for _, e in ipairs(Cfg.elems) do
        pcall(function()
            local v = e.t[e.k]
            if e.alphaKey then e.el:Set(v, e.t[e.alphaKey]) else e.el:Set(v) end
        end)
    end
end

Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()
window = Rayfield:CreateWindow({
    name = "Claude ESP",
    subtitle = Cfg.cur and ("Config: " .. Cfg.cur) or "New config",
    theme = "ember",
    sidebarLayout = true,
})

window:CreateSection({ name = "ESP" })

-- Boxes
local bx = window:CreateTab({ name = "Boxes" })
bx:CreateSection({ name = "Boxes" })
toggle(bx, "Boxes", S, "boxes")
dropdown(bx, "Style", { "Corners", "Full" }, S, "boxStyle")
dropdown(bx, "Box follows", { "HumanoidRootPart", "Torso" }, S, "boxAnchor")
color(bx, "Color", S, "boxColor")
toggle(bx, "Team color", S, "boxTeam")
slider(bx, "Opacity", S, "boxOp", 5, 100, "%")
slider(bx, "Thickness", S, "boxThick", 1, 6, "px")
slider(bx, "Width (% of height)", S, "boxWidth", 30, 100, "%")
toggle(bx, "Fill", S, "boxFill")
slider(bx, "Fill opacity", S, "boxFillOp", 5, 100, "%")
slider(bx, "Max distance", S, "boxMax", 50, 5000, " studs")
toggle(bx, "Wall check (hide players behind walls)", S, "boxWall")

-- Tracers
local tr = window:CreateTab({ name = "Tracers" })
tr:CreateSection({ name = "Tracers" })
toggle(tr, "Tracers", S, "tracers")
color(tr, "Color (Solid mode)", S, "tracerColor")
dropdown(tr, "Color mode", { "Solid", "Health", "Distance", "Team" }, S, "trMode")
dropdown(tr, "Aim at", { "Torso", "Head", "Feet" }, S, "trTarget")
dropdown(tr, "Origin", { "Bottom", "Center", "Mouse" }, S, "origin")
slider(tr, "Opacity", S, "trOpacity", 5, 100, "%")
slider(tr, "Thickness", S, "trThick", 1, 6, "px")
toggle(tr, "Fade with distance", S, "trFade")
toggle(tr, "Only targets on screen", S, "trOnScreen")
slider(tr, "Max distance", S, "trDist", 50, 5000, " studs")
slider(tr, "Max players (closest first)", S, "trMax", 1, 50, "")
toggle(tr, "Wall check (hide players behind walls)", S, "trWall")

-- Names
local nm = window:CreateTab({ name = "Names" })
nm:CreateSection({ name = "Names" })
toggle(nm, "Names", S, "names")
color(nm, "Color", S, "nameColor")
slider(nm, "Opacity", S, "nameOp", 5, 100, "%")
slider(nm, "Text size", S, "nameSize", 8, 24, "px")
dropdown(nm, "Position", { "Above box", "Below box" }, S, "namePos")
toggle(nm, "Use display names", S, "nameDisplay")
toggle(nm, "Show distance", S, "nameShowDist")
toggle(nm, "Text outline", S, "nameStroke")
slider(nm, "Max distance", S, "nameMax", 50, 5000, " studs")
nm:CreateSection({ name = "Teams" })
toggle(nm, "Show team name", S, "nameTeam")
toggle(nm, "Color names by team", S, "nameTeamColor")

-- Health
local hp = window:CreateTab({ name = "Health" })
hp:CreateSection({ name = "Health bar" })
toggle(hp, "Health", S, "health")
dropdown(hp, "Side", { "Left", "Right" }, S, "hpPos")
dropdown(hp, "Color mode", { "Gradient", "Solid" }, S, "hpMode")
color(hp, "Color (Solid mode)", S, "hpColor")
slider(hp, "Opacity", S, "hpOp", 5, 100, "%")
slider(hp, "Bar width", S, "hpWidth", 2, 8, "px")
toggle(hp, "Show health number", S, "hpNum")
slider(hp, "Max distance", S, "hpMax", 50, 5000, " studs")

-- Chams
local cm = window:CreateTab({ name = "Chams" })
cm:CreateSection({ name = "Chams" })
toggle(cm, "Chams", S, "chams")
color(cm, "Fill color", S, "chamsColor")
color(cm, "Outline color", S, "chamsOutline")
toggle(cm, "Team color", S, "chamsTeam")
slider(cm, "Fill opacity", S, "chamsFill", 0, 100, "%")
slider(cm, "Outline opacity", S, "chamsOutOp", 0, 100, "%")
toggle(cm, "See through walls", S, "chamsThru")
slider(cm, "Max distance", S, "chamsMax", 50, 5000, " studs")
toggle(cm, "Wall check (hide players behind walls)", S, "chamsWall")

-- Bots
local bt = window:CreateTab({ name = "Bots" })
bt:CreateSection({ name = "Bots (NPCs)" })
toggle(bt, "Detect bots", S, "bots", function()
    if S.bots then scanBots() else clearBots() end
end)
color(bt, "Bot color", S, "botColor")
slider(bt, "Max bots shown (closest first)", S, "botMax", 1, 50, "")
toggle(bt, "Tag names with [BOT]", S, "botTag")

-- MM2
local mm = window:CreateTab({ name = "MM2" })
mm:CreateSection({ name = "Murder Mystery 2 roles" })
toggle(mm, "Role colors (boxes, tracers, names, chams)", S, "mm2")
toggle(mm, "Role highlights (optimized, 1s poll)", S, "mmHL", function()
    if S.mmHL then
        mmWarned = false
        mmRefresh()
    else
        mmClear()
    end
end)
slider(mm, "Highlight opacity", S, "mmHLOp", 5, 100, "%", mmOpacity)
mm:CreateSection({ name = "Colors" })
color(mm, "Innocent", S, "mmInnocent", function() mmApply(true) end)
color(mm, "Murderer", S, "mmMurderer", function() mmApply(true) end)
color(mm, "Sheriff", S, "mmSheriff", function() mmApply(true) end)
color(mm, "Hero (when the sheriff is dead)", S, "mmHero", function() mmApply(true) end)
toggle(mm, "Hide dead players (ESP)", S, "mmHideDead")
mm:CreateSection({ name = "Dropped gun" })
toggle(mm, "Dropped gun ESP", S, "gunEsp", function() Mm2.gunRefresh() end)
toggle(mm, "Notify when the gun drops", S, "gunNotify")
color(mm, "Gun fill color", S, "gunFill", function() Mm2.gunStyle() end)
color(mm, "Gun outline color", S, "gunOutline", function() Mm2.gunStyle() end)
slider(mm, "Gun fill opacity", S, "gunFillOp", 0, 100, "%", function() Mm2.gunStyle() end)
slider(mm, "Gun outline opacity", S, "gunOutOp", 0, 100, "%", function() Mm2.gunStyle() end)
mm:CreateSection({ name = "Game detection" })
toggle(mm, "Force MM2 mode (private servers / copies)", S, "mmForce")

window:CreateSection({ name = "Crosshair" })

-- Crosshair
local ch = window:CreateTab({ name = "Crosshair" })
ch:CreateSection({ name = "Crosshair" })
toggle(ch, "Enabled", X, "on", buildXH)
dropdown(ch, "Mode", { "Center", "Follow cursor" }, X, "mode", buildXH)
Cfg.reg("color", ch:CreateColorPicker({ name = "Color", color = X.color,
    callback = function(c, a) X.color = c X.alpha = a or 1 buildXH() end }), X, "color", "alpha")
slider(ch, "Opacity", X, "opacity", 5, 100, "%", buildXH)
slider(ch, "Size", X, "size", 2, 40, "px", buildXH)
slider(ch, "Gap", X, "gap", 0, 30, "px", buildXH)
slider(ch, "Thickness", X, "thick", 1, 8, "px", buildXH)
toggle(ch, "Center dot", X, "dot", buildXH)
toggle(ch, "Outline", X, "outline", buildXH)
ch:CreateSection({ name = "Hit brackets (when you can hit someone)" })
toggle(ch, "Show brackets", X, "brackets", buildXH)
slider(ch, "Box size (center to corner)", X, "bracketBox", 6, 80, "px", buildXH)
slider(ch, "Arm length", X, "bracketLen", 2, 30, "px", buildXH)
slider(ch, "Thickness", X, "bracketThick", 1, 6, "px", buildXH)
slider(ch, "Opacity", X, "bracketOp", 5, 100, "%", buildXH)
toggle(ch, "Lock-on animation", X, "bracketAnim")
color(ch, "Hit color", X, "hitColor", buildXH)
toggle(ch, "Recolor crosshair on hit", X, "recolor", buildXH)

window:CreateSection({ name = "Aim" })

-- Aim Assist
do
    local at = window:CreateTab({ name = "Aim Assist" })
    at:CreateSection({ name = "Aim assist" })
    toggle(at, "Aim assist", S, "aim")
    dropdown(at, "Aim at", { "Head", "Torso", "HumanoidRootPart" }, S, "aimPart")
    dropdown(at, "Target priority", { "Closest to crosshair", "Closest distance", "Lowest health" }, S, "aimPriority")
    slider(at, "Strength (100 = hard lock)", S, "aimStrength", 1, 100, "%")
    slider(at, "Max distance", S, "aimDist", 20, 3000, " studs")
    toggle(at, "Wall Check (ignores players behind walls)", S, "aimWall")
    toggle(at, "Team Check (ignores teammates)", S, "aimTeam")
    toggle(at, "Aim at bots (NPCs)", S, "aimBots", function() if S.aimBots then scanBots() end end)
    toggle(at, "Ignore ragdolls / dead bodies (bots that stop moving)", S, "aimBotRag")
    slider(at, "Ragdoll if a bot hasn't moved for", S, "botStillSec", 1, 30, "s")
    toggle(at, "Prediction (leads moving targets)", S, "aimPred")
    slider(at, "Prediction time", S, "aimPredMs", 20, 400, "ms")
    slider(at, "Zigzag smoothing (low = aims at the middle)", S, "aimPredSmooth", 1, 15, "")
    toggle(at, "Ping compensation (leads by half your ping)", S, "aimPing")
    slider(at, "Ping compensation strength", S, "aimPingPct", 0, 150, "%")
    toggle(at, "Auto Trigger (shoots when locked on)", S, "aimTrig")
    dropdown(at, "Trigger mode", { "Crosshair Mode", "Cursor Mode" }, S, "aimTrigMode")
    dropdown(at, "Trigger taps their", { "Any visible part", "Head", "Torso", "HumanoidRootPart" }, S, "aimTrigPart")
    slider(at, "Trigger leeway (0 = exact)", S, "aimTrigTol", 0, 40, "px")
    slider(at, "Delay between single shots", S, "aimTrigDelay", 100, 3000, "ms")
    slider(at, "Keep firing if they stay inside for", S, "aimTrigHoldMs", 100, 2000, "ms")
    dropdown(at, "Keep-firing style", { "Spam tap", "Hold" }, S, "aimTrigRapid")
    slider(at, "Spam tap rate", S, "aimTrigSpamMs", 30, 500, "ms")
    toggle(at, "Auto equip gun", S, "aimEquip")
    dropdown(at, "Trigger input", { "Auto", "Touch", "Mouse click", "Tool Activate" }, S, "aimTrigMethod")
    dropdown(at, "Tap / click position", { "At the target", "Screen center", "Custom point" }, S, "aimTrigPoint")
    toggle(at, "Edit the tap point (shows a draggable TAP marker)", S, "aimTapEdit")
    at:CreateButton({ name = "Reset tap point", callback = function() S.aimTapX, S.aimTapY = 0.85, 0.6 end })
    toggle(at, "Click at the target (moves the cursor on PC)", S, "aimTrigMove")
    at:CreateButton({ name = "Test fire (taps the screen center)", callback = function()
        local vs = workspace.CurrentCamera.ViewportSize
        local ch = lp.Character
        local fx, fy = Aim.firePoint(vs, vs.X / 2, vs.Y / 2)
        Aim.fire(Aim.method(), fx, fy, ch and ch:FindFirstChildOfClass("Tool"))
        notify("Test fire", "Sent: " .. Aim.method())
    end })
    toggle(at, "MM2 rules (sheriff / hero lock the murderer only)", S, "aimMM2")
    at:CreateSection({ name = "FOV" })
    dropdown(at, "FOV mode", { "FOV Circle", "Auto detection" }, S, "aimFovMode")
    toggle(at, "Limit targets to the FOV", S, "aimFovOn")
    slider(at, "FOV Circle radius", S, "aimFov", 20, 600, "px")
    slider(at, "Auto detection range", S, "aimAutoMax", 100, 1500, "px")
    slider(at, "Switch sensitivity (low = harder to change target)", S, "aimSwitch", 1, 100, "%")
    toggle(at, "Show FOV circle", S, "aimFovShow")
    color(at, "Circle color", S, "aimFovColor")
    slider(at, "Circle opacity", S, "aimFovOp", 5, 100, "%")
    at:CreateSection({ name = "Floating aim button (mobile)" })
    toggle(at, "Show button", S, "aimBtn")
    toggle(at, "Lock button position (no accidental drags)", S, "aimBtnLock")
    slider(at, "Button size", S, "aimBtnSize", 36, 110, "px")
    slider(at, "Button opacity", S, "aimBtnOp", 20, 100, "%")
    color(at, "ON color", S, "aimOnColor")
    color(at, "OFF color", S, "aimOffColor")
    at:CreateButton({ name = "Reset button position", callback = function()
        S.aimBtnX, S.aimBtnY = 0.9, 0.55
    end })
    for _, e in ipairs(Cfg.elems) do
        if e.t == S and e.k == "aim" then Aim.el = e.el end
    end
end

window:CreateSection({ name = "Clawd" })

-- Clawd Settings
local ct = window:CreateTab({ name = "Clawd Settings" })
ct:CreateSection({ name = "Behavior" })
toggle(ct, "Show Clawd", S, "cShow")
toggle(ct, "Vibe mode (sits + plays music)", S, "vibe", function()
    if S.vibe then startVibe() playSong() else dancer = false sound:Stop() end
end, true)
toggle(ct, "Walk around", S, "walk")
toggle(ct, "Point at targets", S, "point")
toggle(ct, "Speech bubbles", S, "bubbles")
toggle(ct, "Idle bobbing", S, "bob")
ct:CreateSection({ name = "Grabbing" })
toggle(ct, "Pet on click", S, "pet")
toggle(ct, "Let me grab him (drag)", S, "grab")
slider(ct, "Gravity", S, "gravity", 500, 6000, "px/s²")
toggle(ct, "Bounce when he lands", S, "bounce")
ct:CreateSection({ name = "Personality" })
toggle(ct, "Greet me on load", S, "greet")
toggle(ct, "React when hurt", S, "react")
toggle(ct, "Blinking", S, "blink")
toggle(ct, "Sleep when idle", S, "sleep")
slider(ct, "Fall asleep after", S, "sleepAfter", 5, 300, "s")
toggle(ct, "Idle chatter", S, "chatter")
slider(ct, "Chatter every", S, "quipEvery", 5, 120, "s")
ct:CreateSection({ name = "Targeting" })
slider(ct, "Max hit distance", S, "hitDist", 50, 3000, " studs")
ct:CreateSection({ name = "Emotes" })
dropdown(ct, "Emote", Clawd.emoteNames, S, "emote")
ct:CreateButton({ name = "Play emote", callback = function() Clawd.play(S.emote) end })
toggle(ct, "Random emotes", S, "emoteAuto")
slider(ct, "Random emote every", S, "emoteEvery", 10, 180, "s")
ct:CreateSection({ name = "Props" })
toggle(ct, "Props", S, "props")
dropdown(ct, "Prop", Props.NAMES, S, "propPick")
ct:CreateButton({ name = "Spawn prop", callback = function()
    if not S.props then notify("Props", "Turn on Props first.") return end
    if not Props.spawn(S.propPick) then notify("Props", "Max props reached.") end
end })
ct:CreateButton({ name = "Spawn a random prop", callback = function()
    if not S.props then notify("Props", "Turn on Props first.") return end
    if not Props.spawn(Props.NAMES[math.random(#Props.NAMES)]) then notify("Props", "Max props reached.") end
end })
ct:CreateButton({ name = "Clear props", callback = function() Props.clear() end })
toggle(ct, "Clawd interacts with props", S, "propInteract")
slider(ct, "Interact every", S, "propEvery", 5, 90, "s")
slider(ct, "Max props", S, "propMax", 1, 20, "")
slider(ct, "Prop opacity", S, "propOp", 20, 100, "%", Props.setOpacity)
ct:CreateSection({ name = "Appearance" })
dropdown(ct, "Hat", HAT_NAMES, S, "hat", clawdChanged)
slider(ct, "Size", S, "cSize", 2, 10, "x", clawdChanged)
slider(ct, "Opacity", S, "cOpacity", 20, 100, "%", clawdChanged)
slider(ct, "Margin from edge", S, "margin", 0, 80, "px", clawdChanged)
color(ct, "Body color", S, "cColor", clawdChanged)
dropdown(ct, "Corner", { "Bottom right", "Bottom left" }, S, "corner", clawdChanged)

-- Clawd Music
local mt = window:CreateTab({ name = "Clawd Music" })
mt:CreateSection({ name = "Vibe playlist" })
songDD = mt:CreateDropdown({ name = "Song", options = songNames(), value = songs[songIdx].name,
    callback = function(v)
        for i, s in ipairs(songs) do
            if s.name == v then songIdx = i end
        end
        if S.vibe then playSong() end
    end })
mt:CreateButton({ name = "Previous song", callback = function()
    songIdx = (songIdx - 2) % #songs + 1
    songDD:Set(songs[songIdx].name, true)
    if S.vibe then playSong() end
end })
mt:CreateButton({ name = "Next song", callback = function()
    songIdx = songIdx % #songs + 1
    songDD:Set(songs[songIdx].name, true)
    if S.vibe then playSong() end
end })
slider(mt, "Volume", S, "vol", 0, 100, "%", function() sound.Volume = S.vol / 100 end)
toggle(mt, "Autoplay next song", M, "autoNext")
mt:CreateSection({ name = "Custom songs (always saved)" })
mt:CreateInput({ name = "Add song (id, or id|name)",
    placeholder = "9043887091|My song",
    callback = function(text)
        local id, name = tostring(text):match("^%s*(%d+)%s*|?%s*(.-)%s*$")
        if not id then
            if tostring(text) ~= "" then notify("Invalid song", "Type an asset id, or id|name.") end
            return
        end
        if name == "" then name = "Custom " .. #songs end
        name = uniqueName(name)
        songs[#songs + 1] = { name = name, id = "rbxassetid://" .. id, custom = true }
        songDD:Add(name)
        saveSongs()
        notify("Song added", name .. " was saved.")
    end })
mt:CreateButton({ name = "Remove selected song", callback = function()
    local s = songs[songIdx]
    if not s or not s.custom then
        notify("Can't remove", "Only songs you added by id can be removed.")
        return
    end
    table.remove(songs, songIdx)
    songIdx = math.clamp(songIdx - 1, 1, #songs)
    songDD:Refresh(songNames())
    songDD:Set(songs[songIdx].name, true)
    saveSongs()
    if S.vibe then playSong() end
end })
mt:CreateSection({ name = "Local files (workspace/ClaudeESP/Songs)" })
mt:CreateButton({ name = "Rescan songs folder", callback = function()
    local n = scanLocal()
    songDD:Refresh(songNames())
    songDD:Set(songs[songIdx].name, true)
    notify("Songs folder", n .. " new file(s) found.")
end })

mt:CreateSection({ name = "Mini player" })
toggle(mt, "Show mini player", S, "mp")
dropdown(mt, "Corner", { "Top right", "Top left", "Bottom right", "Bottom left" }, S, "mpCorner")
slider(mt, "Opacity", S, "mpOp", 20, 100, "%")
slider(mt, "Size", S, "mpScale", 60, 160, "%")
slider(mt, "Margin from edge", S, "mpMargin", 0, 80, "px")
toggle(mt, "Progress bar", S, "mpBar")
toggle(mt, "Time", S, "mpTime")
color(mt, "Background", S, "mpBg")
color(mt, "Accent (buttons + bar)", S, "mpAccent")
color(mt, "Text", S, "mpText")
for _, e in ipairs(Cfg.elems) do
    if e.t == S and e.k == "vibe" then Mini.vibeEl = e.el end
end

window:CreateSection({ name = "General" })

-- Config
do
    local cf = window:CreateTab({ name = "Config" })
    local sel = Cfg.cur or Cfg.BUILTIN
    local dd, defTg
    local syncing = false
    local function syncDef() -- keep the toggle in step with the selected config
        if not defTg then return end
        syncing = true
        pcall(function() defTg:Set(Cfg.getDefault() == sel) end)
        syncing = false
    end
    local function refresh(name)
        sel = name
        dd:Refresh(Cfg.options())
        dd:Set(name, true)
        syncDef()
    end

    cf:CreateSection({ name = "Config" })
    dd = cf:CreateDropdown({ name = "Config", options = Cfg.options(), value = sel,
        callback = function(v) sel = v syncDef() end })

    syncing = true
    defTg = cf:CreateToggle({ name = "Use as default config", value = (Cfg.getDefault() == sel),
        callback = function(v)
            if syncing then return end
            if v then
                if Cfg.setDefault(sel) then
                    notify("Default config", sel .. " will load automatically on startup.")
                else
                    notify("Default config", "Saving isn't supported by this executor.")
                end
            else
                Cfg.setDefault(nil)
                notify("Default config", "The config menu will show on startup.")
            end
        end })
    syncing = false

    cf:CreateButton({ name = "Use selected config", callback = function()
        local d = Cfg.read(sel)
        if not d then notify("Config", "Couldn't read " .. sel) return end
        Cfg.apply(d)
        Cfg.cur = sel
        Cfg.post()
        Cfg.sync()
        notify("Config loaded", sel)
    end })

    cf:CreateButton({ name = "Save over selected config", callback = function()
        if sel == Cfg.BUILTIN then
            notify("Config", "Built-in configs can't be overwritten. Use Save as new.")
        elseif Cfg.save(sel) then
            Cfg.cur = sel
            notify("Config saved", sel)
        else
            notify("Config", "Saving isn't supported by this executor.")
        end
    end })

    cf:CreateInput({ name = "Save as new config", placeholder = "config name", callback = function(text)
        if tostring(text) == "" then return end
        local n = Cfg.clean(text)
        if not n then notify("Config", "Pick a different name.") return end
        if Cfg.exists(n) then notify("Config", "That name is taken. Use Save to overwrite it.") return end
        if Cfg.save(n) then
            Cfg.cur = n
            refresh(n)
            notify("Config saved", n)
        else
            notify("Config", "Saving isn't supported by this executor.")
        end
    end })

    cf:CreateInput({ name = "Rename selected config", placeholder = "new name", callback = function(text)
        if tostring(text) == "" then return end
        local good, res = Cfg.rename(sel, text)
        if good then refresh(res) notify("Renamed", res) else notify("Config", res) end
    end })

    cf:CreateButton({ name = "Duplicate selected config", callback = function()
        local good, res = Cfg.duplicate(sel)
        if good then refresh(res) notify("Duplicated", res) else notify("Config", res) end
    end })

    cf:CreateButton({ name = "Delete selected config", callback = function()
        local good, res = Cfg.delete(sel)
        if good then
            notify("Deleted", sel)
            refresh(Cfg.BUILTIN)
        else
            notify("Config", res)
        end
    end })

    cf:CreateButton({ name = "Reset to defaults", callback = function()
        Cfg.reset()
        Cfg.cur = nil
        Cfg.post()
        Cfg.sync()
        notify("Config", "Back to default settings.")
    end })
end

-- Settings
local st = window:CreateTab({ name = "Settings" })
st:CreateSection({ name = "Less clutter" })
slider(st, "Master ESP opacity", S, "masterOp", 5, 100, "%")
slider(st, "Max players shown (closest first)", S, "espMax", 1, 50, "")
slider(st, "ESP refresh rate (0 = every frame)", S, "refresh", 0, 500, "ms")
st:CreateSection({ name = "FPS counter" })
toggle(st, "Show FPS", S, "fps")
toggle(st, "Show ping next to the FPS", S, "fpsPing")
dropdown(st, "Corner", { "Bottom right", "Bottom left", "Top right", "Top left" }, S, "fpsCorner")
color(st, "Color", S, "fpsColor")
slider(st, "Text size", S, "fpsSize", 8, 24, "px")
slider(st, "Opacity", S, "fpsOp", 10, 100, "%")
st:CreateSection({ name = "Behind alert" })
toggle(st, "Notify when someone is behind you", S, "alert")
slider(st, "Alert distance", S, "alertDist", 5, 200, " studs")
slider(st, "Notification length", S, "alertDuration", 1, 10, "s")
slider(st, "Repeat while behind (0 = once)", S, "alertRepeat", 0, 30, "s")
slider(st, "Clawd stays alarmed for", S, "alertHold", 0, 10, "s")
st:CreateSection({ name = "Christmas" })
toggle(st, "Pixel snow", S, "snow")
toggle(st, "Snow twinkle", S, "snowTwinkle")
toggle(st, "Santa Clawd (Santa hat + greeting)", S, "santa")
slider(st, "Snow amount", S, "snowAmount", 10, 200, "")
slider(st, "Fall speed", S, "snowSpeed", 10, 200, "px/s")
slider(st, "Pixel size", S, "snowSize", 1, 8, "px")
slider(st, "Wind sway", S, "snowWind", 0, 80, "px")
slider(st, "Snow opacity", S, "snowOp", 10, 100, "%")
color(st, "Snow color", S, "snowColor")
st:CreateSection({ name = "Script" })
st:CreateButton({ name = "Unload Claude ESP", callback = function()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for p in pairs(objs) do destroyObj(p) end
    mmClear()
    sound:Destroy()
    snowGui:Destroy()
    pcall(Aim.release)
    Aim.gui:Destroy()
    Mini.gui:Destroy()
    Props.gui:Destroy()
    Props.front:Destroy()
    pcall(function() RS:UnbindFromRenderStep("ClaudeESP_Aim") end)
    gui:Destroy()
    window:Unload()
end })

if Cfg.auto and Cfg.cur then
    notify("Default config loaded", Cfg.cur .. ". Turn off 'Use as default config' in the Config tab to see the menu again.")
end
