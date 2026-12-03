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
    boxFillOp = 15, boxWidth = 55, boxMax = 600, boxOp = 80, boxTeam = false, boxWall = false,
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

------------------------------------------------------------------ configs (chosen on startup with Orion)
local Cfg = { cur = nil, BUILTIN = "MM2 (built-in)", DIR = "ClaudeESP/Configs", elems = {} }
Cfg.MM2 = { S = { mm2 = true, mmHL = true, mmHideDead = true, boxes = true, names = true,
    health = true, tracers = true, chams = false }, X = {}, M = {} }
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
    return true, n
end
function Cfg.delete(name)
    if name == Cfg.BUILTIN then return false, "The built-in config can't be deleted." end
    if not (delfile and Cfg.exists(name)) then return false, "Delete isn't supported here." end
    pcall(delfile, Cfg.path(name))
    if Cfg.cur == name then Cfg.cur = nil end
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
    dd = tab:AddDropdown({ Name = "Config", Default = Cfg.BUILTIN, Options = Cfg.options(),
        Callback = function(v) sel = v end })
    local function refresh(name)
        sel = name
        dd:Refresh(Cfg.options(), true)
        dd:Set(name)
    end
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
    local choice = Cfg.choose()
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

local songs = { { name = "Clawd vibes", id = "rbxassetid://101281269050449" } }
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

local function playSong()
    local s = songs[songIdx]
    if not s then return end
    sound:Stop()
    sound.SoundId = s.id
    sound:Play()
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

conns[#conns + 1] = sound.Ended:Connect(function()
    if S.vibe and M.autoNext then
        songIdx = songIdx % #songs + 1
        if songDD then songDD:Set(songs[songIdx].name, true) end
        playSong()
    end
end)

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
    if X.mode == "Center" then xh.Position = UDim2.fromScale(0.5, 0.5) end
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
    local pt = X.mode == "Follow cursor" and UIS:GetMouseLocation() or cam.ViewportSize / 2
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
    local low = state == "sit" or state == "sleep"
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
local grabStart, pointer = Vector2.new(), Vector2.new()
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

conns[#conns + 1] = UIS.InputBegan:Connect(function() lastInput = tick() end)
conns[#conns + 1] = petBtn.InputBegan:Connect(function(i)
    if isPress(i) then
        grabbing, grabMoved = true, false
        pointer = ptr(i)
        grabStart = pointer
    end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
    lastInput = tick()
    if grabbing and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
        pointer = ptr(i)
        if S.grab and (pointer - grabStart).Magnitude > 6 then grabMoved = true end
    end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
    if grabbing and isPress(i) then
        grabbing = false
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

local function clawdTick(dt, now)
    cl.Visible = S.cShow
    if not S.cShow then return end
    local right = S.corner == "Bottom right"
    local vs = workspace.CurrentCamera.ViewportSize
    local w, h = CW * S.cSize, CH * S.cSize
    local state, frame, text = "idle", 1, nil

    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        if lastHp and S.react and hum.Health < lastHp - 0.5 then hurtUntil = now + 0.7 end
        lastHp = hum.Health
    end

    if grabbing and grabMoved then
        state, text, frame = "grab", "Hey!", math.floor(now / 0.12) % 2 + 1
        posX = right and (vs.X - pointer.X - w / 2) or (pointer.X - w / 2)
        posX = math.clamp(posX, 0, math.max(vs.X - w, 0))
        posY = math.clamp((vs.Y - S.margin) - (pointer.Y + h), 0, math.max(vs.Y - h, 0))
        vy = 0
    elseif falling then
        state, text, frame = "fall", "Wheee!", math.floor(now / 0.12) % 2 + 1
        vy += S.gravity * dt
        posY -= vy * dt
        if posY <= 0 then
            posY = 0
            if S.bounce and not bounced and vy > 350 and fallFrom > 30 then
                vy, bounced = -vy * 0.3, true
            else
                falling, vy = false, 0
                if fallFrom > 30 then landUntil = now + 0.5 end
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
    elseif hitPlayer and S.point then
        state, text = "point", "Target: " .. hitPlayer.DisplayName .. " (" .. math.floor(hitDist) .. ")"
    elseif S.vibe then
        if dancer then state, frame = "dance", math.floor(now * 4) % 4 + 1 else state = "sit" end
        if now < danceMsgUntil then
            text = "Dance mode unlocked!"
        else
            text = songs[songIdx] and ("♪ " .. songs[songIdx].name) or nil
        end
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
            posX += walkDir * WALK_SPEED * dt
            if posX <= lo then posX, walkDir = lo, 1 elseif posX >= hi then posX, walkDir = hi, -1 end
            state, frame = "walk", math.floor(now / 0.2) % 2 + 1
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
    if state == "sit" or state == "happy" or state == "sleep" or state == "dance" then eyes = "squint"
    elseif state == "hurt" then eyes = "shut"
    elseif S.blink and now % 4 < 0.15 then eyes = "shut" end

    local hat = S.hat
    if hat == "Auto" then
        if (state == "sit" or state == "dance") and sound.IsPlaying then hat = "Headphones"
        elseif S.santa then hat = "Santa hat"
        else hat = "None" end
    end

    render(state, frame, state == "point" and not right, eyes, hat)

    local bob = (S.bob and (state == "idle" or state == "sit")) and math.sin(now * 3) * 1.5 or 0
    local jit = (state == "alert" or state == "hurt") and math.random(-1, 1) or 0
    local sway = state == "dance" and math.sin(now * 8) * 3 or 0
    local hop = 0
    if state == "happy" then hop = -math.abs(math.sin((petUntil - now) * 10)) * 6
    elseif state == "dance" then hop = -math.abs(math.sin(now * 8)) * 5 end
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
        fpsLbl.Text = "FPS: " .. math.floor(fpsFrames / fpsT + 0.5)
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
    if mmBusy or not (S.mm2 or S.mmHL) then return end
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
    elseif S.origin == "Mouse" then origin = UIS:GetMouseLocation()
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
                    and not Players:GetPlayerFromCharacter(m) then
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
            local cf, size = ch:GetBoundingBox()
            local up = Vector3.new(0, size.Y / 2, 0)
            local top = cam:WorldToViewportPoint(cf.Position + up)
            local bot = cam:WorldToViewportPoint(cf.Position - up)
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

------------------------------------------------------------------ main loop
local acc, mmAcc = 0, 0
conns[#conns + 1] = RS.RenderStepped:Connect(function(dt)
    local now = tick()
    if X.mode == "Follow cursor" then
        local m = UIS:GetMouseLocation()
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
    placeholder = "101281269050449|My song",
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

window:CreateSection({ name = "General" })

-- Config
do
    local cf = window:CreateTab({ name = "Config" })
    local sel = Cfg.cur or Cfg.BUILTIN
    local dd
    local function refresh(name)
        sel = name
        dd:Refresh(Cfg.options())
        dd:Set(name, true)
    end

    cf:CreateSection({ name = "Config" })
    dd = cf:CreateDropdown({ name = "Config", options = Cfg.options(), value = sel,
        callback = function(v) sel = v end })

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
    gui:Destroy()
    window:Unload()
end })
