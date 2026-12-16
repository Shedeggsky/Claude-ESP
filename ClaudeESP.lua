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
    masterOp = 100, espMax = 15, showSelf = true, wallRate = 100,
    -- skeleton
    skeleton = false, skColor = Color3.new(1, 1, 1), skThick = 1, skOp = 80, skMax = 300, skWall = false,
    -- friend highlights, performance mode, drawing backend, floating buttons, keybinds
    friendHL = false, friendColor = Color3.fromRGB(80, 170, 255), friendTag = true, friendOver = true, friendNames = "",
    perfMode = false, perfGfx = true, useDrawing = false,
    fbSize = 54, fbOp = 80, fbLock = false, fbHide = false,
    binds = {},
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
    aimMode = "Toggle", aimHoldInput = "Aim button", exTeams = {},
    ignoreFriends = false, hideFriendsEsp = false, ignoreNames = "",
    arrows = false, arrowMax = 5, arrowDist = 400, arrowSize = 26, arrowRing = 60, arrowOp = 85,
    arrowColor = Color3.fromRGB(255, 90, 90),
    nameTool = false, autoPerf = false, perfFps = 30, duck = false, duckPct = 30,
    lagReact = true, reminder = false, reminderMin = 30, updateCheck = true,
    aimBtnLock = false, aimSwitch = 40, aimFovMode = "FOV Circle", aimAutoMax = 600,
    aimTrig = false, aimTrigTol = 6, aimTrigDelay = 120, aimEquip = true, aimMM2 = true,
    aimTrigMode = "Crosshair Mode", aimTrigPart = "Any visible part", aimTrigPoint = "At the target",
    aimTapX = 0.85, aimTapY = 0.6, aimTapEdit = false, aimTrigHoldMs = 300, aimTrigRapid = "Spam tap", aimTrigSpamMs = 90,
    -- mm2 gun + detection
    mmForce = false, gunEsp = false, gunNotify = false,
    gunFill = Color3.fromRGB(243, 255, 19), gunOutline = Color3.fromRGB(0, 255, 0), gunFillOp = 50, gunOutOp = 100,
    gunLabel = true, gunArrow = true,
    -- clawd emotes + props
    emote = "Wave", emoteAuto = false, emoteEvery = 45,
    props = false, propPick = "Box", propInteract = true, propEvery = 20, propMax = 8, propOp = 100,
    -- mini player
    mp = false, mpCorner = "Top right", mpOp = 85, mpScale = 100, mpMargin = 12, mpBar = true, mpTime = true,
    mpBg = Color3.fromRGB(30, 30, 36), mpAccent = ORANGE, mpText = Color3.new(1, 1, 1),
    mpRound = 10, mpBorder = false, mpBorderColor = ORANGE, mpShowTitle = true, mpTitleSize = 13,
    mpShowButtons = true, mpBarH = 4, mpSeek = true, mpVolBar = false, mpHide = false,
    mpFree = false, mpX = 0.7, mpY = 0.08,
    -- visualizer
    visOn = true, visPlace = "Mini player", visStyle = "Bars", visBars = 24, visH = 36, visGap = 2,
    visColor = "Accent", visSens = 100, visSmooth = 60, visOp = 100,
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
local M = { autoNext = true, shuffle = false, repeatOne = false }

local MOBILE = UIS.TouchEnabled and not UIS.MouseEnabled
local Net = { ping = 0 } -- your ping in ms, measured twice a second
local Perf = { on = false, auto = false, low = 0, t = 0, f = 0, uiAcc = 0 } -- performance mode (manual + auto)

-- everything that can be switched with a keybind or a floating button
Perf.feats = {
    { id = "boxes", name = "Boxes", short = "BOX", t = S, k = "boxes" },
    { id = "tracers", name = "Tracers", short = "TRC", t = S, k = "tracers" },
    { id = "names", name = "Names", short = "NAME", t = S, k = "names" },
    { id = "health", name = "Health bars", short = "HP", t = S, k = "health" },
    { id = "chams", name = "Chams", short = "CHM", t = S, k = "chams" },
    { id = "skeleton", name = "Skeleton", short = "SKEL", t = S, k = "skeleton" },
    { id = "arrows", name = "Off-screen arrows", short = "ARW", t = S, k = "arrows" },
    { id = "bots", name = "Bots (NPCs)", short = "BOT", t = S, k = "bots" },
    { id = "mm2", name = "MM2 role colors", short = "MM2", t = S, k = "mm2" },
    { id = "cross", name = "Crosshair", short = "XH", t = X, k = "on" },
    { id = "friend", name = "Friend highlights", short = "FRND", t = S, k = "friendHL" },
    { id = "perf", name = "Performance mode", short = "PERF", t = S, k = "perfMode" },
    { id = "aim", name = "Aim assist", short = "AIM", t = S, k = "aim", nofb = true },
    { id = "self", name = "Show myself", short = "ME", t = S, k = "showSelf", nofb = true },
    { id = "fps", name = "FPS counter", short = "FPS", t = S, k = "fps", nofb = true },
    { id = "mp", name = "Mini player", short = "MP", t = S, k = "mp", nofb = true },
    { id = "clawd", name = "Clawd", short = "CLW", t = S, k = "cShow", nofb = true },
    { id = "snow", name = "Snow", short = "SNOW", t = S, k = "snow", nofb = true },
    { id = "alert", name = "Behind alert", short = "ALRT", t = S, k = "alert", nofb = true },
    { id = "draw", name = "Drawing library ESP", short = "DRAW", t = S, k = "useDrawing", nofb = true },
}
do
    local n = 0
    for _, f in ipairs(Perf.feats) do
        if not f.nofb then -- every floating button remembers if it is on and where it sits
            S["fb_" .. f.id] = false
            S["fbx_" .. f.id] = 0.93
            S["fby_" .. f.id] = 0.14 + 0.065 * n
            n += 1
        end
    end
end
local Cursor = { pos = nil } -- phones have no mouse: the cursor is wherever you last touched the game
local function cursorPos()
    if MOBILE then return Cursor.pos or workspace.CurrentCamera.ViewportSize / 2 end
    return UIS:GetMouseLocation()
end
local function followCursor() return X.mode == "Follow cursor" end

-- friends and the ignore list: the aim assist and trigger never target them (ESP can hide friends too)
local Social = { friends = {}, names = {}, hl = {} }
function Social.refreshNames() -- "name1, name2" -> lookup table
    Social.names = {}
    for n in tostring(S.ignoreNames):gmatch("[^,%s]+") do Social.names[n:lower()] = true end
    Social.refreshHL()
end
function Social.refreshHL() -- custom highlight list: "Bob=FF0000, Alice, Sam=00AAFF" (a name alone uses the friend color)
    Social.hl = {}
    for tok in tostring(S.friendNames):gmatch("[^,]+") do
        local n, hex = tok:match("^%s*([^=%s]+)%s*=%s*#?(%x%x%x%x%x%x)%s*$")
        if not n then n = tok:match("^%s*([^=%s]+)%s*$") end
        if n then
            Social.hl[n:lower()] = hex and Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16),
                tonumber(hex:sub(5, 6), 16)) or true
        end
    end
end
function Social.hlColor(p) -- the friend / custom highlight color for a player, or nil
    if not S.friendHL or not p then return nil end
    local c = Social.hl[p.Name:lower()] or Social.hl[p.DisplayName:lower()]
    if c then return c == true and S.friendColor or c end
    if Social.isFriend(p) then return S.friendColor end
    return nil
end
function Social.isFriend(p) -- the lookup waits on Roblox, so it runs in the background and is remembered
    if Social.friends[p] == nil then
        Social.friends[p] = false
        task.spawn(function()
            local ok, res = pcall(function() return lp:IsFriendsWith(p.UserId) end)
            Social.friends[p] = ok and res == true
        end)
    end
    return Social.friends[p]
end
function Social.noAim(p)
    if not p:IsA("Player") then return false end
    if S.ignoreFriends and Social.isFriend(p) then return true end
    return Social.names[p.Name:lower()] or Social.names[p.DisplayName:lower()] or false
end
function Social.noEsp(p)
    return S.hideFriendsEsp and p:IsA("Player") and Social.isFriend(p)
end

------------------------------------------------------------------ configs (chosen on startup with Orion)
local Cfg = { cur = nil, BUILTIN = "MM2 (built-in)", DIR = "ClaudeESP/Configs", elems = {} }
Cfg.PERF = "Performance (built-in)"
Cfg.PERFD = { S = { -- lean ESP for low-end phones: boxes + faint tracers, far view, heavy extras off
    perfMode = true, perfGfx = true, refresh = 33, wallRate = 300, espMax = 10, showSelf = false,
    boxes = true, boxStyle = "Corners", boxFill = false, boxWall = false, boxMax = 10000,
    tracers = true, trOpacity = 25, trThick = 1, trMax = 3, trDist = 10000, trFade = true,
    names = false, nameMax = 10000, health = false, hpMax = 10000, chams = false, chamsMax = 10000,
    skeleton = false, arrows = false, bots = false, mm2 = false, mmHL = false, gunEsp = false, gunNotify = false,
    snow = false, santa = false, mp = false, props = false, bubbles = false, chatter = false, walk = false,
    friendHL = false, aim = false, aimStrength = 35, fps = true, useDrawing = false,
}, X = {}, M = {} }
function Cfg.isBuiltin(n) return n == Cfg.BUILTIN or n == Cfg.PERF end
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
    S.exTeams = {} -- a fresh table each time (the default one has to stay empty)
    S.binds = {}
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

-- "Use this config for this game": each game remembers its own config (loaded before the default)
Cfg.PROFILE_FILE = "ClaudeESP/profiles.json"
function Cfg.profiles()
    local ok, d = pcall(function()
        if isfile and isfile(Cfg.PROFILE_FILE) then return HttpService:JSONDecode(readfile(Cfg.PROFILE_FILE)) end
    end)
    return (ok and type(d) == "table") and d or {}
end
function Cfg.getProfile() return Cfg.profiles()[tostring(game.GameId)] end
function Cfg.setProfile(name) -- nil clears this game's profile
    if not writefile then return false end
    local d = Cfg.profiles()
    d[tostring(game.GameId)] = name
    return (pcall(function() writefile(Cfg.PROFILE_FILE, HttpService:JSONEncode(d)) end))
end
function Cfg.fixProfiles(old, new) -- a config was renamed (new) or deleted (nil)
    local d, changed = Cfg.profiles(), false
    for k, v in pairs(d) do
        if v == old then d[k] = new changed = true end
    end
    if changed and writefile then pcall(function() writefile(Cfg.PROFILE_FILE, HttpService:JSONEncode(d)) end) end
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
    local o = { Cfg.BUILTIN, Cfg.PERF }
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
    if name == Cfg.PERF then return Cfg.PERFD end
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
    if n == "" or n:lower() == Cfg.BUILTIN:lower() or n:lower() == Cfg.PERF:lower() then return nil end
    return n:sub(1, 32)
end
function Cfg.rename(old, new)
    if Cfg.isBuiltin(old) then return false, "The built-in config can't be renamed." end
    local n = Cfg.clean(new)
    if not n then return false, "Pick a different name." end
    if Cfg.exists(n) then return false, "That name is taken." end
    local d = Cfg.read(old)
    if not (d and delfile and Cfg.write(n, d)) then return false, "Rename isn't supported here." end
    pcall(delfile, Cfg.path(old))
    if Cfg.cur == old then Cfg.cur = n end
    if Cfg.getDefault() == old then Cfg.setDefault(n) end
    Cfg.fixProfiles(old, n)
    return true, n
end
function Cfg.delete(name)
    if Cfg.isBuiltin(name) then return false, "The built-in config can't be deleted." end
    if not (delfile and Cfg.exists(name)) then return false, "Delete isn't supported here." end
    pcall(delfile, Cfg.path(name))
    if Cfg.cur == name then Cfg.cur = nil end
    if Cfg.getDefault() == name then Cfg.setDefault(nil) end
    Cfg.fixProfiles(name, nil)
    return true
end
function Cfg.duplicate(name)
    local d = Cfg.read(name)
    if not d then return false, "Couldn't read that config." end
    local base = (name == Cfg.BUILTIN) and "MM2 copy" or (name == Cfg.PERF and "Performance copy" or (name .. " copy"))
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
    local prof = Cfg.getProfile() -- this game's own config comes first, then the default
    local def = (prof and Cfg.read(prof)) and prof or Cfg.getDefault()
    Cfg.byProfile = prof ~= nil and def == prof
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
    if M.repeatOne then -- same song again
    elseif M.shuffle and #songs > 1 then
        local n = songIdx
        while n == songIdx do n = math.random(#songs) end
        songIdx = n
    else
        songIdx = songIdx % #songs + 1
    end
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
    local r = Perf.r
    if not r then r = {} Perf.r = r end
    if curKey ~= "" and state == r[1] and frame == r[2] and flip == r[3] and eyes == r[4] and hat == r[5] and ver == r[6] then return end
    r[1], r[2], r[3], r[4], r[5], r[6] = state, frame, flip, eyes, hat, ver
    curKey = "x"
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

    Clawd.remAt = Clawd.remAt or now
    if S.lagReact and Net.ping > 300 and now - (Clawd.lagAt or 0) > 25 then
        Clawd.lagAt = now
        quipText, quipUntil = "Laggy... " .. math.floor(Net.ping) .. " ms", now + 4
    end
    if S.reminder and now - Clawd.remAt >= S.reminderMin * 60 then
        Clawd.remAt = now
        quipText, quipUntil = "Take a break and drink some water!", now + 6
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
    local amt = Perf.on and math.max(5, S.snowAmount // 3) or S.snowAmount
    for i = #flakes + 1, amt do -- grow the pool when the slider goes up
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
        if i > amt then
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

-- Dropped gun. In MM2 the "GunDrop" sits inside the current map model, not directly in workspace,
-- so it's found with DescendantAdded / the map model (and re-checked once a second, in case an event is missed).
function Mm2.getMap()
    for _, c in ipairs(workspace:GetChildren()) do
        if c:IsA("Model") and (c:FindFirstChild("CoinContainer") or c:FindFirstChild("Spawns")) then return c end
    end
end
function Mm2.findGun()
    local map = Mm2.getMap()
    return (map and map:FindFirstChild("GunDrop")) or workspace:FindFirstChild("GunDrop")
end
function Mm2.gunPos(o)
    return o:IsA("Model") and o:GetPivot().Position or o.Position
end

Mm2.arrow = Instance.new("TextLabel") -- points to the gun when it's off screen
Mm2.arrow.BackgroundTransparency = 1
Mm2.arrow.AnchorPoint = Vector2.new(0.5, 0.5)
Mm2.arrow.Size = UDim2.fromOffset(40, 40)
Mm2.arrow.Font = Enum.Font.GothamBlack
Mm2.arrow.TextSize = 32
Mm2.arrow.Text = "▲"
Mm2.arrow.TextStrokeTransparency = 0.4
Mm2.arrow.Visible = false
Mm2.arrow.Parent = gui

function Mm2.gunOff()
    local g = Mm2.gun
    if g.hl then g.hl:Destroy() end
    if g.bb then g.bb:Destroy() end
    g.hl, g.bb, g.obj = nil, nil, nil
    Mm2.arrow.Visible = false
end
function Mm2.gunStyle()
    local g = Mm2.gun
    if g.hl then
        g.hl.FillColor = S.gunFill
        g.hl.OutlineColor = S.gunOutline
        g.hl.FillTransparency = 1 - S.gunFillOp / 100
        g.hl.OutlineTransparency = 1 - S.gunOutOp / 100
    end
    if g.bb then
        g.bb.Enabled = S.gunLabel
        g.bb.Label.TextColor3 = S.gunFill
    end
    Mm2.arrow.TextColor3 = S.gunFill
end
function Mm2.gunBuild(obj) -- highlight + label on the gun
    local g = Mm2.gun
    if not g.hl then
        local hl = Instance.new("Highlight")
        hl.Name = "MM2MDG"
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = obj
        hl.Parent = obj
        g.hl = hl
    end
    if not g.bb then
        local bb = Instance.new("BillboardGui")
        bb.Name = "MM2MDGL"
        bb.Size = UDim2.fromOffset(150, 24)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = obj
        bb.Parent = obj
        local l = Instance.new("TextLabel")
        l.Name = "Label"
        l.BackgroundTransparency = 1
        l.Size = UDim2.fromScale(1, 1)
        l.Font = Enum.Font.GothamBold
        l.TextSize = 15
        l.Text = "Dropped gun!"
        l.TextStrokeTransparency = 0.3
        l.Parent = bb
        g.bb = bb
    end
    Mm2.gunStyle()
end
function Mm2.gunOn(obj, fresh)
    if not Mm2.inGame() then return end
    local g = Mm2.gun
    local isNew = g.obj ~= obj
    if isNew then Mm2.gunOff() end
    g.obj = obj
    if S.gunEsp then Mm2.gunBuild(obj) end
    if fresh and isNew and S.gunNotify then notify("Gun dropped!", "The sheriff is down. Grab the gun!") end
end
function Mm2.gunRefresh() -- after the ESP toggle changes
    local g = Mm2.gun
    if S.gunEsp then
        local obj = g.obj or Mm2.findGun()
        if obj then Mm2.gunOn(obj, false) end
    else
        if g.hl then g.hl:Destroy() end
        if g.bb then g.bb:Destroy() end
        g.hl, g.bb = nil, nil
    end
end
conns[#conns + 1] = workspace.DescendantAdded:Connect(function(c)
    if c.Name == "GunDrop" and Mm2.inGame() then Mm2.gunOn(c, true) end
end)
conns[#conns + 1] = workspace.DescendantRemoving:Connect(function(c)
    if c == Mm2.gun.obj then Mm2.gunOff() end
end)
do
    local g0 = Mm2.findGun() -- already on the ground when the script starts
    if g0 and Mm2.inGame() then Mm2.gunOn(g0, false) end
end

function Mm2.gunTick(dt)
    local g = Mm2.gun
    g.poll = (g.poll or 0) + dt
    if g.poll > 1 then -- once a second: catch a gun we missed
        g.poll = 0
        if Mm2.inGame() and (S.gunEsp or S.gunNotify) then
            if g.obj and not g.obj:IsDescendantOf(workspace) then Mm2.gunOff() end
            if not g.obj then
                local o = Mm2.findGun()
                if o then Mm2.gunOn(o, true) end
            end
        end
    end
    local arrow = Mm2.arrow
    if not (S.gunEsp and S.gunArrow and g.obj and g.obj.Parent and Mm2.inGame()) then
        arrow.Visible = false
        return
    end
    local cam = workspace.CurrentCamera
    local vs = cam.ViewportSize
    local sp = cam:WorldToViewportPoint(Mm2.gunPos(g.obj))
    if sp.Z > 0 and sp.X >= 0 and sp.X <= vs.X and sp.Y >= 0 and sp.Y <= vs.Y then
        arrow.Visible = false -- you can already see it
        return
    end
    local c = vs / 2
    local d = Vector2.new(sp.X, sp.Y) - c
    if sp.Z < 0 then d = -d end
    if d.Magnitude < 1 then d = Vector2.new(0, -1) end
    local dir = d.Unit
    local r = math.min(vs.X, vs.Y) / 2 - 50
    arrow.Position = UDim2.fromOffset(c.X + dir.X * r, c.Y + dir.Y * r)
    arrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90 -- the ▲ points up by default
    arrow.TextColor3 = S.gunFill
    arrow.Visible = true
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

------------------------------------------------------------------ drawing backend (Settings > "Use the Drawing library")
-- Frames, labels and lines are swapped for Drawing objects that understand the same property names, so the ESP code
-- below does not care which one it is talking to.
do
    local D = {}
    Perf.D = D
    local V2 = Vector2.new
    function D.ok()
        if D.supported == nil then
            D.supported = pcall(function()
                local d = Drawing.new("Square")
                d.Visible = false
                if d.Remove then d:Remove() else d:Destroy() end
            end)
        end
        return D.supported
    end
    function D.use() return (S.useDrawing and D.ok()) and true or false end

    local function rm(d) pcall(function() if d.Remove then d:Remove() else d:Destroy() end end) end
    local function kill(s)
        if s.d then rm(s.d) end
        if s.o then rm(s.o) end
        if s.child then kill(s.child) end
    end
    local function show(s)
        local p = s.parent
        local eff = s.vis and (not p or p.vis)
        if s.d then s.d.Visible = eff and true or false end
        if s.o then s.o.Visible = (eff and s.so) and true or false end
        if s.child then show(s.child) end
    end
    local layout
    function layout(s)
        local k, d = s.kind, s.d
        if k == "ln" then
            local r = math.rad(s.rot)
            local h = V2(math.cos(r), math.sin(r)) * (s.size.X / 2)
            d.From = s.pos - h
            d.To = s.pos + h
            d.Thickness = s.size.Y
        elseif k == "txt" then
            local b = s.bounds
            d.Position = V2(s.pos.X - b.X * s.anchor.X, s.pos.Y - b.Y * s.anchor.Y)
        else
            local p, sz, pos = s.parent
            if p then -- the health fill: sits at the bottom of its background, height = a fraction of it
                sz = V2(p.size.X * s.sc.X + s.off.X, p.size.Y * s.sc.Y + s.off.Y)
                pos = V2(p.tl.X, p.tl.Y + p.size.Y - sz.Y)
            else
                sz = s.size
                pos = V2(s.pos.X - sz.X * s.anchor.X, s.pos.Y - sz.Y * s.anchor.Y)
            end
            s.tl = pos
            d.Position = pos
            d.Size = sz
            if s.o then s.o.Position = pos s.o.Size = sz end
            if s.child then layout(s.child) end
        end
    end
    local function measure(s)
        local b
        pcall(function() b = s.d.TextBounds end)
        if not b or b.X <= 0 then b = V2(#s.text * s.fs * 0.55, s.fs) end
        s.bounds = b
    end
    local function set(s, k, v)
        local d = s.d
        if k == "Visible" then s.vis = v show(s)
        elseif k == "Position" then s.pos = V2(v.X.Offset, v.Y.Offset) layout(s)
        elseif k == "Size" then
            if s.parent then s.sc, s.off = V2(v.X.Scale, v.Y.Scale), V2(v.X.Offset, v.Y.Offset)
            else s.size = V2(v.X.Offset, v.Y.Offset) end
            layout(s)
        elseif k == "AnchorPoint" then s.anchor = v layout(s)
        elseif k == "Rotation" then s.rot = v layout(s)
        elseif k == "BackgroundColor3" or k == "TextColor3" then d.Color = v
        elseif k == "BackgroundTransparency" or k == "TextTransparency" then d.Transparency = 1 - v
        elseif k == "TextStrokeTransparency" then d.Outline = v < 0.99
        elseif k == "Text" then s.text = v d.Text = v measure(s) layout(s)
        elseif k == "TextSize" then s.fs = v d.Size = v measure(s) layout(s)
        end
    end
    local function setStroke(s, k, v) -- the box outline (a UIStroke on the normal box)
        local o = s.owner
        if k == "Enabled" then o.so = v show(o)
        elseif k == "Color" then o.o.Color = v
        elseif k == "Thickness" then o.o.Thickness = v
        elseif k == "Transparency" then o.o.Transparency = 1 - v end
    end
    D.mt = {
        __index = function(t, k)
            if k == "Destroy" then return function(self) kill(self.s) end end
        end,
        __newindex = function(t, k, v)
            local s = t.s
            if s.kind == "stroke" then setStroke(s, k, v) else set(s, k, v) end
        end,
    }
    function D.new(kind, anchor, parent)
        local s = { kind = kind, pos = V2(0, 0), size = V2(0, 0), anchor = anchor or V2(0, 0), rot = 0, vis = parent ~= nil,
            so = false, text = "", fs = 12, bounds = V2(0, 0), sc = V2(0, 0), off = V2(0, 0), tl = V2(0, 0) }
        if kind == "stroke" then
            s.owner = parent.s
            return setmetatable({ s = s }, D.mt)
        end
        s.d = Drawing.new(kind == "txt" and "Text" or (kind == "ln" and "Line" or "Square"))
        s.d.Visible = false
        if kind == "sq" or kind == "box" then s.d.Filled = true end
        if kind == "box" then
            s.o = Drawing.new("Square")
            s.o.Filled = false
            s.o.Visible = false
        end
        if kind == "txt" then pcall(function() s.d.Font = 2 s.d.Center = false end) end
        if parent then s.parent = parent.s parent.s.child = s end
        return setmetatable({ s = s }, D.mt)
    end
    function D.mk()
        local o = { draw = true, sk = {} }
        o.box = D.new("box", V2(0.5, 0))
        o.stroke = D.new("stroke", nil, o.box)
        o.cor = {}
        for i = 1, 8 do o.cor[i] = D.new("sq") end
        o.name = D.new("txt")
        o.hbg = D.new("sq")
        o.hbg.BackgroundColor3 = Color3.new(0, 0, 0)
        o.hfill = D.new("sq", nil, o.hbg)
        o.hp = D.new("txt")
        o.hp.TextColor3 = Color3.new(1, 1, 1)
        o.hp.TextSize = 11
        o.line = D.new("ln")
        o.hl = Instance.new("Highlight") -- chams are always a Highlight
        o.hl.Parent = gui
        return o
    end
end

-- one skeleton line (a Frame, or a Drawing line when that backend is on)
function Perf.newLine(o)
    local l
    if o.draw then
        l = Perf.D.new("ln")
    else
        l = Instance.new("Frame")
        l.AnchorPoint = Vector2.new(0.5, 0.5)
        l.BorderSizePixel = 0
        l.Visible = false
        l.Parent = gui
    end
    o.sk[#o.sk + 1] = l
    return l
end
-- a line from screen point a to b (works for Frames and Drawing lines)
function Perf.seg(l, a, b, col, op, thick)
    local P, floor = Perf.P, math.floor
    local dx, dy = b.X - a.X, b.Y - a.Y
    P(l, "Size", UDim2.fromOffset(floor(math.sqrt(dx * dx + dy * dy) + 0.5), thick))
    P(l, "Position", UDim2.fromOffset(floor((a.X + b.X) / 2 + 0.5), floor((a.Y + b.Y) / 2 + 0.5)))
    P(l, "Rotation", math.deg(math.atan2(dy, dx)))
    P(l, "BackgroundColor3", col)
    P(l, "BackgroundTransparency", 1 - op)
end
-- the joints of a character (R15 or R6), found again every few seconds in case parts load late
function Perf.bones(pc, ch)
    local now = tick()
    if pc.bones ~= nil and now - pc.bonesAt < 3 then return pc.bones or nil end
    local list = {}
    local function g(n) return ch:FindFirstChild(n) end
    local function add(a, b)
        local pa, pb = g(a), g(b)
        if pa and pb then list[#list + 1] = { pa, pb } end
    end
    if g("UpperTorso") then
        add("Head", "UpperTorso") add("UpperTorso", "LowerTorso")
        for _, s in ipairs({ "Left", "Right" }) do
            add("UpperTorso", s .. "UpperArm") add(s .. "UpperArm", s .. "LowerArm") add(s .. "LowerArm", s .. "Hand")
            add("LowerTorso", s .. "UpperLeg") add(s .. "UpperLeg", s .. "LowerLeg") add(s .. "LowerLeg", s .. "Foot")
        end
    elseif g("Torso") then
        add("Head", "Torso") add("Torso", "Left Arm") add("Torso", "Right Arm")
        add("Torso", "Left Leg") add("Torso", "Right Leg")
    end
    pc.bones = #list > 0 and list or false
    pc.bonesAt = now
    return pc.bones or nil
end

local function mk()
    if Perf.D.use() then return Perf.D.mk() end
    local o = { sk = {} }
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

-- every property write goes through P: it only touches the instance when the value really changed
Perf.cache = setmetatable({}, { __mode = "k" })
function Perf.P(inst, prop, v)
    local PC = Perf.cache
    local c = PC[inst]
    if not c then c = {} PC[inst] = c end
    if c[prop] ~= v then
        c[prop] = v
        inst[prop] = v
    end
end

-- hide() only clears the "wanted" flags; flush() applies them once at the end, so nothing flickers on and off every frame
local function hide(o)
    o.sBox, o.sCor, o.sName, o.sHbg, o.sHp, o.sLine, o.sHl = false, false, false, false, false, false, nil
    o.sSk = 0
end
function Perf.flush(o)
    local a = o.app
    if not a then a = {} o.app = a end
    if a.box ~= o.sBox then a.box = o.sBox o.box.Visible = o.sBox end
    if a.cor ~= o.sCor then a.cor = o.sCor for _, f in ipairs(o.cor) do f.Visible = o.sCor end end
    if a.name ~= o.sName then a.name = o.sName o.name.Visible = o.sName end
    if a.hbg ~= o.sHbg then a.hbg = o.sHbg o.hbg.Visible = o.sHbg end
    if a.hp ~= o.sHp then a.hp = o.sHp o.hp.Visible = o.sHp end
    if a.line ~= o.sLine then a.line = o.sLine o.line.Visible = o.sLine end
    if a.hl ~= o.sHl then a.hl = o.sHl o.hl.Adornee = o.sHl end
    local n = o.sSk or 0
    if a.sk ~= n then
        a.sk = n
        local sk = o.sk
        for i = 1, #sk do sk[i].Visible = i <= n end
    end
end

local function destroyObj(p)
    local o = objs[p]
    if not o then return end
    o.box:Destroy() o.name:Destroy() o.hbg:Destroy() o.hp:Destroy() o.line:Destroy() o.hl:Destroy()
    for _, f in ipairs(o.cor) do f:Destroy() end
    if o.draw then o.hfill:Destroy() end
    for _, f in ipairs(o.sk) do f:Destroy() end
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

function Perf.pcOf(o, ch) -- per-character cache (humanoid, root, head, torso), rebuilt when the character changes
    local pc = o.pc
    if not pc or pc.ch ~= ch then pc = { ch = ch } o.pc = pc end
    return pc
end
function Perf.charParts(pc, ch)
    local head, torso = pc.head, pc.torso
    if not (head and head.Parent == ch) then head = ch:FindFirstChild("Head") pc.head = head end
    if not (torso and torso.Parent == ch) then torso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") pc.torso = torso end
    return head, torso
end

-- top and bottom of a player from their head / root / hip height (never from GetBoundingBox, which also counts
-- tools and effects, like a thrown knife flying out of the map). X and Z come from the root or torso.
local function charBounds(pc, ch, hum, root)
    local head, torso = Perf.charParts(pc, ch)
    local anchor = root
    if S.boxAnchor == "Torso" then anchor = torso or root end
    local top = head and (head.Position.Y + head.Size.Y / 2) or (root.Position.Y + root.Size.Y * 1.3)
    local bottom = root.Position.Y - hum.HipHeight - root.Size.Y / 2
    if bottom >= top - 1 then bottom = root.Position.Y - 3 end
    local x, z = anchor.Position.X, anchor.Position.Z
    return Vector3.new(x, top, z), Vector3.new(x, bottom, z)
end

function Perf.cf(f, x, y, w, h, col, tr)
    local P, floor = Perf.P, math.floor
    P(f, "Position", UDim2.fromOffset(floor(x + 0.5), floor(y + 0.5)))
    P(f, "Size", UDim2.fromOffset(w, h))
    P(f, "BackgroundColor3", col)
    P(f, "BackgroundTransparency", tr)
end

local function drawBox(o, cx, ty, w, h, col, mo)
    local P, floor, cf = Perf.P, math.floor, Perf.cf
    local op = S.boxOp / 100 * mo
    local full = S.boxStyle == "Full"
    local bx, st = o.box, o.stroke
    P(bx, "Position", UDim2.fromOffset(floor(cx + 0.5), floor(ty + 0.5)))
    P(bx, "Size", UDim2.fromOffset(floor(w + 0.5), floor(h + 0.5)))
    P(bx, "BackgroundColor3", col)
    P(bx, "BackgroundTransparency", S.boxFill and (1 - S.boxFillOp / 100 * op) or 1)
    P(st, "Enabled", full)
    P(st, "Color", col)
    P(st, "Thickness", S.boxThick)
    P(st, "Transparency", 1 - op)
    o.sBox = (full or S.boxFill) and true or false
    if not full then
        local L = math.clamp(math.min(w, h) * 0.3, 4, 40)
        local t = S.boxThick
        local l, tp, r, b = cx - w / 2, ty, cx + w / 2, ty + h
        local tr, c = 1 - op, o.cor
        cf(c[1], l, tp, L, t, col, tr) cf(c[2], l, tp, t, L, col, tr)
        cf(c[3], r - L, tp, L, t, col, tr) cf(c[4], r - t, tp, t, L, col, tr)
        cf(c[5], l, b - t, L, t, col, tr) cf(c[6], l, b - L, t, L, col, tr)
        cf(c[7], r - L, b - t, L, t, col, tr) cf(c[8], r - t, b - L, t, L, col, tr)
        o.sCor = true
    end
end

local Arrows = { pool = {} }
function Arrows.update(list, cam, vs) -- little arrows at the screen edge pointing to players you can't see
    local pool, used = Arrows.pool, 0
    if S.arrows then
        local c = vs / 2
        local r = math.min(vs.X, vs.Y) / 2 - S.arrowRing
        for _, e in ipairs(list) do
            if used >= S.arrowMax then break end
            if e.dist <= S.arrowDist and e.p ~= lp then
                local sp = cam:WorldToViewportPoint(e.root.Position)
                if not (sp.Z > 0 and sp.X >= 0 and sp.X <= vs.X and sp.Y >= 0 and sp.Y <= vs.Y) then
                    used += 1
                    local a = pool[used]
                    if not a then
                        a = Instance.new("TextLabel")
                        a.BackgroundTransparency = 1
                        a.AnchorPoint = Vector2.new(0.5, 0.5)
                        a.Size = UDim2.fromOffset(40, 40)
                        a.Font = Enum.Font.GothamBlack
                        a.Text = "▲"
                        a.TextStrokeTransparency = 0.5
                        a.Parent = gui
                        pool[used] = a
                    end
                    local d = Vector2.new(sp.X, sp.Y) - c
                    if sp.Z < 0 then d = -d end
                    if d.Magnitude < 1 then d = Vector2.new(0, -1) end
                    local dir = d.Unit
                    a.Position = UDim2.fromOffset(c.X + dir.X * r, c.Y + dir.Y * r)
                    a.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90
                    a.TextSize = S.arrowSize
                    a.TextColor3 = (e.p and roleColor(e.p, e.ch)) or S.arrowColor
                    a.TextTransparency = 1 - S.arrowOp / 100 * (S.masterOp / 100)
                    a.Visible = true
                end
            end
        end
    end
    for i = used + 1, #pool do
        if pool[i].Visible then pool[i].Visible = false end
    end
end

function Perf.objFor(key, useD) -- the ESP objects of a player/bot, rebuilt when the backend changes
    local o = objs[key]
    if o and (o.draw or false) ~= useD then destroyObj(key) o = nil end
    if not o then o = mk() objs[key] = o end
    return o
end

local function espUpdate()
    local P, floor, flush, pcOf, charParts = Perf.P, math.floor, Perf.flush, Perf.pcOf, Perf.charParts
    local cam = workspace.CurrentCamera
    local vs = cam.ViewportSize
    local ctr = vs / 2
    local camPos = cam.CFrame.Position
    local mo = S.masterOp / 100
    local now = tick()
    local origin
    if S.origin == "Center" then origin = ctr
    elseif S.origin == "Mouse" then origin = cursorPos()
    else origin = Vector2.new(ctr.X, vs.Y) end

    local useD = Perf.D.use()
    local list, selfE = {}, nil
    for _, p in ipairs(Players:GetPlayers()) do
        local isMe = p == lp
        if not isMe or S.showSelf then
            local o = Perf.objFor(p, useD)
            hide(o)
            local ch = p.Character
            if ch then
                local pc = pcOf(o, ch)
                local hum, root = pc.hum, pc.root
                if not (hum and hum.Parent == ch) then hum = ch:FindFirstChildOfClass("Humanoid") pc.hum = hum end
                if not (root and root.Parent == ch) then root = ch:FindFirstChild("HumanoidRootPart") pc.root = root end
                if hum and root and hum.Health > 0 and not (S.mm2 and S.mmHideDead and deadOf[p.Name])
                    and (isMe or not Social.noEsp(p)) then
                    local e = { p = p, o = o, ch = ch, hum = hum, root = root, pc = pc,
                        dist = (root.Position - camPos).Magnitude, me = isMe }
                    if isMe then selfE = e else list[#list + 1] = e end
                end
            end
        end
    end
    if lp and objs[lp] and not S.showSelf then destroyObj(lp) end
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
                    and not Players:GetPlayerFromCharacter(m) and not Bots.ragdoll(m, now) then
                    blist[#blist + 1] = { m = m, hum = hum, root = root,
                        dist = (root.Position - camPos).Magnitude }
                end
            end
        end
        table.sort(blist, function(a, b) return a.dist < b.dist end)
        for i = 1, math.min(#blist, S.botMax) do
            local b = blist[i]
            local o = Perf.objFor(b.m, useD)
            list[#list + 1] = { p = nil, o = o, ch = b.m, hum = b.hum, root = b.root, pc = pcOf(o, b.m), dist = b.dist }
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    if selfE then table.insert(list, 1, selfE) end

    local needVis = (S.boxes and S.boxWall) or (S.tracers and S.trWall) or (S.chams and S.chamsWall) or (S.skeleton and S.skWall)
    local pm = S.perfMode
    local visGap = math.max(S.wallRate, pm and 300 or 0) / 1000
    local skLeft = pm and 3 or 99 -- performance mode only draws skeletons for the nearest few
    local cand = {}
    for i = 1, math.min(#list, math.min(S.espMax, pm and 8 or 99) + (selfE and 1 or 0)) do
        local e = list[i]
        local p, o, ch, hum, root, dist, pc = e.p, e.o, e.ch, e.hum, e.root, e.dist, e.pc
        local rc = p and roleColor(p, ch) or (not p and S.botColor) or nil
        local fc = (p and not e.me) and Social.hlColor(p) or nil
        if fc and (S.friendOver or not rc) then rc = fc end
        local vis = true
        if needVis and not e.me then -- wall checks are raycasts: redo them a few times a second, not every frame
            if not o.visT or now - o.visT >= visGap then
                o.visT = now + math.random() * 0.03
                o.visV = visibleFrom(camPos, ch, root)
            end
            vis = o.visV
        end

        local doBox = S.boxes and dist <= S.boxMax and (vis or not S.boxWall)
        local doName = S.names and dist <= S.nameMax
        local doHp = S.health and dist <= S.hpMax

        if S.chams and not pm and dist <= S.chamsMax and (vis or not S.chamsWall) then
            local c = pick(S.chamsColor, S.chamsTeam, p, rc)
            local hl = o.hl
            o.sHl = ch
            P(hl, "FillColor", c)
            P(hl, "OutlineColor", S.chamsTeam and c or S.chamsOutline)
            P(hl, "FillTransparency", 1 - S.chamsFill / 100 * mo)
            P(hl, "OutlineTransparency", 1 - S.chamsOutOp / 100 * mo)
            P(hl, "DepthMode", S.chamsThru and Enum.HighlightDepthMode.AlwaysOnTop
                or Enum.HighlightDepthMode.Occluded)
        end

        if doBox or doName or doHp then
            local topW, botW = charBounds(pc, ch, hum, root)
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
                    if fc and S.friendTag then txt = "[Friend] " .. txt end
                    if S.nameShowDist then txt ..= " [" .. floor(dist) .. "]" end
                    if S.nameTeam and p and p.Team then txt ..= " (" .. p.Team.Name .. ")" end
                    if S.nameTool and not pm then
                        local tool = ch:FindFirstChildOfClass("Tool")
                        if tool then txt ..= " [" .. tool.Name .. "]" end
                    end
                    local op = S.nameOp / 100 * mo
                    local nm = o.name
                    P(nm, "Text", txt)
                    P(nm, "TextColor3", pick(S.nameColor, S.nameTeamColor, p, rc))
                    P(nm, "TextSize", S.nameSize)
                    P(nm, "TextTransparency", 1 - op)
                    P(nm, "TextStrokeTransparency", S.nameStroke and (1 - op * 0.8) or 1)
                    if S.namePos == "Below box" then
                        P(nm, "AnchorPoint", Vector2.new(0.5, 0))
                        P(nm, "Position", UDim2.fromOffset(floor(cx + 0.5), floor(ty + h + 3.5)))
                    else
                        P(nm, "AnchorPoint", Vector2.new(0.5, 1))
                        P(nm, "Position", UDim2.fromOffset(floor(cx + 0.5), floor(ty - 2.5)))
                    end
                    o.sName = true
                end

                if doHp then
                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    local bw = S.hpWidth
                    local rightSide = S.hpPos == "Right"
                    local bx = rightSide and (cx + w / 2 + 3) or (cx - w / 2 - 3 - bw)
                    local op = S.hpOp / 100 * mo
                    P(o.hbg, "Position", UDim2.fromOffset(floor(bx + 0.5), floor(ty + 0.5)))
                    P(o.hbg, "Size", UDim2.fromOffset(bw, floor(h + 0.5)))
                    P(o.hbg, "BackgroundTransparency", 1 - 0.7 * op)
                    P(o.hfill, "Size", UDim2.fromScale(1, pct))
                    P(o.hfill, "BackgroundColor3", S.hpMode == "Solid" and S.hpColor or RED:Lerp(GREEN, pct))
                    P(o.hfill, "BackgroundTransparency", 1 - op)
                    o.sHbg = true
                    if S.hpNum then
                        local hp = o.hp
                        P(hp, "Text", tostring(floor(hum.Health)))
                        P(hp, "TextTransparency", 1 - op)
                        P(hp, "TextStrokeTransparency", 1 - op * 0.8)
                        P(hp, "AnchorPoint", Vector2.new(rightSide and 0 or 1, 0.5))
                        P(hp, "Position", UDim2.fromOffset(floor((rightSide and (bx + bw + 2) or (bx - 2)) + 0.5), floor(ty + h * (1 - pct) + 0.5)))
                        o.sHp = true
                    end
                end
            end
        end

        if S.skeleton and not e.me and skLeft > 0 and dist <= S.skMax and (vis or not S.skWall) then
            local bones = Perf.bones(pc, ch)
            if bones then
                skLeft -= 1
                local pts, n, sk = {}, 0, o.sk
                local col, op, th = rc or S.skColor, S.skOp / 100 * mo, S.skThick
                for bi = 1, #bones do
                    local bn = bones[bi]
                    local a, b = pts[bn[1]], pts[bn[2]]
                    if a == nil then a = cam:WorldToViewportPoint(bn[1].Position) pts[bn[1]] = a end
                    if b == nil then b = cam:WorldToViewportPoint(bn[2].Position) pts[bn[2]] = b end
                    if a.Z > 0 and b.Z > 0 then
                        n += 1
                        Perf.seg(sk[n] or Perf.newLine(o), a, b, col, op, th)
                    end
                end
                o.sSk = n
            end
        end

        if S.tracers and not e.me and dist <= S.trDist and (vis or not S.trWall) then
            local head, torso = charParts(pc, ch)
            local tpos
            if S.trTarget == "Head" then
                tpos = (head or root).Position
            elseif S.trTarget == "Feet" then
                tpos = root.Position - Vector3.new(0, 3, 0)
            else
                tpos = (torso or root).Position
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
        P(l, "Size", UDim2.fromOffset(floor(d.Magnitude + 0.5), S.trThick))
        P(l, "Position", UDim2.fromOffset(floor((origin.X + pt.X) / 2 + 0.5), floor((origin.Y + pt.Y) / 2 + 0.5)))
        P(l, "Rotation", math.deg(math.atan2(d.Y, d.X)))
        P(l, "BackgroundColor3", col)
        P(l, "BackgroundTransparency", 1 - op)
        c.o.sLine = true
    end
    for _, o in pairs(objs) do flush(o) end
    Arrows.update(list, cam, vs)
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

-- teams you don't want the aim assist or the trigger to touch (like Inmates when you're a Criminal)
Aim.teamEls = {}
function Aim.teamList()
    local out = {}
    local ok, ts = pcall(function() return game:GetService("Teams"):GetTeams() end)
    if ok and ts then
        for _, t in ipairs(ts) do out[#out + 1] = t end
    end
    return out
end
function Aim.addTeamToggle(team)
    if not Aim.tab or Aim.teamEls[team.Name] then return end
    Aim.teamEls[team.Name] = Aim.tab:CreateToggle({ name = "Skip " .. team.Name, value = S.exTeams[team.Name] == true,
        callback = function(v) S.exTeams[team.Name] = v or nil end })
end
function Aim.syncTeams() -- after a config is loaded
    for name, el in pairs(Aim.teamEls) do
        pcall(function() el:Set(S.exTeams[name] == true) end)
    end
end

function Aim.active() -- is the aim assist working right now?
    if not S.aim then return false end
    if S.aimMode ~= "Hold" then return true end
    local h = S.aimHoldInput
    if (h == "Aim button" or h == "Either") and Aim.holdBtn then return true end
    if (h == "Right mouse" or h == "Either") and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return true end
    return false
end

function Aim.set(v)
    pcall(function() if Aim.el then Aim.el:Set(v) end end) -- keeps the Rayfield toggle in sync
    S.aim = v
end

conns[#conns + 1] = Aim.btn.InputBegan:Connect(function(i)
    if isPress(i) and not Aim.input then -- only the finger that touched the button counts
        local vs = workspace.CurrentCamera.ViewportSize
        Aim.input, Aim.drag, Aim.moved = i, true, false
        Aim.holdBtn = S.aimMode == "Hold" -- in Hold mode the button aims while you press it
        Aim.dragStart = ptr(i)
        Aim.grab = Vector2.new(S.aimBtnX * vs.X, S.aimBtnY * vs.Y) - Aim.dragStart
    end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    if Aim.drag and Aim.input and sameInput(Aim.input, i) then -- camera / joystick fingers are ignored
        local p = ptr(i)
        if not S.aimBtnLock and (p - Aim.dragStart).Magnitude > 12 then Aim.moved = true Aim.holdBtn = false end
        if Aim.moved then
            local vs = workspace.CurrentCamera.ViewportSize
            S.aimBtnX = math.clamp((p.X + Aim.grab.X) / vs.X, 0.03, 0.97)
            S.aimBtnY = math.clamp((p.Y + Aim.grab.Y) / vs.Y, 0.03, 0.97)
        end
    end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    if Aim.drag and Aim.input and sameInput(Aim.input, i) and isPress(i) then
        Aim.drag, Aim.input, Aim.holdBtn = false, nil, false
        if not Aim.moved and S.aimMode ~= "Hold" then Aim.set(not S.aim) end -- a tap toggles, a drag just moves it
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
    if isPlr and Social.noAim(p) then return end
    if isPlr and p.Team and S.exTeams[p.Team.Name] then return end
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
    if not S.aimBtn then Aim.drag, Aim.input, Aim.holdBtn = false, nil, false end
    if S.aimBtn then
        local sz = S.aimBtnSize
        btn.Size = UDim2.fromOffset(sz, sz)
        btn.Position = UDim2.fromScale(S.aimBtnX, S.aimBtnY)
        local on = Aim.active()
        btn.BackgroundColor3 = on and S.aimOnColor or S.aimOffColor
        btn.BackgroundTransparency = 1 - S.aimBtnOp / 100
        btn.TextTransparency = (1 - S.aimBtnOp / 100) * 0.5
        local t = on and "AIM\nON" or ((S.aim and S.aimMode == "Hold") and "AIM\nHOLD" or "AIM\nOFF")
        if btn.Text ~= t then btn.Text = t end
    end
    Aim.mark.Visible = S.aimTapEdit
    if S.aimTapEdit then Aim.mark.Position = UDim2.fromScale(S.aimTapX, S.aimTapY) else Aim.mIn = nil end
    local show = Aim.active() and S.aimFovShow and S.aimFovOn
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
    if isPlr and Social.noAim(p) then return false end
    if isPlr and p.Team and S.exTeams[p.Team.Name] then return false end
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

    if Aim.active() and not (Mm2.rules() and not Mm2.iAmShooter()) then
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

------------------------------------------------------------------ mini music player + visualizer
local Mini = {}
local Vis = { h = {}, level = 0, pools = {} }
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
    Mini.corner = Instance.new("UICorner", root)
    Mini.stroke = Instance.new("UIStroke", root)
    Mini.stroke.Enabled = false
    Mini.root = root
    Mini.scale = Instance.new("UIScale", root)

    local function label(size, font)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.fromOffset(210, 16)
        l.Font = font
        l.TextSize = size
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = root
        return l
    end
    Mini.title = label(13, Enum.Font.GothamBold)
    Mini.title.TextTruncate = Enum.TextTruncate.AtEnd
    Mini.time = label(11, Enum.Font.GothamMedium)

    local function bar() -- a big invisible touch target with a thin visible bar inside
        local b = Instance.new("TextButton")
        b.BackgroundTransparency = 1
        b.Text = ""
        b.Size = UDim2.fromOffset(210, 16)
        b.Parent = root
        local bg = Instance.new("Frame")
        bg.AnchorPoint = Vector2.new(0, 0.5)
        bg.Position = UDim2.fromScale(0, 0.5)
        bg.Size = UDim2.new(1, 0, 0, 4)
        bg.BorderSizePixel = 0
        bg.Parent = b
        Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
        local fill = Instance.new("Frame")
        fill.BorderSizePixel = 0
        fill.Size = UDim2.fromScale(0, 1)
        fill.Parent = bg
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
        return b, bg, fill
    end
    Mini.seek, Mini.seekBg, Mini.seekFill = bar()
    Mini.volB, Mini.volBg, Mini.volFill = bar()

    local function button(text)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(40, 22)
        b.BackgroundTransparency = 1
        b.Text = text
        b.Font = Enum.Font.GothamBold
        b.TextSize = 15
        b.Parent = root
        return b
    end
    Mini.prev, Mini.play, Mini.next = button("<<"), button(">"), button(">>")
    Mini.btns = { Mini.prev, Mini.play, Mini.next }

    Mini.vbox = Instance.new("Frame") -- visualizer inside the player
    Mini.vbox.BackgroundTransparency = 1
    Mini.vbox.Parent = root
    Mini.vbottom = Instance.new("Frame") -- visualizer along the bottom of the screen
    Mini.vbottom.BackgroundTransparency = 1
    Mini.vbottom.AnchorPoint = Vector2.new(0.5, 1)
    Mini.vbottom.Visible = false
    Mini.vbottom.Parent = g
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

-- tap the progress bar to jump to that part of the song
conns[#conns + 1] = Mini.seek.InputBegan:Connect(function(i)
    if S.mpSeek and isPress(i) and sound.TimeLength > 0 then
        local ab, as = Mini.seek.AbsolutePosition, Mini.seek.AbsoluteSize
        sound.TimePosition = math.clamp((ptr(i).X - ab.X) / math.max(as.X, 1), 0, 1) * sound.TimeLength
        songLastPos, songStall = sound.TimePosition, 0
    end
end)

-- volume slider (drag), only follows the finger that touched it
function Mini.setVolFrom(i)
    local ab, as = Mini.volB.AbsolutePosition, Mini.volB.AbsoluteSize
    S.vol = math.floor(math.clamp((ptr(i).X - ab.X) / math.max(as.X, 1), 0, 1) * 100 + 0.5)
    sound.Volume = S.vol / 100
end
conns[#conns + 1] = Mini.volB.InputBegan:Connect(function(i)
    if isPress(i) and not Mini.vIn then Mini.vIn = i Mini.setVolFrom(i) end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    if Mini.vIn and sameInput(Mini.vIn, i) then Mini.setVolFrom(i) end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    if Mini.vIn and sameInput(Mini.vIn, i) and isPress(i) then
        Mini.vIn = nil
        pcall(function() if Mini.volEl then Mini.volEl:Set(S.vol) end end) -- update the Rayfield slider too
    end
end)

-- move the player by dragging it (when "Move it by dragging" is on)
conns[#conns + 1] = Mini.root.InputBegan:Connect(function(i)
    if S.mpFree and isPress(i) and not Mini.dIn then
        local vs = workspace.CurrentCamera.ViewportSize
        Mini.dIn, Mini.dMoved = i, false
        Mini.dStart = ptr(i)
        Mini.dGrab = Vector2.new(S.mpX * vs.X, S.mpY * vs.Y) - Mini.dStart
    end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    if Mini.dIn and sameInput(Mini.dIn, i) then
        local p = ptr(i)
        if (p - Mini.dStart).Magnitude > 8 then Mini.dMoved = true end
        if Mini.dMoved then
            local vs = workspace.CurrentCamera.ViewportSize
            S.mpX, S.mpY = (p.X + Mini.dGrab.X) / vs.X, (p.Y + Mini.dGrab.Y) / vs.Y
        end
    end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    if Mini.dIn and sameInput(Mini.dIn, i) and isPress(i) then Mini.dIn = nil end
end)

-- visualizer: bars driven by the song's loudness (Roblox gives loudness, not a real frequency spectrum)
function Vis.compute(dt, now)
    local n = S.visBars
    local playing = sound.IsPlaying and not sound.IsPaused
    local raw = playing and math.clamp(sound.PlaybackLoudness / 300 * (S.visSens / 100), 0, 1) or 0
    raw = raw ^ 0.7
    Vis.level += (raw - Vis.level) * math.min(1, dt * (raw > Vis.level and 22 or 6))
    local sm = S.visSmooth / 100
    for i = 1, n do
        local phase = i * 0.7 + now * (1.3 + (i % 5) * 0.25)
        local shape = 0.45 + 0.55 * math.abs(math.sin(phase)) -- every bar moves a little differently
        local target = Vis.level * shape * (1 - (i / n) * 0.35) -- a bit more energy in the low bars
        local cur = Vis.h[i] or 0
        local rate = target > cur and (1 - sm * 0.5) * 30 or (1 - sm) * 14 + 2
        Vis.h[i] = cur + (target - cur) * math.min(1, dt * rate)
    end
end

function Vis.draw(box, w, h, now)
    local pool = Vis.pools[box]
    if not pool then pool = {} Vis.pools[box] = pool end
    local n, gap = S.visBars, S.visGap
    local bw = math.max(1, (w - gap * (n - 1)) / n)
    local tr = 1 - S.visOp / 100
    for i = 1, math.max(n, #pool) do
        local b = pool[i]
        if i > n then
            if b and b.Visible then b.Visible = false end
        else
            if not b then
                b = Instance.new("Frame")
                b.BorderSizePixel = 0
                b.Parent = box
                pool[i] = b
            end
            local v, x = Vis.h[i] or 0, (i - 1) * (bw + gap)
            if S.visStyle == "Dots" then
                local d = math.max(2, bw)
                b.Size = UDim2.fromOffset(bw, d)
                b.Position = UDim2.fromOffset(x, (h - d) * (1 - v))
            else
                local bh = math.max(2, v * h)
                b.Size = UDim2.fromOffset(bw, bh)
                b.Position = UDim2.fromOffset(x, S.visStyle == "Mirrored" and (h - bh) / 2 or h - bh)
            end
            if S.visColor == "Rainbow" then b.BackgroundColor3 = Color3.fromHSV(((i / n) + now * 0.08) % 1, 0.65, 1)
            elseif S.visColor == "Gradient" then b.BackgroundColor3 = S.mpAccent:Lerp(S.mpText, (i - 1) / math.max(n - 1, 1))
            else b.BackgroundColor3 = S.mpAccent end
            b.BackgroundTransparency = tr
            b.Visible = true
        end
    end
end

function Mini.tick(dt, now)
    local root = Mini.root
    local active = sound.IsPlaying or sound.IsPaused
    local showPlayer = S.mp and not (S.mpHide and not active)
    local visBottom = S.visOn and S.visPlace == "Screen bottom" and not (S.mpHide and not active)
    local visMini = S.visOn and S.visPlace == "Mini player" and showPlayer
    local vs = workspace.CurrentCamera.ViewportSize
    root.Visible = showPlayer
    if visMini or visBottom then Vis.compute(dt, now) end

    Mini.vbottom.Visible = visBottom
    if visBottom then
        local w = vs.X - 24
        Mini.vbottom.Size = UDim2.fromOffset(w, S.visH)
        Mini.vbottom.Position = UDim2.new(0.5, 0, 1, -4)
        Vis.draw(Mini.vbottom, w, S.visH, now)
    end
    if not showPlayer then Mini.dIn, Mini.vIn = nil, nil return end

    -- look
    Mini.corner.CornerRadius = UDim.new(0, S.mpRound)
    Mini.stroke.Enabled = S.mpBorder
    Mini.stroke.Color = S.mpBorderColor
    Mini.stroke.Thickness = 1.5
    root.GroupTransparency = 1 - S.mpOp / 100
    root.BackgroundColor3 = S.mpBg
    Mini.title.TextColor3 = S.mpText
    Mini.time.TextColor3 = S.mpText
    local track = S.mpBg:Lerp(S.mpText, 0.2)
    Mini.seekBg.BackgroundColor3, Mini.volBg.BackgroundColor3 = track, track
    Mini.seekFill.BackgroundColor3, Mini.volFill.BackgroundColor3 = S.mpAccent, S.mpAccent
    for _, b in ipairs(Mini.btns) do b.TextColor3 = S.mpAccent end

    -- layout: each part that's on takes the next row
    local y = 6
    Mini.title.Visible = S.mpShowTitle
    if S.mpShowTitle then
        Mini.title.TextSize = S.mpTitleSize
        Mini.title.Position = UDim2.fromOffset(10, y)
        Mini.title.Size = UDim2.fromOffset(210, S.mpTitleSize + 3)
        y += S.mpTitleSize + 5
    end
    Mini.time.Visible = S.mpTime
    if S.mpTime then Mini.time.Position = UDim2.fromOffset(10, y) y += 16 end
    Mini.seek.Visible = S.mpBar
    if S.mpBar then
        Mini.seek.Position = UDim2.fromOffset(10, y)
        Mini.seekBg.Size = UDim2.new(1, 0, 0, S.mpBarH)
        y += 18
    end
    for _, b in ipairs(Mini.btns) do b.Visible = S.mpShowButtons end
    if S.mpShowButtons then
        Mini.prev.Position = UDim2.fromOffset(45, y)
        Mini.play.Position = UDim2.fromOffset(95, y)
        Mini.next.Position = UDim2.fromOffset(145, y)
        y += 26
    end
    Mini.volB.Visible = S.mpVolBar
    if S.mpVolBar then
        Mini.volB.Position = UDim2.fromOffset(10, y)
        Mini.volBg.Size = UDim2.new(1, 0, 0, S.mpBarH)
        Mini.volFill.Size = UDim2.fromScale(S.vol / 100, 1)
        y += 18
    end
    Mini.vbox.Visible = visMini
    if visMini then
        Mini.vbox.Position = UDim2.fromOffset(10, y)
        Mini.vbox.Size = UDim2.fromOffset(210, S.visH)
        Vis.draw(Mini.vbox, 210, S.visH, now)
        y += S.visH + 6
    end
    local h = math.max(y + 2, 30)
    root.Size = UDim2.fromOffset(230, h)

    -- content
    local s = songs[songIdx]
    local name = s and s.name or "No song"
    if Mini.title.Text ~= name then Mini.title.Text = name end
    local len, pos = sound.TimeLength, sound.TimePosition
    Mini.seekFill.Size = UDim2.fromScale(len > 0 and math.clamp(pos / len, 0, 1) or 0, 1)
    local tt = Mini.fmt(pos) .. " / " .. Mini.fmt(len)
    if Mini.time.Text ~= tt then Mini.time.Text = tt end
    local pt = sound.IsPlaying and "||" or ">"
    if Mini.play.Text ~= pt then Mini.play.Text = pt end

    -- position: a corner, or wherever you dragged it
    local sc = S.mpScale / 100
    Mini.scale.Scale = sc
    root.Active = S.mpFree
    if S.mpFree then
        S.mpX = math.clamp(S.mpX, 0, math.max(0, 1 - 230 * sc / vs.X))
        S.mpY = math.clamp(S.mpY, 0, math.max(0, 1 - h * sc / vs.Y))
        root.AnchorPoint = Vector2.new(0, 0)
        root.Position = UDim2.fromScale(S.mpX, S.mpY)
    else
        local right = S.mpCorner == "Top right" or S.mpCorner == "Bottom right"
        local bottom = S.mpCorner == "Bottom right" or S.mpCorner == "Bottom left"
        local m = S.mpMargin
        root.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
        root.Position = UDim2.new(right and 1 or 0, right and -m or m, bottom and 1 or 0, bottom and -m or m)
    end
end

------------------------------------------------------------------ universal (never saved, not part of any config)
local Uni = { armed = false }
function Uni.capture() -- the game's own values, so "defaults" really are the game's defaults
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    local cam = workspace.CurrentCamera
    Uni.orig = {
        speed = hum and hum.WalkSpeed or 16, jump = hum and hum.JumpPower or 50,
        grav = workspace.Gravity, fov = cam and cam.FieldOfView or 70,
    }
end
Uni.capture()
function Uni.apply() -- only what you changed
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if Uni.speed then hum.WalkSpeed = Uni.speed end
    if Uni.jump then hum.UseJumpPower = true hum.JumpPower = Uni.jump end
end
function Uni.restore()
    local o = Uni.orig
    Uni.speed, Uni.jump, Uni.fov = nil, nil, nil
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed, hum.JumpPower = o.speed, o.jump end
    workspace.Gravity = o.grav
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = o.fov end
end
conns[#conns + 1] = lp.CharacterAdded:Connect(function()
    task.wait(0.5)
    Uni.apply() -- respawning resets WalkSpeed / JumpPower, so put your values back
end)

function Perf.applyGfx() -- "lower graphics" part of performance mode (shadows, post effects, particles, quality)
    local want = (S.perfMode and S.perfGfx) and true or false
    if want == (Perf.gfx ~= nil) then return end
    local L = game:GetService("Lighting")
    if want then
        local g = { fx = {}, parts = {} }
        Perf.gfx = g
        pcall(function() g.shadows = L.GlobalShadows L.GlobalShadows = false end)
        pcall(function()
            for _, e in ipairs(L:GetChildren()) do
                if e:IsA("PostEffect") and e.Enabled then g.fx[#g.fx + 1] = e e.Enabled = false end
            end
        end)
        pcall(function() local r = settings().Rendering g.q = r.QualityLevel r.QualityLevel = Enum.QualityLevel.Level01 end)
        task.spawn(function() -- particles / trails / fire: in small chunks so the game doesn't hitch
            local n = 0
            for _, d in ipairs(workspace:GetDescendants()) do
                if Perf.gfx ~= g then return end
                if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Beam") then
                    pcall(function() if d.Enabled then g.parts[#g.parts + 1] = d d.Enabled = false end end)
                end
                n += 1
                if n % 1500 == 0 then task.wait() end
            end
        end)
    else
        local g = Perf.gfx
        Perf.gfx = nil
        pcall(function() if g.shadows ~= nil then L.GlobalShadows = g.shadows end end)
        for _, e in ipairs(g.fx) do pcall(function() e.Enabled = true end) end
        for _, d in ipairs(g.parts) do pcall(function() d.Enabled = true end) end
        pcall(function() if g.q then settings().Rendering.QualityLevel = g.q end end)
    end
end
function Perf.apply() -- after the performance toggles or a config changed
    Perf.on = (Perf.auto or S.perfMode) and true or false
    Perf.applyGfx()
end

function Perf.tick(dt) -- watches your FPS; when it stays low the heavy extras ease off
    Perf.t += dt
    Perf.f += 1
    if Perf.t < 0.5 then return end
    local fps = Perf.f / Perf.t
    Perf.t, Perf.f = 0, 0
    if not S.autoPerf then
        Perf.auto, Perf.low = false, 0
    else
        if fps < S.perfFps then Perf.low += 0.5 elseif fps > S.perfFps + 12 then Perf.low = math.max(0, Perf.low - 0.5) end
        local want = Perf.low >= 3
        if want ~= Perf.auto then
            Perf.auto = want
            notify("Performance mode", want and "Low FPS: easing the ESP refresh and the snow." or "FPS is back: everything is normal again.")
        end
    end
    Perf.apply()
end

function Uni.run(name, url) -- loads a script on demand, only when you press its button
    notify("Loading " .. name, "Running it now...")
    task.spawn(function()
        local ok, err = pcall(function() loadstring(game:HttpGet(url))() end)
        if not ok then notify(name .. " failed", tostring(err):sub(1, 90)) end
    end)
end

------------------------------------------------------------------ main loop
local acc, mmAcc = 0, 0
Perf.hitAcc, Perf.behindAcc = 0, 0
conns[#conns + 1] = RS.RenderStepped:Connect(function(dt)
    local now = tick()
    if followCursor() then
        local m = cursorPos()
        xh.Position = UDim2.fromOffset(m.X, m.Y)
    end
    Perf.hitAcc += dt
    if Perf.hitAcc >= (Perf.on and 1 / 15 or 1 / 30) then Perf.hitAcc = 0 pcall(hitCheck) end -- 30 raycasts a second is plenty
    if hitState and X.brackets then
        local sc = 1
        if X.bracketAnim then
            sc = 1 + 0.5 * math.max(0, 1 - (now - lockT) / 0.15) + 0.05 * math.sin(now * 10)
        end
        pcall(layoutBrackets, sc)
    end
    Perf.behindAcc += dt
    if Perf.behindAcc >= (S.perfMode and 0.25 or 0.1) then Perf.behindAcc = 0 pcall(behindTick, now) end
    local udt, doUI = dt, true -- performance mode runs Clawd, snow, props and the mini player at 30Hz
    if S.perfMode then
        Perf.uiAcc += dt
        doUI = Perf.uiAcc >= 1 / 30
        if doUI then udt = Perf.uiAcc Perf.uiAcc = 0 end
    end
    if doUI then pcall(clawdTick, udt, now) end
    pcall(fpsTick, dt)
    if doUI then pcall(snowTick, udt, now) end
    pcall(songWatch, now, dt)
    pcall(Perf.tick, dt)
    pcall(Perf.Fb.tick, dt)
    local baseVol = S.vol / 100 -- music ducks when someone is behind you
    local wantVol = (S.duck and now < behindUntil) and baseVol * S.duckPct / 100 or baseVol
    if math.abs(sound.Volume - wantVol) > 0.002 then sound.Volume += (wantVol - sound.Volume) * math.min(1, dt * 6) end
    if S.bots or S.aimBots then
        Bots.acc = (Bots.acc or 0) + dt
        if Bots.acc > 0.25 then Bots.acc = 0 pcall(Bots.sample, now) end
    end
    if doUI then pcall(Mini.tick, udt, now) end
    if Uni.fov then local cam = workspace.CurrentCamera if cam and cam.FieldOfView ~= Uni.fov then cam.FieldOfView = Uni.fov end end
    if doUI then pcall(Props.tick, udt, now) end
    pcall(Mm2.gunTick, dt)
    mmAcc += dt
    if mmAcc > 1 then mmAcc = 0 mmRefresh() end
    acc += dt
    if acc >= math.max(S.refresh, Perf.auto and 50 or 0, S.perfMode and 33 or 0) / 1000 then
        acc = 0
        pcall(espUpdate)
    end
end)
conns[#conns + 1] = Players.PlayerRemoving:Connect(destroyObj)

------------------------------------------------------------------ keybinds + floating buttons
function Perf.featSet(f, v) -- v = true / false, or nil to flip it
    local cur = f.t[f.k]
    if v == nil then v = not cur end
    if cur == v then return end
    f.t[f.k] = v
    for _, e in ipairs(Cfg.elems) do -- keep the menu toggle in step and run its side effects
        if e.t == f.t and e.k == f.k and e.kind == "toggle" then
            pcall(function() e.el:Set(v) end)
            if e.cb then pcall(e.cb) end
            break
        end
    end
    notify(f.name, v and "On" or "Off")
    pcall(Perf.Fb.update)
end

do -- floating buttons: one round, draggable button per feature (off by default, switched on in each tab)
    local Fb = { btns = {}, cur = nil, acc = 0 }
    Perf.Fb = Fb
    local fg = Instance.new("ScreenGui")
    fg.Name = "ClaudeESP_Buttons"
    fg.IgnoreGuiInset = true
    fg.ResetOnSpawn = false
    fg.DisplayOrder = 999
    fg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    fg.Parent = gui.Parent
    Fb.gui = fg

    function Fb.make(f)
        local b = Instance.new("TextButton")
        b.Name = f.id
        b.AnchorPoint = Vector2.new(0.5, 0.5)
        b.AutoButtonColor = false
        b.Font = Enum.Font.GothamBold
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Parent = fg
        Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke", b)
        st.Color = Color3.new(1, 1, 1)
        st.Transparency = 0.6
        st.Thickness = 2
        conns[#conns + 1] = b.InputBegan:Connect(function(i)
            if isPress(i) and not Fb.cur then
                local vs = workspace.CurrentCamera.ViewportSize
                local start = ptr(i)
                Fb.cur = { f = f, b = b, i = i, start = start, moved = false, cancel = false,
                    grab = Vector2.new(S["fbx_" .. f.id] * vs.X, S["fby_" .. f.id] * vs.Y) - start }
            end
        end)
        Fb.btns[f.id] = b
        return b
    end
    conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
        local c = Fb.cur
        if c and sameInput(c.i, i) then
            local p = ptr(i)
            if (p - c.start).Magnitude > 12 then
                if S.fbLock then c.cancel = true else c.moved = true end
            end
            if c.moved then
                local vs = workspace.CurrentCamera.ViewportSize
                local x = math.clamp((p.X + c.grab.X) / vs.X, 0.03, 0.97)
                local y = math.clamp((p.Y + c.grab.Y) / vs.Y, 0.03, 0.97)
                S["fbx_" .. c.f.id], S["fby_" .. c.f.id] = x, y
                c.b.Position = UDim2.fromScale(x, y)
            end
        end
    end)
    conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
        local c = Fb.cur
        if c and sameInput(c.i, i) and isPress(i) then
            Fb.cur = nil
            if not c.moved and not c.cancel then Perf.featSet(c.f) end -- a tap flips it, a drag just moves it
        end
    end)

    function Fb.update()
        local c = Fb.cur
        for _, f in ipairs(Perf.feats) do
            if not f.nofb then
                local want = S["fb_" .. f.id] and not S.fbHide
                local b = Fb.btns[f.id]
                if want and not b then b = Fb.make(f) end
                if b and not want then
                    b:Destroy()
                    Fb.btns[f.id] = nil
                    b = nil
                end
                if b then
                    local on = f.t[f.k] and true or false
                    local sz = S.fbSize
                    b.Size = UDim2.fromOffset(sz, sz)
                    b.TextSize = math.max(9, math.floor(sz * 0.22))
                    if not (c and c.f == f and c.moved) then b.Position = UDim2.fromScale(S["fbx_" .. f.id], S["fby_" .. f.id]) end
                    b.BackgroundColor3 = on and S.aimOnColor or S.aimOffColor
                    b.BackgroundTransparency = 1 - S.fbOp / 100
                    b.TextTransparency = (1 - S.fbOp / 100) * 0.5
                    local t = f.short .. "\n" .. (on and "ON" or "OFF")
                    if b.Text ~= t then b.Text = t end
                end
            end
        end
    end
    function Fb.tick(dt)
        Fb.acc += dt
        if Fb.acc >= 0.25 then Fb.acc = 0 Fb.update() end
    end
end

do -- keybinds: a feature + a key (+ an optional second key, e.g. F3+E) + what it does
    local Kb = { key = "E", mod = "None", act = "Toggle", search = "", map = {}, rec = nil }
    Perf.Kb = Kb
    local KEYS = {}
    for c = string.byte("A"), string.byte("Z") do KEYS[#KEYS + 1] = string.char(c) end
    for _, n in ipairs({ "Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine",
        "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12",
        "LeftShift", "RightShift", "LeftControl", "RightControl", "LeftAlt", "RightAlt", "Tab", "Space", "Backquote",
        "Minus", "Equals", "LeftBracket", "RightBracket", "Semicolon", "Quote", "Comma", "Period", "Slash", "BackSlash",
        "Up", "Down", "Left", "Right", "Insert", "Delete", "Home", "End", "PageUp", "PageDown",
        "KeypadZero", "KeypadOne", "KeypadTwo", "KeypadThree", "KeypadFour", "KeypadFive", "KeypadSix",
        "KeypadSeven", "KeypadEight", "KeypadNine" }) do KEYS[#KEYS + 1] = n end
    Kb.KEYS = KEYS

    local function modOf(b) return (b.m and b.m ~= "None") and b.m or nil end
    function Kb.findFeat(name)
        for _, f in ipairs(Perf.feats) do if f.name == name then return f end end
    end
    function Kb.label(b) return modOf(b) and (b.m .. "+" .. b.k) or b.k end
    function Kb.line(b) return b.f .. "  [" .. Kb.label(b) .. "]" .. ((b.a and b.a ~= "Toggle") and ("  " .. b.a) or "") end
    function Kb.run(b)
        local f = Kb.findFeat(b.f)
        if not f then return end
        local v
        if b.a == "Turn on" then v = true elseif b.a == "Turn off" then v = false end
        Perf.featSet(f, v)
    end
    local function down(name)
        local ok, r = pcall(function() return UIS:IsKeyDown(Enum.KeyCode[name]) end)
        return ok and r
    end
    function Kb.setPick(which, name)
        if which == "key" then
            Kb.key = name
            pcall(function() Kb.ddKey:Set(name, true) end)
        else
            Kb.mod = name
            pcall(function() Kb.ddMod:Set(name, true) end)
        end
        notify("Key set", name)
    end
    function Kb.record(which)
        Kb.rec = which
        notify("Press a key", which == "key" and "Press the key for the keybind now." or "Press the key to combine it with now.")
    end
    conns[#conns + 1] = UIS.InputBegan:Connect(function(i, gp)
        if i.UserInputType ~= Enum.UserInputType.Keyboard or gp then return end
        local name = i.KeyCode.Name
        if Kb.rec then
            local which = Kb.rec
            Kb.rec = nil
            if name ~= "Unknown" then Kb.setPick(which, name) end
            return
        end
        if #S.binds == 0 then return end
        local combo, single = {}, {}
        for _, b in ipairs(S.binds) do
            local m = modOf(b)
            if m then -- a combination fires whichever of the two keys is pressed last
                if (name == b.k and down(m)) or (name == m and down(b.k)) then combo[#combo + 1] = b end
            elseif b.k == name then
                single[#single + 1] = b
            end
        end
        for _, b in ipairs(#combo > 0 and combo or single) do Kb.run(b) end
    end)

    function Kb.create()
        local k, m = Kb.key, (Kb.mod ~= "None") and Kb.mod or nil
        if not Kb.f then notify("Keybinds", "Pick a feature first.") return end
        if m and m == k then notify("Keybinds", "Pick two different keys for a combination.") return end
        for _, b in ipairs(S.binds) do
            local bm = modOf(b)
            if (b.k == k and bm == m) or (m and bm and b.k == m and bm == k) then
                notify("Keybinds", Kb.label(b) .. " is already used by " .. b.f .. ". Delete that keybind first.")
                return
            end
        end
        S.binds[#S.binds + 1] = { f = Kb.f, k = k, m = m or "None", a = Kb.act }
        Kb.refresh()
        notify("Keybind created", Kb.line(S.binds[#S.binds]))
    end
    function Kb.refresh() -- rebuild the searchable list
        if not Kb.dd then return end
        Kb.map = {}
        local opts = {}
        for _, b in ipairs(S.binds) do
            local text = Kb.line(b)
            if Kb.search == "" or text:lower():find(Kb.search, 1, true) then
                opts[#opts + 1] = text
                Kb.map[text] = b
            end
        end
        local has = #opts > 0
        if not has then opts[1] = (#S.binds == 0) and "(no keybinds yet)" or "(nothing matches)" end
        pcall(function() Kb.dd:Refresh(opts) end)
        pcall(function() Kb.dd:Set(opts[1], true) end)
        Kb.sel = has and opts[1] or nil
    end
    function Kb.delete()
        local b = Kb.sel and Kb.map[Kb.sel]
        if not b then notify("Keybinds", "Pick a keybind from the list first.") return end
        for i, x in ipairs(S.binds) do
            if x == b then table.remove(S.binds, i) break end
        end
        notify("Keybind deleted", Kb.label(b) .. " (" .. b.f .. ")")
        Kb.refresh()
    end
end

------------------------------------------------------------------ ui (Rayfield saves every element)
function Cfg.reg(kind, el, t, k, alphaKey)
    local e = { kind = kind, el = el, t = t, k = k, alphaKey = alphaKey }
    Cfg.elems[#Cfg.elems + 1] = e
    return e
end
local function toggle(tab, name, t, k, cb)
    local e = Cfg.reg("toggle", tab:CreateToggle({ name = name, value = t[k],
        callback = function(v) t[k] = v if cb then cb() end end }), t, k)
    e.cb = cb -- keybinds and floating buttons call it after they flip the setting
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
function Perf.fbToggle(tab, id) -- "Floating button" at the end of a feature tab (off by default)
    tab:CreateSection({ name = "Floating button" })
    toggle(tab, "Floating button (draggable, phone friendly)", S, "fb_" .. id, function() Perf.Fb.update() end)
end

-- after "Use config" in the Config tab: refresh everything that depends on settings
function Cfg.post()
    Social.refreshNames()
    S.vibe = false
    dancer = false
    sound:Stop()
    sound.Volume = S.vol / 100
    ver += 1
    buildXH()
    if S.mmHL then mmWarned = false mmRefresh() mmApply(true) else mmClear() end
    if S.bots then scanBots() else clearBots() end
    Perf.apply()
    pcall(Perf.Fb.update)
    pcall(Perf.Kb.refresh)
end
-- push the current settings into every Rayfield element
function Cfg.sync()
    for _, e in ipairs(Cfg.elems) do
        pcall(function()
            local v = e.t[e.k]
            if e.alphaKey then e.el:Set(v, e.t[e.alphaKey]) else e.el:Set(v) end
        end)
    end
    Aim.syncTeams()
end

Social.refreshNames()

do -- (inside a block so the script stays under Lua's local-variable limit)
------------------------------------------------------------------ Claude UI Lib (replaces Rayfield)
-- Put ClaudeUILib.lua in your executor's workspace folder, or host it and edit the link below.
local CLAUDE_UI_URL = "https://raw.githubusercontent.com/Shedeggsky/Claude-ESP/main/ClaudeUILib.lua"
local ClaudeUI
do
    local ok, lib = pcall(function()
        if readfile and isfile and isfile("ClaudeUILib.lua") then return loadstring(readfile("ClaudeUILib.lua"))() end
    end)
    if not (ok and lib) then
        ok, lib = pcall(function() return loadstring(game:HttpGet(CLAUDE_UI_URL))() end)
    end
    assert(ok and lib, "Claude UI Lib could not be loaded (put ClaudeUILib.lua in your workspace folder)")
    ClaudeUI = lib
end
ClaudeUI:AddTheme("Ember", {
    Background = Color3.fromRGB(18, 14, 13), Surface = Color3.fromRGB(30, 23, 21), Surface2 = Color3.fromRGB(46, 35, 31),
    Accent = ORANGE, Accent2 = Color3.fromRGB(255, 176, 120), Text = Color3.fromRGB(245, 238, 234),
    SubText = Color3.fromRGB(166, 146, 138), Stroke = Color3.fromRGB(66, 50, 44),
})

-- small adapter: keeps the Rayfield-style calls used below (CreateTab / CreateSection / CreateToggle ...)
local Lib = ClaudeUI:CreateWindow({
    Title = "Claude ESP", Subtitle = Cfg.cur and ("Config: " .. Cfg.cur) or "New config",
    Description = "ESP, aim assist, Clawd and music", Style = "Haiku", Theme = "Ember",
    Size = UDim2.fromOffset(680, 440), Home = false, Notify = false, SettingsName = "UI Settings",
})
local Proxy = {}
Proxy.__index = Proxy
local function newProxy(tab) return setmetatable({ tab = tab, target = tab }, Proxy) end
function Proxy:CreateSection(o) self.target = self.tab:AddSection(o.name or "") end
function Proxy:CreateGroup() return self end
function Proxy:CreateButton(o) self.target:AddButton({ Name = o.name, Callback = o.callback }) return { Set = function() end } end
function Proxy:CreateToggle(o)
    local el = self.target:AddToggle({ Name = o.name, Default = o.value == true, Callback = o.callback })
    return { Set = function(_, v) el:Set(v, true) end }
end
function Proxy:CreateSlider(o)
    local el = self.target:AddSlider({ Name = o.name, Min = o.range[1], Max = o.range[2], Increment = o.increment or 1,
        Default = o.value, Suffix = o.suffix, Callback = o.callback })
    return { Set = function(_, v) el:Set(v, true) end }
end
function Proxy:CreateColorPicker(o)
    local el = self.target:AddColorPicker({ Name = o.name, Default = o.color, Callback = o.callback })
    return { Set = function(_, c) if typeof(c) == "Color3" then el:Set(c, true) end end }
end
function Proxy:CreateDropdown(o)
    local el = self.target:AddDropdown({ Name = o.name, Options = o.options or {}, Default = o.value, Callback = o.callback })
    return {
        Set = function(_, v) el:Set(v, true) end,
        Refresh = function(_, opts) el:SetOptions(opts) end,
    }
end
function Proxy:CreateInput(o)
    local el = self.target:AddInput({ Name = o.name, Placeholder = o.placeholder, Default = o.value or "", Callback = o.callback, Width = 170 })
    return { Set = function(_, v) el:Set(v == nil and "" or v, true) end }
end

window = {}
function window:CreateTab(o) return newProxy(Lib:CreateTab(o.name, o.icon == "settings-2" and "settings" or o.icon)) end
function window:CreateSection() end -- sidebar headings aren't used by Claude UI Lib
function window:Notify(o) Lib:Notify({ Title = o.title, Content = o.content, Duration = o.duration }) end
function window:Unload() Lib:Destroy() end
end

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
slider(bx, "Max distance", S, "boxMax", 50, 10000, " studs")
toggle(bx, "Wall check (hide players behind walls)", S, "boxWall")
Perf.fbToggle(bx, "boxes")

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
slider(tr, "Max distance", S, "trDist", 50, 10000, " studs")
slider(tr, "Max players (closest first)", S, "trMax", 1, 50, "")
toggle(tr, "Wall check (hide players behind walls)", S, "trWall")
Perf.fbToggle(tr, "tracers")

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
toggle(nm, "Show the item they're holding", S, "nameTool")
toggle(nm, "Hide my friends from the ESP", S, "hideFriendsEsp")
toggle(nm, "Text outline", S, "nameStroke")
slider(nm, "Max distance", S, "nameMax", 50, 10000, " studs")
nm:CreateSection({ name = "Teams" })
toggle(nm, "Show team name", S, "nameTeam")
toggle(nm, "Color names by team", S, "nameTeamColor")
Perf.fbToggle(nm, "names")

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
slider(hp, "Max distance", S, "hpMax", 50, 10000, " studs")
Perf.fbToggle(hp, "health")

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
slider(cm, "Max distance", S, "chamsMax", 50, 10000, " studs")
toggle(cm, "Wall check (hide players behind walls)", S, "chamsWall")
Perf.fbToggle(cm, "chams")

-- Skeleton
do
    local sk = window:CreateTab({ name = "Skeleton" })
    sk:CreateSection({ name = "Skeleton" })
    toggle(sk, "Skeleton", S, "skeleton")
    color(sk, "Color", S, "skColor")
    slider(sk, "Line thickness", S, "skThick", 1, 4, "px")
    slider(sk, "Opacity", S, "skOp", 10, 100, "%")
    slider(sk, "Max distance", S, "skMax", 50, 10000, " studs")
    toggle(sk, "Only when I can see them (wall check)", S, "skWall")
    Perf.fbToggle(sk, "skeleton")
end

-- Friends
do
    local fr = window:CreateTab({ name = "Friends" })
    fr:CreateSection({ name = "Friend highlights" })
    toggle(fr, "Highlight my Roblox friends", S, "friendHL")
    color(fr, "Friend color", S, "friendColor")
    toggle(fr, "Add a [Friend] tag to their name", S, "friendTag")
    toggle(fr, "Friend color wins over MM2 role colors", S, "friendOver")
    fr:CreateSection({ name = "Custom list" })
    local inp = fr:CreateInput({ name = "Highlight these players too (name or name=FF0000)",
        placeholder = "Bob=FF0000, Alice, Sam=00AAFF", value = S.friendNames,
        callback = function(text) S.friendNames = tostring(text) Social.refreshHL() end })
    Cfg.reg("input", inp, S, "friendNames")
    Perf.fbToggle(fr, "friend")
end

-- Arrows
local ar = window:CreateTab({ name = "Arrows" })
ar:CreateSection({ name = "Off-screen arrows" })
toggle(ar, "Arrows to players you can't see", S, "arrows")
slider(ar, "Max arrows (closest first)", S, "arrowMax", 1, 15, "")
slider(ar, "Max distance", S, "arrowDist", 50, 3000, " studs")
slider(ar, "Arrow size", S, "arrowSize", 14, 60, "px")
slider(ar, "Distance from the screen edge", S, "arrowRing", 20, 200, "px")
slider(ar, "Opacity", S, "arrowOp", 10, 100, "%")
color(ar, "Color", S, "arrowColor")
Perf.fbToggle(ar, "arrows")

-- Bots
local bt = window:CreateTab({ name = "Bots" })
bt:CreateSection({ name = "Bots (NPCs)" })
toggle(bt, "Detect bots", S, "bots", function()
    if S.bots then scanBots() else clearBots() end
end)
color(bt, "Bot color", S, "botColor")
slider(bt, "Max bots shown (closest first)", S, "botMax", 1, 50, "")
toggle(bt, "Tag names with [BOT]", S, "botTag")
Perf.fbToggle(bt, "bots")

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
toggle(mm, "Label on the gun", S, "gunLabel", function() Mm2.gunStyle() end)
toggle(mm, "Arrow to the gun (when it's off screen)", S, "gunArrow")
color(mm, "Gun fill color", S, "gunFill", function() Mm2.gunStyle() end)
color(mm, "Gun outline color", S, "gunOutline", function() Mm2.gunStyle() end)
slider(mm, "Gun fill opacity", S, "gunFillOp", 0, 100, "%", function() Mm2.gunStyle() end)
slider(mm, "Gun outline opacity", S, "gunOutOp", 0, 100, "%", function() Mm2.gunStyle() end)
mm:CreateSection({ name = "Game detection" })
toggle(mm, "Force MM2 mode (private servers / copies)", S, "mmForce")
mm:CreateButton({ name = "Check game detection", callback = function()
    notify("MM2 detection", (Mm2.inGame() and "MM2 detected" or "Not MM2") .. "  |  place " .. game.PlaceId .. "  |  game " .. game.GameId)
end })

Perf.fbToggle(mm, "mm2")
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

Perf.fbToggle(ch, "cross")
window:CreateSection({ name = "Aim" })

-- Aim Assist
do
    local at = window:CreateTab({ name = "Aim Assist" })
    at:CreateSection({ name = "Aim assist" })
    toggle(at, "Aim assist", S, "aim")
    dropdown(at, "Aim mode", { "Toggle", "Hold" }, S, "aimMode")
    dropdown(at, "Hold input (Hold mode)", { "Aim button", "Right mouse", "Either" }, S, "aimHoldInput")
    dropdown(at, "Aim at", { "Head", "Torso", "HumanoidRootPart" }, S, "aimPart")
    dropdown(at, "Target priority", { "Closest to crosshair", "Closest distance", "Lowest health" }, S, "aimPriority")
    slider(at, "Strength (100 = hard lock)", S, "aimStrength", 1, 100, "%")
    slider(at, "Max distance", S, "aimDist", 20, 3000, " studs")
    toggle(at, "Wall Check (ignores players behind walls)", S, "aimWall")
    toggle(at, "Team Check (ignores teammates)", S, "aimTeam")
    toggle(at, "Ignore my Roblox friends", S, "ignoreFriends")
    local ign = at:CreateInput({ name = "Ignore list (names, comma separated)", placeholder = "name1, name2", value = S.ignoreNames,
        callback = function(text) S.ignoreNames = tostring(text) Social.refreshNames() end })
    Cfg.reg("input", ign, S, "ignoreNames")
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
    at:CreateSection({ name = "Skip teams (aim assist + trigger)" })
    Aim.tab = at
    for _, t in ipairs(Aim.teamList()) do Aim.addTeamToggle(t) end
    at:CreateButton({ name = "Refresh the team list", callback = function()
        local list = Aim.teamList()
        for _, t in ipairs(list) do Aim.addTeamToggle(t) end
        local my = lp.Team
        notify("Teams", (my and ("You're on " .. my.Name .. ". ") or "You're not on a team. ") .. #list .. " team(s) found.")
    end })
    pcall(function() -- teams that get created later show up by themselves
        conns[#conns + 1] = game:GetService("Teams").ChildAdded:Connect(function(c)
            if c:IsA("Team") then Aim.addTeamToggle(c) end
        end)
    end)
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
toggle(ct, "React to lag", S, "lagReact")
toggle(ct, "Break reminders", S, "reminder")
slider(ct, "Remind me every", S, "reminderMin", 5, 120, "min")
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
toggle(mt, "Shuffle", M, "shuffle")
toggle(mt, "Repeat the same song", M, "repeatOne")
toggle(mt, "Lower the volume when someone is behind you", S, "duck")
slider(mt, "Volume while ducked", S, "duckPct", 5, 80, "%")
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
toggle(mt, "Move it by dragging", S, "mpFree")
mt:CreateButton({ name = "Reset position", callback = function() S.mpX, S.mpY = 0.7, 0.08 end })
dropdown(mt, "Corner (when not dragging)", { "Top right", "Top left", "Bottom right", "Bottom left" }, S, "mpCorner")
slider(mt, "Opacity", S, "mpOp", 20, 100, "%")
slider(mt, "Size", S, "mpScale", 60, 160, "%")
slider(mt, "Margin from edge", S, "mpMargin", 0, 80, "px")
slider(mt, "Roundness", S, "mpRound", 0, 24, "px")
toggle(mt, "Border", S, "mpBorder")
color(mt, "Border color", S, "mpBorderColor")
toggle(mt, "Song title", S, "mpShowTitle")
slider(mt, "Title size", S, "mpTitleSize", 9, 20, "px")
toggle(mt, "Time", S, "mpTime")
toggle(mt, "Progress bar", S, "mpBar")
slider(mt, "Bar thickness", S, "mpBarH", 2, 12, "px")
toggle(mt, "Tap the bar to seek", S, "mpSeek")
toggle(mt, "Buttons (prev / play / next)", S, "mpShowButtons")
toggle(mt, "Volume slider", S, "mpVolBar")
toggle(mt, "Hide when nothing is playing", S, "mpHide")
color(mt, "Background", S, "mpBg")
color(mt, "Accent (buttons + bars)", S, "mpAccent")
color(mt, "Text", S, "mpText")
mt:CreateSection({ name = "Visualizer" })
toggle(mt, "Visualizer", S, "visOn")
dropdown(mt, "Placement", { "Mini player", "Screen bottom" }, S, "visPlace")
dropdown(mt, "Style", { "Bars", "Mirrored", "Dots" }, S, "visStyle")
dropdown(mt, "Colors", { "Accent", "Rainbow", "Gradient" }, S, "visColor")
slider(mt, "Number of bars", S, "visBars", 8, 48, "")
slider(mt, "Height", S, "visH", 16, 140, "px")
slider(mt, "Gap between bars", S, "visGap", 0, 8, "px")
slider(mt, "Sensitivity", S, "visSens", 20, 300, "%")
slider(mt, "Smoothness", S, "visSmooth", 0, 95, "%")
slider(mt, "Opacity", S, "visOp", 10, 100, "%")
for _, e in ipairs(Cfg.elems) do
    if e.t == S and e.k == "vibe" then Mini.vibeEl = e.el end
    if e.t == S and e.k == "vol" then Mini.volEl = e.el end
end

window:CreateSection({ name = "Universal" })

-- Universal: these controls are NOT in any config and never saved. Every session starts at the game's own values.
do
    local ut = window:CreateTab({ name = "Universal", icon = "settings-2" })
    local o = Uni.orig
    local sliders = {}

    ut:CreateSection({ name = "Character (not saved)" })
    sliders.speed = ut:CreateSlider({ name = "WalkSpeed", range = { 0, 100 }, value = math.clamp(o.speed, 0, 100),
        callback = function(v)
            if not Uni.armed then return end
            Uni.speed = v
            Uni.apply()
        end })
    sliders.jump = ut:CreateSlider({ name = "JumpPower", range = { 0, 200 }, value = math.clamp(o.jump, 0, 200),
        callback = function(v)
            if not Uni.armed then return end
            Uni.jump = v
            Uni.apply()
        end })
    sliders.grav = ut:CreateSlider({ name = "Gravity", range = { 0, 400 }, value = math.clamp(o.grav, 0, 400),
        callback = function(v)
            if not Uni.armed then return end
            workspace.Gravity = v
        end })
    sliders.fov = ut:CreateSlider({ name = "Camera FOV", range = { 70, 120 }, value = math.clamp(o.fov, 70, 120),
        callback = function(v)
            if not Uni.armed then return end
            Uni.fov = v
            local cam = workspace.CurrentCamera
            if cam then cam.FieldOfView = v end
        end })
    ut:CreateButton({ name = "Reset everything to the game's defaults", callback = function()
        Uni.armed = false
        Uni.restore()
        for k, el in pairs(sliders) do
            pcall(function() el:Set(math.clamp(({ speed = o.speed, jump = o.jump, grav = o.grav, fov = o.fov })[k], 0, 400)) end)
        end
        Uni.armed = true
        notify("Universal", "Back to the game's own values.")
    end })

    ut:CreateSection({ name = "FE Scripts" })
    local fe = ut:CreateGroup({ direction = "column" })
    fe:CreateButton({ name = "Infinite Yield", callback = function()
        Uni.run("Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
    end })
    fe:CreateButton({ name = "Reviz Admin", callback = function()
        Uni.run("Reviz Admin", "https://gist.githubusercontent.com/princemiguel1234/af2a4841416e2aa41cce2017a14f2fff/raw/471718ec692954af5028cb8f922f00c66afd954d/Reviz%20Admin%20V2")
    end })
    fe:CreateButton({ name = "Cobalt", callback = function()
        Uni.run("Cobalt", "https://raw.githubusercontent.com/Wortexios/CobaltSpy/refs/heads/main/Cobalt")
    end })

    ut:CreateSection({ name = "Dev tools" })
    local dev = ut:CreateGroup({ direction = "column" })
    dev:CreateButton({ name = "SimpleSpy (remote spy)", callback = function()
        Uni.run("SimpleSpy", "https://github.com/exxtremestuffs/SimpleSpySource/raw/master/SimpleSpy.lua")
    end })
    dev:CreateButton({ name = "Dex Explorer", callback = function()
        Uni.run("Dex Explorer", "https://raw.githubusercontent.com/Jko-Scripts/JkoDex/main/Source.luau")
    end })

    ut:CreateSection({ name = "Others" })
    local oth = ut:CreateGroup({ direction = "column" })
    oth:CreateButton({ name = "Executor Test", callback = function()
        Uni.run("Executor Test", "https://raw.githubusercontent.com/GmilerlolYT/ExecutorTester/refs/heads/main/Hi")
    end })

    task.delay(1, function() Uni.armed = true end) -- sliders only act once you move them
end

window:CreateSection({ name = "General" })

-- Performance
do
    local pt = window:CreateTab({ name = "Performance" })
    pt:CreateSection({ name = "Performance mode" })
    toggle(pt, "Performance mode (big FPS boost)", S, "perfMode", Perf.apply)
    toggle(pt, "Also lower graphics (shadows, effects, particles)", S, "perfGfx", Perf.apply)
    pt:CreateButton({ name = "Load the Performance config", callback = function()
        local keep = S.binds
        Cfg.apply(Cfg.PERFD)
        S.binds = keep
        Cfg.post()
        Cfg.sync()
        notify("Config loaded", Cfg.PERF)
    end })
    Perf.fbToggle(pt, "perf")
end

-- Keybinds
do
    local Kb = Perf.Kb
    local kt = window:CreateTab({ name = "Keybinds" })
    local names = {}
    for _, f in ipairs(Perf.feats) do names[#names + 1] = f.name end
    Kb.f = names[1]
    local mods = { "None" }
    for _, k in ipairs(Kb.KEYS) do mods[#mods + 1] = k end

    kt:CreateSection({ name = "Create a keybind" })
    kt:CreateDropdown({ name = "Feature to toggle", options = names, value = Kb.f, callback = function(v) Kb.f = v end })
    Kb.ddKey = kt:CreateDropdown({ name = "Key", options = Kb.KEYS, value = Kb.key, callback = function(v) Kb.key = v end })
    Kb.ddMod = kt:CreateDropdown({ name = "Combine with another key (optional, e.g. F3 + E)", options = mods, value = Kb.mod,
        callback = function(v) Kb.mod = v end })
    kt:CreateDropdown({ name = "Action", options = { "Toggle", "Turn on", "Turn off" }, value = Kb.act,
        callback = function(v) Kb.act = v end })
    kt:CreateButton({ name = "Record the key (press it on your keyboard)", callback = function() Kb.record("key") end })
    kt:CreateButton({ name = "Record the combine-with key", callback = function() Kb.record("mod") end })
    kt:CreateButton({ name = "Create keybind", callback = Kb.create })

    kt:CreateSection({ name = "Your keybinds" })
    kt:CreateInput({ name = "Search your keybinds", placeholder = "type to filter", value = "",
        callback = function(text) Kb.search = tostring(text):lower() Kb.refresh() end })
    Kb.dd = kt:CreateDropdown({ name = "Keybinds", options = { "(no keybinds yet)" }, value = "(no keybinds yet)",
        callback = function(v) Kb.sel = Kb.map[v] and v or nil end })
    kt:CreateButton({ name = "Delete selected keybind", callback = Kb.delete })
    Kb.refresh()
end

-- Config
do
    local cf = window:CreateTab({ name = "Config" })
    local sel = Cfg.cur or Cfg.BUILTIN
    local dd, defTg, profTg
    local syncing = false
    local function syncDef() -- keep the toggles in step with the selected config
        syncing = true
        if defTg then pcall(function() defTg:Set(Cfg.getDefault() == sel) end) end
        if profTg then pcall(function() profTg:Set(Cfg.getProfile() == sel) end) end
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

    syncing = true
    profTg = cf:CreateToggle({ name = "Use this config for this game", value = (Cfg.getProfile() == sel),
        callback = function(v)
            if syncing then return end
            if v then
                if Cfg.setProfile(sel) then
                    notify("Game profile", sel .. " will load automatically in this game.")
                else
                    notify("Game profile", "Saving isn't supported by this executor.")
                end
            else
                Cfg.setProfile(nil)
                notify("Game profile", "This game goes back to the default / menu.")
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
        if Cfg.isBuiltin(sel) then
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
toggle(st, "Show myself (ESP on your own character)", S, "showSelf")
slider(st, "ESP refresh rate (0 = every frame)", S, "refresh", 0, 500, "ms")
slider(st, "Wall-check rate (higher = lighter)", S, "wallRate", 30, 500, "ms")
st:CreateSection({ name = "Drawing library" })
toggle(st, "Draw the ESP with the Drawing library (chams stay highlights)", S, "useDrawing", function()
    if S.useDrawing and not Perf.D.ok() then
        S.useDrawing = false
        notify("Drawing library", "This executor has no Drawing library, so the normal ESP stays on.")
        for _, e in ipairs(Cfg.elems) do
            if e.k == "useDrawing" then pcall(function() e.el:Set(false) end) end
        end
    end
end)
st:CreateSection({ name = "Floating buttons" })
toggle(st, "Hide all floating buttons", S, "fbHide", function() Perf.Fb.update() end)
toggle(st, "Lock floating buttons (no accidental drags)", S, "fbLock")
slider(st, "Button size", S, "fbSize", 36, 110, "px", function() Perf.Fb.update() end)
slider(st, "Button opacity", S, "fbOp", 20, 100, "%", function() Perf.Fb.update() end)
st:CreateButton({ name = "Reset floating button positions", callback = function()
    local n = 0
    for _, f in ipairs(Perf.feats) do
        if not f.nofb then
            S["fbx_" .. f.id], S["fby_" .. f.id] = 0.93, 0.14 + 0.065 * n
            n += 1
        end
    end
    Perf.Fb.update()
end })
toggle(st, "Auto performance mode (eases the ESP and snow when FPS is low)", S, "autoPerf")
slider(st, "Low FPS means below", S, "perfFps", 10, 60, "fps")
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
st:CreateSection({ name = "Updates" })
toggle(st, "Check for updates on load", S, "updateCheck")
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
    pcall(Uni.restore)
    pcall(Mm2.gunOff)
    Mini.gui:Destroy()
    Props.gui:Destroy()
    Props.front:Destroy()
    pcall(function() RS:UnbindFromRenderStep("ClaudeESP_Aim") end)
    pcall(function() S.perfMode = false Perf.applyGfx() end)
    Perf.Fb.gui:Destroy()
    gui:Destroy()
    window:Unload()
end })

Perf.apply()
Perf.Fb.update()

if Cfg.auto and Cfg.cur then
    if Cfg.byProfile then
        notify("Game profile loaded", Cfg.cur .. ". Turn off 'Use this config for this game' in the Config tab to change it.")
    else
        notify("Default config loaded", Cfg.cur .. ". Turn off 'Use as default config' in the Config tab to see the menu again.")
    end
end

-- update check: reads a tiny version.txt from the GitHub repo (see the README)
Cfg.VERSION = "6.0"
if S.updateCheck then
    task.spawn(function()
        local ok, txt = pcall(function()
            return game:HttpGet("https://raw.githubusercontent.com/Shedeggsky/Claude-ESP/main/version.txt")
        end)
        if not ok or type(txt) ~= "string" then return end
        local function parse(v)
            local t = {}
            for n in tostring(v):gmatch("%d+") do t[#t + 1] = tonumber(n) end
            return t
        end
        local a, b = parse(txt), parse(Cfg.VERSION)
        for i = 1, math.max(#a, #b) do
            local x, y = a[i] or 0, b[i] or 0
            if x ~= y then
                if x > y then
                    local latest = (txt:gsub("%s+", ""))
                    notify("Update available", "Claude ESP " .. latest .. " is out (you have " .. Cfg.VERSION .. "). Get it from the GitHub repo.")
                end
                return
            end
        end
    end)
end
