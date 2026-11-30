local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local lp = Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()
local ORANGE = Color3.fromRGB(217, 119, 87)
local RED, GREEN = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0)
local WALK_SPEED, WALK_RANGE = 40, 240

local S = {
    -- boxes
    boxes = true, boxColor = ORANGE, boxThick = 2, boxStyle = "Full", boxFill = false,
    boxFillOp = 20, boxWidth = 55, boxMax = 1000,
    -- tracers
    tracers = true, tracerColor = Color3.new(1, 1, 1), trThick = 1, trDist = 1000, trMax = 10,
    trOpacity = 100, trMode = "Solid", trFade = false, origin = "Bottom", trTarget = "Torso",
    -- names
    names = true, nameColor = Color3.new(1, 1, 1), nameSize = 13, nameShowDist = false,
    nameDisplay = true, namePos = "Above box", nameMax = 1000, nameStroke = true,
    -- health
    health = true, hpPos = "Left", hpWidth = 3, hpMode = "Gradient", hpColor = GREEN,
    hpNum = false, hpMax = 1000,
    -- chams
    chams = false, chamsColor = ORANGE, chamsOutline = Color3.new(1, 1, 1), chamsFill = 50,
    chamsOutOp = 100, chamsThru = true, chamsMax = 1000,
    -- general
    refresh = 0, saveOn = false, vol = 50, songName = "",
    alert = true, alertDist = 40, alertHold = 2, alertRepeat = 5, alertDuration = 4,
    -- clawd
    cShow = true, vibe = false, walk = true, point = true, bubbles = true, bob = true,
    pet = true, grab = true, bounce = true, gravity = 2200, greet = true, react = true,
    blink = true, sleep = true, sleepAfter = 30, chatter = true, quipEvery = 25, hat = "Auto",
    cSize = 4, cOpacity = 100, cColor = ORANGE, corner = "Bottom right", margin = 14, hitDist = 1000,
}
local X = {
    on = true, mode = "Center", color = Color3.fromRGB(0, 255, 0), alpha = 1,
    size = 8, gap = 4, thick = 2, dot = true, outline = true,
    brackets = true, bracketSize = 14, hitColor = Color3.fromRGB(255, 60, 60), recolor = false,
}
local M = { autoNext = true }

local window, songDD
local conns = {}
local dirty = false
local function markDirty() dirty = true end

------------------------------------------------------------------ saving
local DIR, SONGS, SETTINGS = "ClaudeESP", "ClaudeESP/songs.json", "ClaudeESP/settings.json"

pcall(function()
    if makefolder and isfolder then
        if not isfolder(DIR) then makefolder(DIR) end
        if not isfolder(DIR .. "/Songs") then makefolder(DIR .. "/Songs") end
    end
end)

local function ser(t)
    local o = {}
    for k, v in pairs(t) do
        if typeof(v) == "Color3" then o[k] = { r = v.R, g = v.G, b = v.B }
        elseif type(v) ~= "function" then o[k] = v end
    end
    return o
end
local function de(dst, src)
    for k, v in pairs(src) do
        local cur = dst[k]
        if cur ~= nil then
            if typeof(cur) == "Color3" and type(v) == "table" then dst[k] = Color3.new(v.r, v.g, v.b)
            elseif type(cur) == type(v) then dst[k] = v end
        end
    end
end

local function saveSettings()
    local d = { S = ser(S), X = ser(X), M = ser(M) }
    d.S.vibe = nil
    pcall(function() writefile(SETTINGS, HttpService:JSONEncode(d)) end)
end

-- settings only load if you turned the save system on before
pcall(function()
    if isfile and isfile(SETTINGS) then
        local d = HttpService:JSONDecode(readfile(SETTINGS))
        if d.S and d.S.saveOn then
            de(S, d.S) de(X, d.X or {}) de(M, d.M or {})
            S.vibe = false
        end
    end
end)

local function notify(title, content)
    pcall(function() window:Notify({ title = title, content = content, duration = 4 }) end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "ClaudeESP"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 998
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

------------------------------------------------------------------ music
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

-- saved custom songs (always saved)
pcall(function()
    if isfile and isfile(SONGS) then
        for _, s in ipairs(HttpService:JSONDecode(readfile(SONGS))) do
            songs[#songs + 1] = { name = uniqueName(s.name), id = s.id, custom = true }
        end
    end
end)
-- local files: <executor workspace>/ClaudeESP/Songs/*.mp3|ogg|wav
pcall(function()
    if listfiles and getcustomasset and isfolder and isfolder(DIR .. "/Songs") then
        for _, f in ipairs(listfiles(DIR .. "/Songs")) do
            local n = f:match("([^/\\]+)$") or f
            local l = n:lower()
            if l:match("%.mp3$") or l:match("%.ogg$") or l:match("%.wav$") or l:match("%.m4a$") or l:match("%.opus$") then
                songs[#songs + 1] = { name = uniqueName((n:gsub("%.%w+$", ""))), id = getcustomasset(f), file = true }
            end
        end
    end
end)
for i, s in ipairs(songs) do
    if s.name == S.songName then songIdx = i end
end

local function playSong()
    local s = songs[songIdx]
    if not s then return end
    sound:Stop()
    sound.SoundId = s.id
    sound:Play()
    task.delay(6, function()
        if S.vibe and sound.SoundId == s.id and not sound.IsLoaded then
            notify("Song didn't load", "Roblox may block this audio here. Try another id.")
        end
    end)
end

conns[#conns + 1] = sound.Ended:Connect(function()
    if S.vibe and M.autoNext then
        songIdx = songIdx % #songs + 1
        S.songName = songs[songIdx].name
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
local hitState = false

local function applyHit()
    for _, b in ipairs(brackets) do b.Visible = hitState and X.brackets end
    for _, b in ipairs(bars) do
        b.BackgroundColor3 = (hitState and X.recolor) and X.hitColor or X.color
    end
end

local function buildXH()
    xh:ClearAllChildren()
    bars, brackets = {}, {}
    xh.Visible = X.on
    if X.mode == "Center" then xh.Position = UDim2.fromScale(0.5, 0.5) end
    local function piece(w, h, x, y, color, list, outline)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Size = UDim2.fromOffset(w, h)
        f.Position = UDim2.fromOffset(x, y)
        f.BackgroundColor3 = color
        f.BackgroundTransparency = 1 - X.alpha
        f.BorderSizePixel = 0
        if outline then
            local s = Instance.new("UIStroke")
            s.Color = Color3.new(0, 0, 0)
            s.Transparency = 1 - X.alpha
            s.Parent = f
        end
        f.Parent = xh
        list[#list + 1] = f
    end
    local o = X.gap + X.size / 2
    piece(X.thick, X.size, 0, -o, X.color, bars, X.outline)
    piece(X.thick, X.size, 0, o, X.color, bars, X.outline)
    piece(X.size, X.thick, -o, 0, X.color, bars, X.outline)
    piece(X.size, X.thick, o, 0, X.color, bars, X.outline)
    if X.dot then piece(X.thick, X.thick, 0, 0, X.color, bars, X.outline) end
    local B, L = X.bracketSize, 6
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            piece(L, 2, sx * (B - L / 2), sy * B, X.hitColor, brackets, false)
            piece(2, L, sx * B, sy * (B - L / 2), X.hitColor, brackets, false)
        end
    end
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
    if now ~= hitState then hitState = now applyHit() end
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
            elseif state == "walk" and frame == 2 then line = ".#..#.#..#." end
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
    if air then -- dangling legs
        local ln = frame == 1 and ".#.#.#.#.#." or "..#.#.#.#.."
        for c = 1, #ln do
            if ln:sub(c, c) == "#" then list[#list + 1] = { OX + c - 1, OY + 7, "#" } end
        end
    end
    local cx = OX + 5
    local function add(x, y, c) list[#list + 1] = { x, y + dy, c } end
    if hat == "Party hat" then
        add(cx, OY - 4, "y") add(cx, OY - 3, "p")
        for x = cx - 1, cx + 1 do add(x, OY - 2, "p") end
        for x = cx - 2, cx + 2 do add(x, OY - 1, "p") end
    elseif hat == "Crown" then
        for x = cx - 2, cx + 2 do add(x, OY - 1, "y") end
        for _, x in ipairs({ cx - 2, cx, cx + 2 }) do add(x, OY - 2, "y") end
    elseif hat == "Headphones" then
        for x = OX + 2, OX + 8 do add(x, OY - 1, "g") end
        for _, x in ipairs({ OX + 1, OX + 9 }) do
            for y = OY, OY + 2 do add(x, y, "g") end
        end
    end
    if state == "point" then
        list[#list + 1] = { OX - 1, OY + 2, "#" }
        list[#list + 1] = { OX - 2, OY + 1, "#" }
        list[#list + 1] = { OX - 3, OY, "#" }
    elseif state == "alert" then
        list[#list + 1] = { cx, OY - 4, "!" }
        list[#list + 1] = { cx, OY - 3, "!" }
        list[#list + 1] = { cx, OY - 1, "!" }
    end
    return list
end

local function colorOf(c, state)
    if c == "e" then return Color3.fromRGB(25, 25, 25)
    elseif c == "!" then return Color3.fromRGB(255, 220, 0)
    elseif c == "p" then return Color3.fromRGB(190, 90, 255)
    elseif c == "y" then return Color3.fromRGB(255, 200, 60)
    elseif c == "g" then return Color3.fromRGB(70, 70, 80) end
    return state == "hurt" and Color3.fromRGB(255, 90, 90) or S.cColor
end

local function render(state, frame, flip, eyes, hat)
    local key = table.concat({ state, frame, tostring(flip), eyes, hat, ver }, "|")
    if key == curKey then return end
    curKey = key
    sprite:ClearAllChildren()
    local K = S.cSize
    cl.Size = UDim2.fromOffset(CW * K, CH * K)
    for _, p in ipairs(pixels(state, frame, eyes, hat)) do
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.Size = UDim2.fromOffset(K, K)
        f.Position = UDim2.fromOffset((flip and (CW - 1 - p[1]) or p[1]) * K, p[2] * K)
        f.BackgroundColor3 = colorOf(p[3], state)
        f.BackgroundTransparency = 1 - S.cOpacity / 100
        f.Parent = sprite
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
local grabbing, grabMoved, falling, bounced = false, false, false, false
local grabStart, pointer = Vector2.new(), Vector2.new()
local greetUntil = S.greet and tick() + 5 or 0
local quipText, quipUntil, nextQuip = "", 0, tick() + S.quipEvery
local lastInput = tick()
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
            falling, bounced, vy = true, false, 0 -- let go: he falls
            homeX = posX
        elseif S.pet then
            petUntil = tick() + 1.2
        end
        grabMoved = false
    end
end)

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
            if S.bounce and not bounced and vy > 350 then
                vy, bounced = -vy * 0.3, true
            else
                falling, vy = false, 0
                landUntil = now + 0.5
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
        state = "sit"
        text = songs[songIdx] and ("♪ " .. songs[songIdx].name) or nil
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

    -- idle chatter / greeting
    if S.chatter and (state == "idle" or state == "walk") and now >= nextQuip then
        quipText = QUIPS[math.random(#QUIPS)]
        quipUntil = now + 4
        nextQuip = now + S.quipEvery * (0.8 + math.random() * 0.4)
    end
    if not text then
        if now < greetUntil then text = "Hi! I'm Clawd."
        elseif now < quipUntil then text = quipText end
    end

    local eyes = "open"
    if state == "sit" or state == "happy" or state == "sleep" then eyes = "squint"
    elseif state == "hurt" then eyes = "shut"
    elseif S.blink and now % 4 < 0.15 then eyes = "shut" end

    local hat = S.hat
    if hat == "Auto" then
        hat = (state == "sit" and sound.IsPlaying) and "Headphones" or "None"
    end

    render(state, frame, state == "point" and not right, eyes, hat)

    local bob = (S.bob and (state == "idle" or state == "sit")) and math.sin(now * 3) * 1.5 or 0
    local jit = (state == "alert" or state == "hurt") and math.random(-1, 1) or 0
    local hop = state == "happy" and -math.abs(math.sin((petUntil - now) * 10)) * 6 or 0
    cl.AnchorPoint = Vector2.new(right and 1 or 0, 1)
    cl.Position = UDim2.new(right and 1 or 0, (right and -posX or posX) + jit, 1, -(S.margin + posY) + bob + hop)

    bub.AnchorPoint = Vector2.new(right and 1 or 0, 1)
    bub.Position = UDim2.new(right and 1 or 0, 0, 0, -4)
    bub.Visible = S.bubbles and text ~= nil
    if text then bub.Text = text end

    note.Visible = state == "sit" or state == "sleep"
    if note.Visible then
        note.Text = state == "sit" and "♪ ♫" or "z Z z"
        note.Position = UDim2.new(0.5, math.sin(now * 2) * 10 - 20, 0, -22 + math.sin(now * 3) * 3)
    end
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
    o.name.Size = UDim2.fromOffset(240, 16)
    o.name.Font = Enum.Font.GothamBold
    o.name.Visible = false
    o.name.Parent = gui

    o.hbg = Instance.new("Frame")
    o.hbg.BackgroundColor3 = Color3.new(0, 0, 0)
    o.hbg.BackgroundTransparency = 0.3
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
    o.hp.TextStrokeTransparency = 0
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

local function drawBox(o, cx, ty, w, h)
    local style = S.boxStyle
    o.box.Position = UDim2.fromOffset(cx, ty)
    o.box.Size = UDim2.fromOffset(w, h)
    o.box.BackgroundColor3 = S.boxColor
    o.box.BackgroundTransparency = S.boxFill and (1 - S.boxFillOp / 100) or 1
    o.stroke.Enabled = style == "Full"
    o.stroke.Color = S.boxColor
    o.stroke.Thickness = S.boxThick
    o.box.Visible = style == "Full" or S.boxFill
    if style == "Corners" then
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
            f.BackgroundColor3 = S.boxColor
            f.Visible = true
        end
    end
end

local function espUpdate()
    local cam = workspace.CurrentCamera
    local vs = cam.ViewportSize
    local ctr = vs / 2
    local camPos = cam.CFrame.Position
    local origin
    if S.origin == "Center" then origin = ctr
    elseif S.origin == "Mouse" then origin = UIS:GetMouseLocation()
    else origin = Vector2.new(ctr.X, vs.Y) end

    local cand = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp then
            local o = objs[p]
            if not o then o = mk() objs[p] = o end
            hide(o)
            local ch = p.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local root = ch and ch:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.Health > 0 then
                local dist = (root.Position - camPos).Magnitude
                local doBox = S.boxes and dist <= S.boxMax
                local doName = S.names and dist <= S.nameMax
                local doHp = S.health and dist <= S.hpMax

                if S.chams and dist <= S.chamsMax then
                    o.hl.Adornee = ch
                    o.hl.FillColor = S.chamsColor
                    o.hl.OutlineColor = S.chamsOutline
                    o.hl.FillTransparency = 1 - S.chamsFill / 100
                    o.hl.OutlineTransparency = 1 - S.chamsOutOp / 100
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

                        if doBox then drawBox(o, cx, ty, w, h) end

                        if doName then
                            o.name.Text = (S.nameDisplay and p.DisplayName or p.Name)
                                .. (S.nameShowDist and (" [" .. math.floor(dist) .. "]") or "")
                            o.name.TextColor3 = S.nameColor
                            o.name.TextSize = S.nameSize
                            o.name.TextStrokeTransparency = S.nameStroke and 0 or 1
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
                            o.hbg.Position = UDim2.fromOffset(bx, ty)
                            o.hbg.Size = UDim2.fromOffset(bw, h)
                            o.hfill.Size = UDim2.fromScale(1, pct)
                            o.hfill.BackgroundColor3 = S.hpMode == "Solid" and S.hpColor or RED:Lerp(GREEN, pct)
                            o.hbg.Visible = true
                            if S.hpNum then
                                o.hp.Text = tostring(math.floor(hum.Health))
                                o.hp.AnchorPoint = Vector2.new(rightSide and 0 or 1, 0.5)
                                o.hp.Position = UDim2.fromOffset(rightSide and (bx + bw + 2) or (bx - 2), ty + h * (1 - pct))
                                o.hp.Visible = true
                            end
                        end
                    end
                end

                -- tracers: only players in front of you
                if S.tracers and dist <= S.trDist then
                    local tpos
                    if S.trTarget == "Head" then
                        tpos = (ch:FindFirstChild("Head") or root).Position
                    elseif S.trTarget == "Feet" then
                        tpos = root.Position - Vector3.new(0, 3, 0)
                    else
                        tpos = (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or root).Position
                    end
                    local sp = cam:WorldToViewportPoint(tpos)
                    if sp.Z > 0 then cand[#cand + 1] = { o = o, sp = sp, dist = dist, hum = hum } end
                end
            end
        end
    end

    table.sort(cand, function(a, b) return a.dist < b.dist end)
    for i = 1, math.min(#cand, S.trMax) do
        local c = cand[i]
        local pt = Vector2.new(math.clamp(c.sp.X, 0, vs.X), math.clamp(c.sp.Y, 0, vs.Y))
        local d = pt - origin
        local t = math.clamp(c.dist / S.trDist, 0, 1)
        local col = S.tracerColor
        if S.trMode == "Health" then
            col = RED:Lerp(GREEN, math.clamp(c.hum.Health / math.max(c.hum.MaxHealth, 1), 0, 1))
        elseif S.trMode == "Distance" then
            col = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 200, 255), t)
        end
        local op = S.trOpacity / 100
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
local acc, saveAcc = 0, 0
conns[#conns + 1] = RS.RenderStepped:Connect(function(dt)
    local now = tick()
    if X.mode == "Follow cursor" then
        local m = UIS:GetMouseLocation()
        xh.Position = UDim2.fromOffset(m.X, m.Y)
    end
    pcall(hitCheck)
    pcall(behindTick, now)
    pcall(clawdTick, dt, now)
    acc += dt
    if acc >= S.refresh / 1000 then
        acc = 0
        pcall(espUpdate)
    end
    saveAcc += dt
    if saveAcc > 1.5 then
        saveAcc = 0
        if dirty and S.saveOn then dirty = false saveSettings() end
    end
end)
conns[#conns + 1] = Players.PlayerRemoving:Connect(destroyObj)

------------------------------------------------------------------ ui
local function toggle(tab, name, t, k, cb)
    tab:CreateToggle({ name = name, value = t[k],
        callback = function(v) t[k] = v markDirty() if cb then cb() end end })
end
local function slider(tab, name, t, k, lo, hi, suffix, cb)
    tab:CreateSlider({ name = name, range = { lo, hi }, increment = 1, value = t[k], suffix = suffix,
        callback = function(v) t[k] = v markDirty() if cb then cb() end end })
end
local function color(tab, name, t, k, cb)
    tab:CreateColorPicker({ name = name, color = t[k],
        callback = function(c) t[k] = c markDirty() if cb then cb() end end })
end
local function dropdown(tab, name, opts, t, k, cb)
    tab:CreateDropdown({ name = name, options = opts, value = t[k],
        callback = function(v) t[k] = v markDirty() if cb then cb() end end })
end
local function clawdChanged() ver += 1 end

window = Rayfield:CreateWindow({
    name = "Claude ESP",
    subtitle = "Rayfield Gen2",
    theme = "ember",
    sidebarLayout = true,
})

window:CreateSection({ name = "ESP" })

-- Boxes
local bx = window:CreateTab({ name = "Boxes" })
bx:CreateSection({ name = "Boxes" })
toggle(bx, "Boxes", S, "boxes")
dropdown(bx, "Style", { "Full", "Corners" }, S, "boxStyle")
color(bx, "Color", S, "boxColor")
slider(bx, "Thickness", S, "boxThick", 1, 6, "px")
slider(bx, "Width (% of height)", S, "boxWidth", 30, 100, "%")
toggle(bx, "Fill", S, "boxFill")
slider(bx, "Fill opacity", S, "boxFillOp", 5, 100, "%")
slider(bx, "Max distance", S, "boxMax", 50, 5000, " studs")

-- Tracers
local tr = window:CreateTab({ name = "Tracers" })
tr:CreateSection({ name = "Tracers" })
toggle(tr, "Tracers", S, "tracers")
color(tr, "Color (Solid mode)", S, "tracerColor")
dropdown(tr, "Color mode", { "Solid", "Health", "Distance" }, S, "trMode")
dropdown(tr, "Aim at", { "Torso", "Head", "Feet" }, S, "trTarget")
dropdown(tr, "Origin", { "Bottom", "Center", "Mouse" }, S, "origin")
slider(tr, "Opacity", S, "trOpacity", 5, 100, "%")
slider(tr, "Thickness", S, "trThick", 1, 6, "px")
toggle(tr, "Fade with distance", S, "trFade")
slider(tr, "Max distance", S, "trDist", 50, 5000, " studs")
slider(tr, "Max players (closest first)", S, "trMax", 1, 50, "")

-- Names
local nm = window:CreateTab({ name = "Names" })
nm:CreateSection({ name = "Names" })
toggle(nm, "Names", S, "names")
color(nm, "Color", S, "nameColor")
slider(nm, "Text size", S, "nameSize", 8, 24, "px")
dropdown(nm, "Position", { "Above box", "Below box" }, S, "namePos")
toggle(nm, "Use display names", S, "nameDisplay")
toggle(nm, "Show distance", S, "nameShowDist")
toggle(nm, "Text outline", S, "nameStroke")
slider(nm, "Max distance", S, "nameMax", 50, 5000, " studs")

-- Health
local hp = window:CreateTab({ name = "Health" })
hp:CreateSection({ name = "Health bar" })
toggle(hp, "Health", S, "health")
dropdown(hp, "Side", { "Left", "Right" }, S, "hpPos")
dropdown(hp, "Color mode", { "Gradient", "Solid" }, S, "hpMode")
color(hp, "Color (Solid mode)", S, "hpColor")
slider(hp, "Bar width", S, "hpWidth", 2, 8, "px")
toggle(hp, "Show health number", S, "hpNum")
slider(hp, "Max distance", S, "hpMax", 50, 5000, " studs")

-- Chams
local cm = window:CreateTab({ name = "Chams" })
cm:CreateSection({ name = "Chams" })
toggle(cm, "Chams", S, "chams")
color(cm, "Fill color", S, "chamsColor")
color(cm, "Outline color", S, "chamsOutline")
slider(cm, "Fill opacity", S, "chamsFill", 0, 100, "%")
slider(cm, "Outline opacity", S, "chamsOutOp", 0, 100, "%")
toggle(cm, "See through walls", S, "chamsThru")
slider(cm, "Max distance", S, "chamsMax", 50, 5000, " studs")

window:CreateSection({ name = "Crosshair" })

-- Crosshair
local ch = window:CreateTab({ name = "Crosshair" })
ch:CreateSection({ name = "Crosshair" })
toggle(ch, "Enabled", X, "on", buildXH)
dropdown(ch, "Mode", { "Center", "Follow cursor" }, X, "mode", buildXH)
ch:CreateColorPicker({ name = "Color", color = X.color,
    callback = function(c, a) X.color = c X.alpha = a or 1 markDirty() buildXH() end })
slider(ch, "Size", X, "size", 2, 40, "px", buildXH)
slider(ch, "Gap", X, "gap", 0, 30, "px", buildXH)
slider(ch, "Thickness", X, "thick", 1, 8, "px", buildXH)
toggle(ch, "Center dot", X, "dot", buildXH)
toggle(ch, "Outline", X, "outline", buildXH)
ch:CreateSection({ name = "When you can hit someone" })
toggle(ch, "Corner brackets", X, "brackets", buildXH)
slider(ch, "Bracket size", X, "bracketSize", 6, 60, "px", buildXH)
color(ch, "Hit color", X, "hitColor", buildXH)
toggle(ch, "Recolor crosshair on hit", X, "recolor", buildXH)

window:CreateSection({ name = "Clawd" })

-- Clawd Settings
local ct = window:CreateTab({ name = "Clawd Settings" })
ct:CreateSection({ name = "Behavior" })
toggle(ct, "Show Clawd", S, "cShow")
toggle(ct, "Vibe mode (sits + plays music)", S, "vibe", function()
    if S.vibe then playSong() else sound:Stop() end
end)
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
dropdown(ct, "Hat", { "Auto", "None", "Party hat", "Crown", "Headphones" }, S, "hat", clawdChanged)
slider(ct, "Size", S, "cSize", 2, 10, "x", clawdChanged)
slider(ct, "Opacity", S, "cOpacity", 20, 100, "%", clawdChanged)
slider(ct, "Margin from edge", S, "margin", 0, 80, "px", clawdChanged)
color(ct, "Body color", S, "cColor", clawdChanged)
dropdown(ct, "Corner", { "Bottom right", "Bottom left" }, S, "corner", clawdChanged)

-- Clawd Music
local mt = window:CreateTab({ name = "Clawd Music" })
local function songNames()
    local n = {}
    for _, s in ipairs(songs) do n[#n + 1] = s.name end
    return n
end
mt:CreateSection({ name = "Vibe playlist" })
songDD = mt:CreateDropdown({ name = "Song", options = songNames(), value = songs[songIdx].name,
    callback = function(v)
        for i, s in ipairs(songs) do
            if s.name == v then songIdx = i end
        end
        S.songName = v
        markDirty()
        if S.vibe then playSong() end
    end })
mt:CreateButton({ name = "Previous song", callback = function()
    songIdx = (songIdx - 2) % #songs + 1
    S.songName = songs[songIdx].name
    songDD:Set(S.songName, true)
    if S.vibe then playSong() end
end })
mt:CreateButton({ name = "Next song", callback = function()
    songIdx = songIdx % #songs + 1
    S.songName = songs[songIdx].name
    songDD:Set(S.songName, true)
    if S.vibe then playSong() end
end })
slider(mt, "Volume", S, "vol", 0, 100, "%", function() sound.Volume = S.vol / 100 end)
toggle(mt, "Autoplay next song", M, "autoNext")
mt:CreateSection({ name = "Custom songs (always saved)" })
mt:CreateInput({ name = "Add song (id, or id|name)", placeholder = "101281269050449|My song",
    callback = function(text)
        local id, name = tostring(text):match("^%s*(%d+)%s*|?%s*(.-)%s*$")
        if not id then
            notify("Invalid song", "Type an asset id, or id|name.")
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
    S.songName = songs[songIdx].name
    songDD:Refresh(songNames())
    songDD:Set(S.songName, true)
    saveSongs()
    if S.vibe then playSong() end
end })

window:CreateSection({ name = "General" })

-- Settings
local st = window:CreateTab({ name = "Settings" })
st:CreateSection({ name = "Performance" })
slider(st, "ESP refresh rate (0 = every frame)", S, "refresh", 0, 500, "ms")
st:CreateSection({ name = "Behind alert" })
toggle(st, "Notify when someone is behind you", S, "alert")
slider(st, "Alert distance", S, "alertDist", 5, 200, " studs")
slider(st, "Notification length", S, "alertDuration", 1, 10, "s")
slider(st, "Repeat while behind (0 = once)", S, "alertRepeat", 0, 30, "s")
slider(st, "Clawd stays alarmed for", S, "alertHold", 0, 10, "s")
st:CreateSection({ name = "Saving" })
toggle(st, "Save my settings (ESP, crosshair, Clawd)", S, "saveOn", function()
    if S.saveOn then
        saveSettings()
    else
        pcall(function() writefile(SETTINGS, "{}") end)
    end
end)
st:CreateSection({ name = "Script" })
st:CreateButton({ name = "Unload Claude ESP", callback = function()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for p in pairs(objs) do destroyObj(p) end
    sound:Destroy()
    gui:Destroy()
    window:Unload()
end })
