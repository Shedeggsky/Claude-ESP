--[[
	Claude UI Lib v1.0.0  (original implementation)
	Styles : "Haiku" (sidebar menu)  |  "Opus" (minimal, bottom pill bar + Main dashboard)
	Load   : local ClaudeUI = loadstring(readfile("ClaudeUILib.lua"))()

	Icons  : pass "rbxassetid://ID" / numeric id, a glyph name, or set a Lucide provider:
	         ClaudeUI.IconProvider = function(name) return {Image="rbxassetid://..", RectSize=Vector2.new(48,48), RectOffset=Vector2.new(x,y)} end
	         (anything unresolved falls back to a glyph / first letter)

	Example (bottom of file).
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Market = game:GetService("MarketplaceService")
local StatsSvc = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer
local IsMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
local C3, F = Color3.fromRGB, Enum.Font

local ClaudeUI = {Version = "1.0.0"}
local Window = {}
Window.__index = Window

---------------------------------------------------------------- themes
local Themes = {
	Midnight = {Background = C3(13,13,20), Surface = C3(23,23,34), Surface2 = C3(35,35,52), Accent = C3(132,112,255), Accent2 = C3(64,200,255), Text = C3(240,240,250), SubText = C3(146,146,170), Stroke = C3(48,48,68)},
	Crimson  = {Background = C3(16,10,12), Surface = C3(28,17,20), Surface2 = C3(44,25,30), Accent = C3(235,64,82), Accent2 = C3(255,140,110), Text = C3(246,238,238), SubText = C3(164,140,144), Stroke = C3(64,37,43)},
	Ocean    = {Background = C3(8,15,24), Surface = C3(14,26,40), Surface2 = C3(22,40,60), Accent = C3(46,170,255), Accent2 = C3(80,240,210), Text = C3(232,244,252), SubText = C3(130,160,184), Stroke = C3(30,54,80)},
	Forest   = {Background = C3(10,16,12), Surface = C3(17,28,21), Surface2 = C3(26,43,32), Accent = C3(80,215,120), Accent2 = C3(200,240,90), Text = C3(236,248,238), SubText = C3(136,164,142), Stroke = C3(34,58,42)},
	Sunset   = {Background = C3(20,12,18), Surface = C3(32,20,28), Surface2 = C3(48,30,40), Accent = C3(255,120,90), Accent2 = C3(255,200,90), Text = C3(250,240,238), SubText = C3(170,142,148), Stroke = C3(70,44,54)},
	Mono     = {Background = C3(10,10,10), Surface = C3(20,20,20), Surface2 = C3(32,32,32), Accent = C3(235,235,235), Accent2 = C3(150,150,150), Text = C3(245,245,245), SubText = C3(140,140,140), Stroke = C3(44,44,44)},
	Daylight = {Background = C3(244,245,250), Surface = C3(255,255,255), Surface2 = C3(232,234,244), Accent = C3(90,90,240), Accent2 = C3(40,170,240), Text = C3(24,24,36), SubText = C3(110,112,134), Stroke = C3(214,216,230)},
}
ClaudeUI.Themes = Themes
function ClaudeUI:AddTheme(name, t)
	local n = {}
	for k, v in pairs(Themes.Midnight) do n[k] = (t and t[k]) or v end
	Themes[name] = n
end

local Glyphs = {home = "⌂", settings = "⚙", refresh = "↻", play = "▶", user = "☻", music = "♫", star = "★", close = "✕", copy = "❐", reset = "⟲"}

---------------------------------------------------------------- helpers
local function New(class, props, kids)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	if o:IsA("GuiButton") then o.AutoButtonColor = false end
	if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
		o.Font = F.GothamMedium; o.TextSize = 13; o.Text = ""; o.BackgroundTransparency = 1
	elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then o.BackgroundTransparency = 1 end
	local parent
	for k, v in pairs(props or {}) do if k == "Parent" then parent = v else o[k] = v end end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	o.Parent = parent
	return o
end
local function Tween(o, p, t, s, d)
	local tw = TS:Create(o, TweenInfo.new(t or .22, s or Enum.EasingStyle.Quint, d or Enum.EasingDirection.Out), p)
	tw:Play(); return tw
end
local function Corner(p, r) return New("UICorner", {CornerRadius = UDim.new(0, r), Parent = p}) end
local function Stroke(p, c, t) return New("UIStroke", {Color = c, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p}) end
local function Pad(p, l, t, r, b) return New("UIPadding", {PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t or l), PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t or l), Parent = p}) end
local function List(p, pad, dir, ha, va)
	return New("UIListLayout", {Padding = UDim.new(0, pad or 0), FillDirection = dir or Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = ha or Enum.HorizontalAlignment.Left, VerticalAlignment = va or Enum.VerticalAlignment.Top, Parent = p})
end
local function Call(cb, ...)
	if not cb then return end
	task.spawn(function(...) local ok, e = pcall(cb, ...) if not ok then warn("[ClaudeUI] " .. tostring(e)) end end, ...)
end
local function IsPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function AssetId(x)
	if x == nil then return nil end
	if type(x) == "number" or tonumber(x) then return "rbxassetid://" .. tostring(x) end
	return x
end
local function GetParent()
	local ok, h = pcall(function() return gethui() end)
	if ok and h then return h end
	local ok2 = pcall(function() local t = Instance.new("Folder"); t.Parent = CoreGui; t:Destroy() end)
	if ok2 then return CoreGui end
	return LP:WaitForChild("PlayerGui")
end
local function MakeIcon(name, size, parent)
	local d = ClaudeUI.IconProvider and ClaudeUI.IconProvider(name)
	if not d and type(name) == "string" and (name:find("rbxassetid") or tonumber(name)) or type(name) == "number" then d = AssetId(name) end
	if d then
		if type(d) == "string" then d = {Image = d} end
		return New("ImageLabel", {Size = UDim2.fromOffset(size, size), Image = d.Image, ImageRectSize = d.RectSize or Vector2.zero, ImageRectOffset = d.RectOffset or Vector2.zero, Parent = parent}), "ImageColor3"
	end
	local g = Glyphs[name] or string.upper(string.sub(tostring(name or "?"), 1, 1))
	return New("TextLabel", {Size = UDim2.fromOffset(size, size), Text = g, Font = F.GothamBold, TextSize = size - 3, Parent = parent}), "TextColor3"
end

local function encode(v)
	if typeof(v) == "Color3" then return {__c = {v.R, v.G, v.B}} end
	if typeof(v) == "EnumItem" then return {__k = v.Name} end
	return v
end
local function decode(v)
	if type(v) == "table" then
		if v.__c then return Color3.new(v.__c[1], v.__c[2], v.__c[3]) end
		if v.__k then return Enum.KeyCode[v.__k] end
	end
	return v
end

---------------------------------------------------------------- theme plumbing
function Window:Bind(i, p, k) i[p] = self.Theme[k]; table.insert(self._binds, {i, p, k}) end
function Window:BindGrad(g) g.Color = ColorSequence.new(self.Theme.Accent, self.Theme.Accent2); table.insert(self._grads, g) end
function Window:OnRefresh(f) table.insert(self._refresh, f) end
function Window:Refresh()
	for i = #self._binds, 1, -1 do
		local b = self._binds[i]
		if b[1].Parent then Tween(b[1], {[b[2]] = self.Theme[b[3]]}, .3) else table.remove(self._binds, i) end
	end
	for _, g in ipairs(self._grads) do g.Color = ColorSequence.new(self.Theme.Accent, self.Theme.Accent2) end
	for _, f in ipairs(self._refresh) do pcall(f) end
end
function Window:SetTheme(n)
	local t = type(n) == "table" and n or Themes[n]
	if not t then return end
	if type(n) == "string" then self.ThemeName = n end
	for k, v in pairs(t) do self.Theme[k] = v end
	self:Refresh()
	if self._pickers then self._pickers.Accent:Set(self.Theme.Accent, true); self._pickers.Accent2:Set(self.Theme.Accent2, true) end
end
function Window:SetThemeColor(k, c) self.Theme[k] = c; self:Refresh() end

---------------------------------------------------------------- elements
local function MakeElements(Win, container)
	local E, order = {}, 0
	local function nextOrder() order += 1; return order end

	local function Base(c, forceH)
		local hasDesc = c.Description ~= nil
		local h = forceH or (hasDesc and 52 or 40)
		local row = New("Frame", {Size = UDim2.new(1, 0, 0, h), ClipsDescendants = true, LayoutOrder = nextOrder(), Parent = container})
		Win:Bind(row, "BackgroundColor3", "Surface"); Corner(row, 10)
		Win:Bind(Stroke(row, Win.Theme.Stroke), "Color", "Stroke")
		local small = forceH or hasDesc
		local t = New("TextLabel", {Position = UDim2.new(0, 14, 0, small and 9 or 0), Size = UDim2.new(1, -150, 0, small and 16 or h), Text = c.Name or "", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row})
		Win:Bind(t, "TextColor3", "Text")
		if hasDesc then
			local d = New("TextLabel", {Position = UDim2.new(0, 14, 0, 27), Size = UDim2.new(1, -150, 0, 14), Text = c.Description, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row})
			Win:Bind(d, "TextColor3", "SubText")
		end
		row.MouseEnter:Connect(function() Tween(row, {BackgroundColor3 = Win.Theme.Surface2}, .15) end)
		row.MouseLeave:Connect(function() Tween(row, {BackgroundColor3 = Win.Theme.Surface}, .15) end)
		return row, h, t
	end
	local function Finish(obj, row, c)
		obj.Frame = row
		function obj:SetVisible(v) row.Visible = v end
		function obj:Destroy() row:Destroy() end
		if c.Flag then Win.Flags[c.Flag] = obj end
		return obj
	end
	local function Drag(area, cb)
		area.Active = true
		area.InputBegan:Connect(function(i)
			if not IsPress(i) then return end
			local function upd(p) cb(math.clamp((p.X - area.AbsolutePosition.X) / math.max(area.AbsoluteSize.X, 1), 0, 1)) end
			upd(i.Position); Win._move = upd
		end)
	end

	function E:AddSection(name)
		local holder = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), Parent = container})
		List(holder, 6)
		local h = New("TextLabel", {Size = UDim2.new(1, 0, 0, 22), Text = string.upper(name or ""), Font = F.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0, Parent = holder})
		Win:Bind(h, "TextColor3", "Accent"); Pad(h, 4, 0, 0, 0)
		return MakeElements(Win, holder)
	end
	function E:AddDivider()
		local d = New("Frame", {Size = UDim2.new(1, 0, 0, 1), LayoutOrder = nextOrder(), Parent = container}); Win:Bind(d, "BackgroundColor3", "Stroke")
		return d
	end
	function E:AddLabel(text)
		local l = New("TextLabel", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text, TextWrapped = true, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(), Parent = container})
		Win:Bind(l, "TextColor3", "SubText"); Pad(l, 4, 2)
		return {Frame = l, Set = function(_, t) l.Text = t end, Destroy = function() l:Destroy() end}
	end
	function E:AddParagraph(c)
		local f = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), Parent = container})
		Win:Bind(f, "BackgroundColor3", "Surface"); Corner(f, 10); Pad(f, 14, 10); List(f, 4)
		local t = New("TextLabel", {Size = UDim2.new(1, 0, 0, 16), Text = c.Title or "", Font = F.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, Parent = f})
		local b = New("TextLabel", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = c.Content or "", TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, Parent = f})
		Win:Bind(t, "TextColor3", "Text"); Win:Bind(b, "TextColor3", "SubText")
		return {Frame = f, Set = function(_, ti, co) t.Text = ti or t.Text; b.Text = co or b.Text end}
	end

	function E:AddButton(c)
		local row = Base(c)
		local ar = New("TextLabel", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -14, .5, 0), Size = UDim2.fromOffset(16, 16), Text = "›", Font = F.GothamBold, TextSize = 20, Parent = row})
		Win:Bind(ar, "TextColor3", "Accent")
		local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = row})
		hit.Activated:Connect(function()
			Tween(row, {BackgroundColor3 = Win.Theme.Accent}, .08)
			task.delay(.08, function() Tween(row, {BackgroundColor3 = Win.Theme.Surface2}, .3) end)
			Call(c.Callback)
		end)
		return Finish({}, row, c)
	end

	function E:AddToggle(c)
		local row = Base(c)
		local sw = New("Frame", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0), Size = UDim2.fromOffset(40, 22), Parent = row}); Corner(sw, 11)
		local knob = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 3, .5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C3(255, 255, 255), Parent = sw}); Corner(knob, 8)
		local obj = {Value = c.Default == true}
		local function paint(a)
			local t = a and .2 or 0
			Tween(sw, {BackgroundColor3 = obj.Value and Win.Theme.Accent or Win.Theme.Stroke}, t)
			Tween(knob, {Position = obj.Value and UDim2.new(1, -19, .5, 0) or UDim2.new(0, 3, .5, 0)}, t, Enum.EasingStyle.Back)
		end
		paint(false); Win:OnRefresh(function() paint(false) end)
		function obj:Set(v, silent) obj.Value = v and true or false; paint(true); if not silent then Call(c.Callback, obj.Value) end end
		function obj:Get() return obj.Value end
		New("TextButton", {Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = row}).Activated:Connect(function() obj:Set(not obj.Value) end)
		return Finish(obj, row, c)
	end

	function E:AddSlider(c)
		local min, max, inc = c.Min or 0, c.Max or 100, c.Increment or 1
		local h = c.Description and 64 or 52
		local row = Base(c, h)
		local val = New("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9), Size = UDim2.fromOffset(90, 16), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = row})
		Win:Bind(val, "TextColor3", "SubText")
		local bar = New("Frame", {Position = UDim2.new(0, 14, 0, h - 18), Size = UDim2.new(1, -28, 0, 6), Parent = row}); Corner(bar, 3); Win:Bind(bar, "BackgroundColor3", "Stroke")
		local fill = New("Frame", {Size = UDim2.fromScale(0, 1), Parent = bar}); Corner(fill, 3); Win:Bind(fill, "BackgroundColor3", "Accent")
		local knob = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C3(255, 255, 255), Parent = bar}); Corner(knob, 6)
		local function snap(v) v = math.clamp(v, min, max); v = math.floor((v - min) / inc + .5) * inc + min; return math.clamp(tonumber(string.format("%.6g", v)), min, max) end
		local obj = {Value = snap(c.Default or min)}
		local function paint()
			local a = (obj.Value - min) / math.max(max - min, 1e-9)
			Tween(fill, {Size = UDim2.fromScale(a, 1)}, .08); Tween(knob, {Position = UDim2.new(a, 0, .5, 0)}, .08)
			val.Text = tostring(obj.Value) .. (c.Suffix or "")
		end
		paint()
		function obj:Set(v, silent)
			local n = snap(v); if n == obj.Value and not silent then return end
			obj.Value = n; paint(); if not silent then Call(c.Callback, n) end
		end
		function obj:Get() return obj.Value end
		local hit = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 14, 0, h - 15), Size = UDim2.new(1, -28, 0, 26), Parent = row})
		Drag(hit, function(a) obj:Set(min + (max - min) * a) end)
		-- hit area spans the same width as the bar so alpha maps correctly
		return Finish(obj, row, c)
	end

	function E:AddDropdown(c)
		local row, H = Base(c)
		local obj = {Options = c.Options or {}, Multi = c.Multi, Value = c.Multi and {} or nil}
		if c.Default then obj.Value = c.Default end
		if c.Multi and type(obj.Value) ~= "table" then obj.Value = {} end
		local val = New("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -32, 0, 0), Size = UDim2.fromOffset(130, H), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row})
		Win:Bind(val, "TextColor3", "SubText")
		local arrow = New("TextLabel", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, 0, H / 2), Size = UDim2.fromOffset(14, 14), Text = "▾", Parent = row}); Win:Bind(arrow, "TextColor3", "Accent")
		local list = New("ScrollingFrame", {Position = UDim2.new(0, 8, 0, H + 2), Size = UDim2.new(1, -16, 0, 0), ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = row})
		List(list, 3)
		local open, btns = false, {}
		local function selected(o) if obj.Multi then return table.find(obj.Value, o) ~= nil end return obj.Value == o end
		local function paint()
			if obj.Multi then val.Text = #obj.Value > 0 and table.concat(obj.Value, ", ") or "None" else val.Text = tostring(obj.Value or "None") end
			for o, b in pairs(btns) do b.TextColor3 = selected(o) and Win.Theme.Accent or Win.Theme.Text end
		end
		local function resize()
			local lh = math.min(#obj.Options * 31, 150)
			Tween(row, {Size = UDim2.new(1, 0, 0, open and (H + lh + 10) or H)}, .25)
			Tween(list, {Size = UDim2.new(1, -16, 0, open and lh or 0)}, .25)
			Tween(arrow, {Rotation = open and 180 or 0}, .25)
		end
		local function build()
			for _, b in pairs(btns) do b:Destroy() end; btns = {}
			for i, o in ipairs(obj.Options) do
				local b = New("TextButton", {Size = UDim2.new(1, -4, 0, 28), Text = tostring(o), TextSize = 12, BackgroundTransparency = 0, LayoutOrder = i, Parent = list})
				Win:Bind(b, "BackgroundColor3", "Surface2"); Corner(b, 7); btns[o] = b
				b.Activated:Connect(function()
					if obj.Multi then
						local idx = table.find(obj.Value, o)
						if idx then table.remove(obj.Value, idx) else table.insert(obj.Value, o) end
					else obj.Value = o; open = false; resize() end
					paint(); Call(c.Callback, obj.Value)
				end)
			end
			paint()
		end
		build(); Win:OnRefresh(paint)
		function obj:Set(v, silent)
			if obj.Multi then obj.Value = type(v) == "table" and v or {v} else obj.Value = v end
			paint(); if not silent then Call(c.Callback, obj.Value) end
		end
		function obj:Get() return obj.Value end
		function obj:SetOptions(o) obj.Options = o; build(); if open then resize() end end
		New("TextButton", {Size = UDim2.new(1, 0, 0, H), ZIndex = 5, Parent = row}).Activated:Connect(function() open = not open; resize() end)
		return Finish(obj, row, c)
	end

	function E:AddInput(c)
		local row = Base(c)
		local w = c.Width or 130
		local box = New("TextBox", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0), Size = UDim2.fromOffset(w, 26), BackgroundTransparency = 0, PlaceholderText = c.Placeholder or "", Text = c.Default or "", ClearTextOnFocus = c.ClearOnFocus == true, TextSize = 12, Parent = row})
		Win:Bind(box, "BackgroundColor3", "Surface2"); Win:Bind(box, "TextColor3", "Text"); Corner(box, 6); Pad(box, 8, 0)
		local obj = {Value = c.Default or ""}
		box.FocusLost:Connect(function()
			local t = box.Text
			if c.Numeric then local n = tonumber(t); if not n then box.Text = tostring(obj.Value) return end; t = n end
			obj.Value = t; Call(c.Callback, t)
		end)
		function obj:Set(v, silent) obj.Value = v; box.Text = tostring(v); if not silent then Call(c.Callback, v) end end
		function obj:Get() return obj.Value end
		return Finish(obj, row, c)
	end

	function E:AddKeybind(c)
		local row = Base(c)
		local btn = New("TextButton", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0), Size = UDim2.fromOffset(84, 26), BackgroundTransparency = 0, TextSize = 12, Parent = row})
		Win:Bind(btn, "BackgroundColor3", "Surface2"); Win:Bind(btn, "TextColor3", "Accent"); Corner(btn, 6)
		local obj = {Value = c.Default, Callback = c.Callback}
		local function paint() btn.Text = obj.Value and obj.Value.Name or "None" end
		paint()
		function obj:Set(k, silent) obj.Value = k; paint(); if not silent then Call(c.OnChanged, k) end end
		function obj:Get() return obj.Value end
		btn.Activated:Connect(function()
			btn.Text = "..."
			Win._capture = function(i)
				if i.UserInputType ~= Enum.UserInputType.Keyboard or i.KeyCode == Enum.KeyCode.Escape then paint() return end
				obj:Set(i.KeyCode ~= Enum.KeyCode.Backspace and i.KeyCode or nil)
			end
		end)
		table.insert(Win.KeybindObjs, obj)
		return Finish(obj, row, c)
	end

	function E:AddColorPicker(c)
		local row, H = Base(c)
		local col = c.Default or C3(255, 255, 255)
		local hh, ss, vv = col:ToHSV()
		local obj = {Value = col}
		local sw = New("Frame", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, 0, H / 2), Size = UDim2.fromOffset(36, 20), BackgroundColor3 = col, Parent = row}); Corner(sw, 6)
		local open = false
		local sliders = {}
		local function apply(silent)
			obj.Value = Color3.fromHSV(hh, ss, vv); sw.BackgroundColor3 = obj.Value
			sliders[1].k.Position = UDim2.new(hh, 0, .5, 0)
			sliders[2].k.Position = UDim2.new(ss, 0, .5, 0); sliders[2].g.Color = ColorSequence.new(C3(255, 255, 255), Color3.fromHSV(hh, 1, 1))
			sliders[3].k.Position = UDim2.new(vv, 0, .5, 0); sliders[3].g.Color = ColorSequence.new(C3(0, 0, 0), Color3.fromHSV(hh, ss, 1))
			if not silent then Call(c.Callback, obj.Value) end
		end
		local names = {"Hue", "Sat", "Val"}
		for i = 1, 3 do
			local y = H + 6 + (i - 1) * 24
			local l = New("TextLabel", {Position = UDim2.new(0, 14, 0, y), Size = UDim2.fromOffset(30, 16), Text = names[i], TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = row}); Win:Bind(l, "TextColor3", "SubText")
			local bar = New("Frame", {Position = UDim2.new(0, 50, 0, y + 3), Size = UDim2.new(1, -66, 0, 10), BackgroundColor3 = C3(255, 255, 255), Parent = row}); Corner(bar, 5)
			local g = New("UIGradient", {Parent = bar})
			if i == 1 then g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C3(255,0,0)), ColorSequenceKeypoint.new(.17, C3(255,255,0)), ColorSequenceKeypoint.new(.33, C3(0,255,0)), ColorSequenceKeypoint.new(.5, C3(0,255,255)), ColorSequenceKeypoint.new(.67, C3(0,0,255)), ColorSequenceKeypoint.new(.83, C3(255,0,255)), ColorSequenceKeypoint.new(1, C3(255,0,0))}) end
			local k = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C3(255, 255, 255), Parent = bar}); Corner(k, 6); Stroke(k, C3(0, 0, 0), 1)
			sliders[i] = {k = k, g = g}
			Drag(bar, function(a) if i == 1 then hh = a elseif i == 2 then ss = a else vv = a end apply() end)
		end
		apply(true)
		function obj:Set(v, silent) hh, ss, vv = v:ToHSV(); apply(silent) end
		function obj:Get() return obj.Value end
		New("TextButton", {Size = UDim2.new(1, 0, 0, H), ZIndex = 5, Parent = row}).Activated:Connect(function()
			open = not open; Tween(row, {Size = UDim2.new(1, 0, 0, open and (H + 86) or H)}, .25)
		end)
		return Finish(obj, row, c)
	end
	return E
end

---------------------------------------------------------------- window
function ClaudeUI:CreateWindow(o)
	o = o or {}
	local self = setmetatable({}, Window)
	self.Style = o.Style == "Opus" and "Opus" or "Haiku"
	local opus = self.Style == "Opus"
	self.ThemeName = Themes[o.Theme or ""] and o.Theme or "Midnight"
	self.Theme = {}
	for k, v in pairs(Themes[self.ThemeName]) do self.Theme[k] = v end
	for k, v in pairs(o.CustomTheme or {}) do self.Theme[k] = v end
	self._binds, self._grads, self._refresh, self._tick, self._resize, self._conns, self._musicHooks = {}, {}, {}, {}, {}, {}, {}
	self.Flags, self.Tabs, self.KeybindObjs, self.QuickActions, self.Playlist = {}, {}, {}, {}, {}
	self.Visible, self.Opacity = true, o.Opacity or 1
	self.ToggleKey = o.Keybind or Enum.KeyCode.RightShift
	self.Title, self.Subtitle, self.Description = o.Title or "Claude UI", o.Subtitle or "", o.Description or ""
	self._descLbls = {}
	local HEADER = 48

	local Gui = New("ScreenGui", {Name = "ClaudeUI_" .. HttpService:GenerateGUID(false):sub(1, 6), ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000})
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
	Gui.Parent = GetParent()
	self.Gui = Gui
	local function VP() local a = Gui.AbsoluteSize; if a.X < 10 then a = workspace.CurrentCamera.ViewportSize end return a end

	-- blur
	self.BlurAmount = o.BlurAmount or 14
	self.BlurOn = o.Blur == true
	self.BlurFx = New("BlurEffect", {Name = "ClaudeUIBlur", Size = 0, Parent = Lighting})

	-- size / position
	local rs = o.Size or UDim2.fromOffset(opus and 600 or 640, 400)
	self.Size = Vector2.new(rs.X.Offset, rs.Y.Offset)
	local function minSize() local v = VP(); return Vector2.new(math.min(340, v.X - 16), math.min(250, v.Y - 16)) end
	local function fit(s)
		local v, m = VP(), minSize()
		return Vector2.new(math.clamp(s.X, m.X, math.max(m.X, v.X - 16)), math.clamp(s.Y, m.Y, math.max(m.Y, v.Y - 16)))
	end
	self.Size = fit(self.Size)

	local Root = New("Frame", {Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromOffset(self.Size.X, self.Size.Y), Parent = Gui})
	self.Root = Root
	function self:_place(x, y)
		local v = VP()
		local s = self.Minimized and Vector2.new(self.Size.X, HEADER) or self.Size
		Root.Position = UDim2.fromOffset(math.clamp(x, 0, math.max(0, v.X - s.X)), math.clamp(y, 0, math.max(0, v.Y - s.Y)))
	end
	local v0 = VP()
	self:_place((v0.X - self.Size.X) / 2, (v0.Y - self.Size.Y) / 2)

	local Main = New("CanvasGroup", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 - self.Opacity, Active = true, Parent = Root})
	self:Bind(Main, "BackgroundColor3", "Background"); Corner(Main, 14); self:Bind(Stroke(Main, self.Theme.Stroke), "Color", "Stroke")
	local Scale = New("UIScale", {Parent = Main})
	self.Main = Main

	-- header
	local Header = New("Frame", {Size = UDim2.new(1, 0, 0, HEADER), Active = true, Parent = Main})
	local line = New("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), Parent = Header}); self:Bind(line, "BackgroundColor3", "Stroke")
	local tx = 16
	if o.Logo then
		self.LogoImg = New("ImageLabel", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 14, .5, 0), Size = UDim2.fromOffset(28, 28), Image = AssetId(o.Logo), Parent = Header}); Corner(self.LogoImg, 7)
		tx = 50
	end
	local TitleL = New("TextLabel", {Position = UDim2.new(0, tx, 0, 7), Size = UDim2.new(1, -tx - 120, 0, 18), Text = self.Title, Font = F.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = Header})
	local SubL = New("TextLabel", {Position = UDim2.new(0, tx, 0, 26), Size = UDim2.new(1, -tx - 120, 0, 14), Text = self.Subtitle, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = Header})
	self:Bind(TitleL, "TextColor3", "Text"); self:Bind(SubL, "TextColor3", "SubText")
	local function relayoutTitle()
		if self.Subtitle == "" then TitleL.Position = UDim2.new(0, tx, 0, 15); SubL.Visible = false else TitleL.Position = UDim2.new(0, tx, 0, 7); SubL.Visible = true end
	end
	relayoutTitle()
	function self:SetTitle(t) self.Title = t; TitleL.Text = t end
	function self:SetSubtitle(t) self.Subtitle = t; SubL.Text = t; relayoutTitle() end
	function self:SetDescription(t) self.Description = t; for _, l in ipairs(self._descLbls) do l.Text = t end end
	function self:SetLogo(id) if self.LogoImg then self.LogoImg.Image = AssetId(id) end end

	local Btns = New("Frame", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -10, .5, 0), Size = UDim2.fromOffset(96, 28), Parent = Header})
	List(Btns, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right)
	local function HBtn(g, ord, hover)
		local b = New("TextButton", {Size = UDim2.fromOffset(28, 28), Text = g, Font = F.GothamBold, TextSize = 15, BackgroundTransparency = 1, LayoutOrder = ord, Parent = Btns}); Corner(b, 8)
		self:Bind(b, "TextColor3", "SubText")
		b.MouseEnter:Connect(function() Tween(b, {BackgroundTransparency = 0, BackgroundColor3 = hover or self.Theme.Surface2}, .15) end)
		b.MouseLeave:Connect(function() Tween(b, {BackgroundTransparency = 1}, .15) end)
		return b
	end
	local BMin, BMax, BClose = HBtn("–", 1), HBtn("□", 2), HBtn("×", 3, C3(220, 60, 70))

	-- body
	local Body = New("Frame", {Position = UDim2.fromOffset(0, HEADER), Size = UDim2.new(1, 0, 1, -HEADER), ClipsDescendants = true, Parent = Main})
	local Content = New("Frame", {Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Parent = Body})
	self.Content = Content

	-- sidebar (Haiku) / pill (Opus)
	local SideList, Sidebar, Pill
	local SIDE = 160
	if not opus then
		Sidebar = New("Frame", {Size = UDim2.new(0, SIDE, 1, 0), Parent = Body})
		local sl = New("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), Parent = Sidebar}); self:Bind(sl, "BackgroundColor3", "Stroke")
		SideList = New("ScrollingFrame", {Size = UDim2.new(1, 0, 1, -64), ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Sidebar})
		List(SideList, 4); Pad(SideList, 8, 10, 8, 6)
		local dl = New("TextLabel", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -8), Size = UDim2.new(1, -24, 0, 50), Text = self.Description, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, Parent = Sidebar})
		self:Bind(dl, "TextColor3", "SubText"); table.insert(self._descLbls, dl)
		Content.Position = UDim2.fromOffset(SIDE, 0); Content.Size = UDim2.new(1, -SIDE, 1, 0)
		table.insert(self._resize, function(sz)
			local col = sz.X < 520
			SIDE = col and 54 or 160
			Tween(Sidebar, {Size = UDim2.new(0, SIDE, 1, 0)}, .25)
			Tween(Content, {Position = UDim2.fromOffset(SIDE, 0), Size = UDim2.new(1, -SIDE, 1, 0)}, .25)
			dl.Visible = not col
			for _, t in ipairs(self.Tabs) do if t._layout then t._layout(col) end end
		end)
	else
		Pill = New("Frame", {AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, 60), Size = UDim2.fromOffset(0, o.NavStyle == "Stacked" and 58 or 50), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = .08, ZIndex = 10, Parent = Body})
		self:Bind(Pill, "BackgroundColor3", "Surface"); Corner(Pill, 30); self:Bind(Stroke(Pill, self.Theme.Stroke), "Color", "Stroke")
		List(Pill, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center); Pad(Pill, 6, 4, 6, 4)
		task.delay(.15, function() Tween(Pill, {Position = UDim2.new(.5, 0, 1, -14)}, .5, Enum.EasingStyle.Back) end)
		table.insert(self._resize, function(sz) for _, t in ipairs(self.Tabs) do if t._layout then t._layout(sz.X < 480) end end end)
	end

	-- resize grip
	if o.Resizable ~= false then
		local gs = IsMobile and 26 or 18
		local Grip = New("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(gs, gs), ZIndex = 20, Active = true, Parent = Main})
		for _, p in ipairs({{10, 10}, {6, 10}, {10, 6}, {2, 10}, {6, 6}, {10, 2}}) do
			local d = New("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -(12 - p[1]) / 1 + 8, 1, -(12 - p[2]) + 8), Size = UDim2.fromOffset(2, 2), ZIndex = 20, Parent = Grip})
			d.Position = UDim2.new(1, -(12 - p[1]) - 2 + 12 - 10 + 0, 1, -(12 - p[2]) - 2 + 12 - 10 + 0)
			self:Bind(d, "BackgroundColor3", "SubText"); Corner(d, 1)
		end
		Grip.InputBegan:Connect(function(i)
			if not IsPress(i) or self.Maximized or self.Minimized then return end
			local start, ss = i.Position, self.Size
			self._move = function(p)
				local v, m = VP(), minSize()
				local px, py = Root.Position.X.Offset, Root.Position.Y.Offset
				self.Size = Vector2.new(math.clamp(ss.X + p.X - start.X, m.X, math.max(m.X, v.X - px)), math.clamp(ss.Y + p.Y - start.Y, m.Y, math.max(m.Y, v.Y - py)))
				Root.Size = UDim2.fromOffset(self.Size.X, self.Size.Y)
			end
		end)
	end

	-- dragging
	Header.InputBegan:Connect(function(i)
		if not IsPress(i) or self.Maximized or o.Draggable == false then return end
		local start, sx, sy = i.Position, Root.Position.X.Offset, Root.Position.Y.Offset
		self._move = function(p) self:_place(sx + p.X - start.X, sy + p.Y - start.Y) end
	end)

	-- window actions
	function self:Minimize(state)
		if state == nil then state = not self.Minimized end
		if state == self.Minimized then return end
		if state and self.Maximized then self:Maximize(false) end
		self.Minimized = state
		if state then
			Tween(Root, {Size = UDim2.fromOffset(self.Size.X, HEADER)}, .28)
			task.delay(.28, function() if self.Minimized then Body.Visible = false end end)
		else
			Body.Visible = true; Tween(Root, {Size = UDim2.fromOffset(self.Size.X, self.Size.Y)}, .3, Enum.EasingStyle.Back)
		end
	end
	function self:Maximize(state)
		if state == nil then state = not self.Maximized end
		if state == self.Maximized then return end
		if self.Minimized then self:Minimize(false) end
		self.Maximized = state
		if state then
			self._restore = {pos = Root.Position, size = self.Size}
			local v = VP(); self.Size = Vector2.new(v.X - 24, v.Y - 24)
			Tween(Root, {Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(self.Size.X, self.Size.Y)}, .3)
		else
			local r = self._restore; self.Size = fit(r.size)
			Tween(Root, {Position = r.pos, Size = UDim2.fromOffset(self.Size.X, self.Size.Y)}, .3)
			task.delay(.31, function() self:_place(Root.Position.X.Offset, Root.Position.Y.Offset) end)
		end
	end
	function self:SetBlur(on, amt) self.BlurOn = on; if amt then self.BlurAmount = amt end self:_applyBlur() end
	function self:_applyBlur() Tween(self.BlurFx, {Size = (self.BlurOn and self.Visible) and self.BlurAmount or 0}, .3) end
	function self:SetOpacity(a) self.Opacity = math.clamp(a, .1, 1); Tween(Main, {BackgroundTransparency = 1 - self.Opacity}, .2) end
	function self:SetToggleKey(k) self.ToggleKey = k end
	function self:SetVisible(v)
		self.Visible = v
		if v then
			Root.Visible = true; Scale.Scale = .92; Main.GroupTransparency = 1
			Tween(Main, {GroupTransparency = 0}, .25); Tween(Scale, {Scale = 1}, .35, Enum.EasingStyle.Back)
		else
			Tween(Main, {GroupTransparency = 1}, .2); Tween(Scale, {Scale = .94}, .2)
			task.delay(.2, function() if not self.Visible then Root.Visible = false end end)
		end
		self:_applyBlur(); self:_applyCursor()
	end
	function self:Toggle() self:SetVisible(not self.Visible) end
	BMin.Activated:Connect(function() self:Minimize() end)
	BMax.Activated:Connect(function() self:Maximize() end)
	BClose.Activated:Connect(function() self:SetVisible(false) end)

	-- viewport changes
	Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if self.Maximized then local v = VP(); self.Size = Vector2.new(v.X - 24, v.Y - 24); Root.Position = UDim2.fromOffset(12, 12)
		else self.Size = fit(self.Size); self:_place(Root.Position.X.Offset, Root.Position.Y.Offset) end
		Root.Size = UDim2.fromOffset(self.Size.X, self.Minimized and HEADER or self.Size.Y)
	end)
	Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() for _, f in ipairs(self._resize) do f(Main.AbsoluteSize) end end)

	---------------------------------------------------------------- tabs
	function self:CreateTab(name, icon, ord)
		local tab = {Name = name}
		local page = New("ScrollingFrame", {Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = 3, ScrollBarImageColor3 = self.Theme.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = Content})
		List(page, 8); Pad(page, 14, 14, 14, opus and 92 or 14)
		tab.Page = page
		for k, v in pairs(MakeElements(self, page)) do tab[k] = v end
		local order = ord or (#self.Tabs + 1)

		if not opus then
			local b = New("TextButton", {Size = UDim2.new(1, 0, 0, 38), LayoutOrder = order, BackgroundTransparency = 1, Parent = SideList}); Corner(b, 9)
			local bar = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 0, .5, 0), Size = UDim2.fromOffset(3, 18), BackgroundTransparency = 1, Parent = b}); Corner(bar, 2); self:Bind(bar, "BackgroundColor3", "Accent")
			local ic, prop = MakeIcon(icon or name, 18, b); ic.AnchorPoint = Vector2.new(0, .5); ic.Position = UDim2.new(0, 14, .5, 0)
			local lb = New("TextLabel", {Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -46, 1, 0), Text = name, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b})
			local active = false
			local function paint()
				local th = self.Theme
				Tween(b, {BackgroundTransparency = active and 0 or 1, BackgroundColor3 = th.Surface2}, .2)
				Tween(bar, {BackgroundTransparency = active and 0 or 1}, .2)
				Tween(lb, {TextColor3 = active and th.Text or th.SubText}, .2)
				Tween(ic, {[prop] = active and th.Accent or th.SubText}, .2)
			end
			tab._nav = function(a) active = a; paint() end
			tab._layout = function(col) lb.Visible = not col; Tween(ic, {Position = col and UDim2.new(.5, -9, .5, 0) or UDim2.new(0, 14, .5, 0)}, .25) end
			self:OnRefresh(paint); paint()
			b.Activated:Connect(function() self:SelectTab(tab) end)
		else
			local stacked = o.NavStyle == "Stacked"
			local b = New("TextButton", {Size = UDim2.fromOffset(0, stacked and 50 or 40), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order, BackgroundTransparency = 1, ZIndex = 11, Parent = Pill}); Corner(b, 25)
			List(b, stacked and 2 or 7, stacked and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
			Pad(b, stacked and 14 or 14, 0, stacked and 14 or 14, 0)
			local ic, prop = MakeIcon(icon or name, stacked and 18 or 17, b); ic.LayoutOrder = 1; ic.ZIndex = 12
			local lb = New("TextLabel", {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, stacked and 11 or 16), Text = name, TextSize = stacked and 9 or 13, Font = stacked and F.GothamBold or F.GothamMedium, LayoutOrder = 2, ZIndex = 12, Parent = b})
			local active, narrow = false, false
			local function paint()
				local th = self.Theme
				Tween(b, {BackgroundTransparency = active and .82 or 1, BackgroundColor3 = th.Accent}, .25)
				Tween(lb, {TextColor3 = active and th.Accent or th.SubText}, .2)
				Tween(ic, {[prop] = active and th.Accent or th.SubText}, .2)
				if not stacked then lb.Visible = active or not narrow end
			end
			tab._nav = function(a) active = a; paint() end
			tab._layout = function(n) narrow = n; paint() end
			self:OnRefresh(paint); paint()
			b.Activated:Connect(function() self:SelectTab(tab) end)
		end

		table.insert(self.Tabs, tab)
		if not self.Current then self:SelectTab(tab) end
		return tab
	end
	function self:SelectTab(tab)
		if self.Current == tab then return end
		self.Current = tab
		for _, t in ipairs(self.Tabs) do
			local a = t == tab
			t._nav(a)
			if a then t.Page.Visible = true; t.Page.Position = UDim2.fromOffset(0, 16); Tween(t.Page, {Position = UDim2.new()}, .35) else t.Page.Visible = false end
		end
	end

	---------------------------------------------------------------- notifications
	local NH = New("Frame", {AnchorPoint = Vector2.new(IsMobile and .5 or 1, 0), Position = IsMobile and UDim2.new(.5, 0, 0, 14) or UDim2.new(1, -14, 0, 14), Size = UDim2.new(0, IsMobile and 280 or 300, 1, -28), ZIndex = 50, Parent = Gui})
	List(NH, 8, Enum.FillDirection.Vertical, IsMobile and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Right)
	function self:Notify(n)
		n = n or {}
		local colors = {info = self.Theme.Accent, success = C3(80, 205, 120), warning = C3(255, 190, 70), error = C3(255, 90, 100)}
		local col = colors[n.Type or "info"] or self.Theme.Accent
		local dur = n.Duration or 4
		local wrap = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 50, Parent = NH})
		local card = New("Frame", {Position = UDim2.new(1.2, 0, 0, 0), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = .04, ZIndex = 50, Parent = wrap})
		self:Bind(card, "BackgroundColor3", "Surface"); Corner(card, 12); Stroke(card, col, 1); Pad(card, 14, 11, 14, 0); List(card, 3)
		local hd = New("Frame", {Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1, Parent = card})
		local ic = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.fromScale(0, .5), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = col, Parent = hd}); Corner(ic, 4)
		local ti = New("TextLabel", {Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0), Text = n.Title or "Notification", Font = F.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = hd}); self:Bind(ti, "TextColor3", "Text")
		if n.Content then
			local co = New("TextLabel", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = n.Content, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, Parent = card}); self:Bind(co, "TextColor3", "SubText")
		end
		local pb = New("Frame", {Size = UDim2.new(1, 0, 0, 3), LayoutOrder = 3, Parent = card})
		local pf = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = col, Parent = pb})
		Tween(card, {Position = UDim2.new()}, .4, Enum.EasingStyle.Back)
		Tween(pf, {Size = UDim2.new(0, 0, 1, 0)}, dur, Enum.EasingStyle.Linear)
		local closed = false
		local function close()
			if closed then return end; closed = true
			Tween(card, {Position = UDim2.new(1.2, 0, 0, 0)}, .3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			task.delay(.32, function() wrap:Destroy() end)
		end
		New("TextButton", {Size = UDim2.fromScale(1, 1), ZIndex = 55, Parent = card}).Activated:Connect(close)
		task.delay(dur, close)
		return {Close = close}
	end

	---------------------------------------------------------------- music
	self.Sound = New("Sound", {Name = "ClaudeUIMusic", Volume = o.MusicVolume or .5, Parent = Gui})
	self.TrackIndex = 0
	local function norm(t) if type(t) ~= "table" then t = {Id = t} end t.Id = AssetId(t.Id or t.SoundId); return t end
	function self:SetPlaylist(l) self.Playlist = {}; for _, t in ipairs(l or {}) do table.insert(self.Playlist, norm(t)) end self:_musicChanged() end
	function self:_musicChanged() for _, f in ipairs(self._musicHooks) do pcall(f) end end
	function self:PlayTrack(i)
		if #self.Playlist == 0 then return end
		i = ((i - 1) % #self.Playlist) + 1
		self.TrackIndex = i
		local t = self.Playlist[i]
		self.Sound.SoundId = t.Id; self.Sound:Play()
		if not t.Name then
			task.spawn(function()
				local ok, info = pcall(function() return Market:GetProductInfo(tonumber(t.Id:match("%d+"))) end)
				t.Name = ok and info.Name or "Track " .. i; t.Artist = t.Artist or (ok and info.Creator and info.Creator.Name) or nil
				self:_musicChanged()
			end)
		end
		self:_musicChanged()
	end
	function self:Next() self:PlayTrack(self.TrackIndex + 1) end
	function self:Prev() self:PlayTrack(self.TrackIndex - 1) end
	function self:TogglePlay()
		if self.Sound.IsPlaying then self.Sound:Pause()
		elseif self.Sound.SoundId ~= "" and self.Sound.TimePosition > 0 then self.Sound:Resume()
		else self:PlayTrack(math.max(self.TrackIndex, 1)) end
		task.defer(function() self:_musicChanged() end)
	end
	function self:SetVolume(v) self.Sound.Volume = math.clamp(v, 0, 1) end
	self.Sound.Ended:Connect(function() self:Next() end)
	if o.Music then self:SetPlaylist(o.Music) end

	---------------------------------------------------------------- cursor
	local cur = o.Cursor or {}
	self.CursorEnabled, self.CursorSize = cur.Enabled == true, cur.Size or 14
	local CurGui = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(self.CursorSize, self.CursorSize), Visible = false, ZIndex = 100, Parent = Gui})
	local dot = cur.Image and New("ImageLabel", {Size = UDim2.fromScale(1, 1), Image = AssetId(cur.Image), ZIndex = 100, Parent = CurGui}) or New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromScale(.45, .45), ZIndex = 100, Parent = CurGui})
	local ring
	if not cur.Image then
		Corner(dot, 99); self:Bind(dot, "BackgroundColor3", "Accent")
		ring = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100, Parent = CurGui}); Corner(ring, 99)
		local rs2 = Stroke(ring, cur.Color or self.Theme.Accent, 1.5); self:Bind(rs2, "Color", "Accent")
	end
	local cpos
	function self:_applyCursor() UIS.MouseIconEnabled = not (self.CursorEnabled and self.Visible); CurGui.Visible = self.CursorEnabled and self.Visible end
	function self:SetCursor(on) self.CursorEnabled = on; self:_applyCursor() end
	function self:SetCursorSize(s) self.CursorSize = s; CurGui.Size = UDim2.fromOffset(s, s) end
	self:_applyCursor()

	---------------------------------------------------------------- input + loop
	table.insert(self._conns, UIS.InputBegan:Connect(function(i, gp)
		if self._capture then local f = self._capture; self._capture = nil; f(i) return end
		if i.UserInputType == Enum.UserInputType.MouseButton1 and ring and CurGui.Visible then
			ring.Size = UDim2.fromScale(.6, .6); Tween(ring, {Size = UDim2.fromScale(1.6, 1.6)}, .25, Enum.EasingStyle.Back)
			task.delay(.25, function() Tween(ring, {Size = UDim2.fromScale(1, 1)}, .2) end)
		end
		if gp then return end
		if i.KeyCode == self.ToggleKey then self:Toggle() return end
		for _, k in ipairs(self.KeybindObjs) do if k.Value and k.Value == i.KeyCode and k.Callback then Call(k.Callback) end end
	end))
	table.insert(self._conns, UIS.InputChanged:Connect(function(i)
		if self._move and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then self._move(i.Position) end
	end))
	table.insert(self._conns, UIS.InputEnded:Connect(function(i) if IsPress(i) then self._move = nil end end))
	local acc, frames = 0, 0
	table.insert(self._conns, RS.Heartbeat:Connect(function(dt)
		if CurGui.Visible then
			local m = UIS:GetMouseLocation(); cpos = cpos and cpos:Lerp(m, 1 - math.exp(-dt * 28)) or m
			CurGui.Position = UDim2.fromOffset(cpos.X, cpos.Y)
		end
		acc += dt; frames += 1
		if acc >= .25 then
			local fps = frames / acc; acc, frames = 0, 0
			if self.Visible and not self.Minimized then for _, f in ipairs(self._tick) do f(fps) end end
		end
	end))

	-- mobile / optional toggle button
	if IsMobile or o.ToggleButton then
		local tb = New("TextButton", {Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 0, Text = o.Logo and "" or string.sub(self.Title, 1, 1), Font = F.GothamBold, TextSize = 18, ZIndex = 60, Parent = Gui})
		self:Bind(tb, "BackgroundColor3", "Accent"); Corner(tb, 22); tb.TextColor3 = C3(255, 255, 255)
		if o.Logo then New("ImageLabel", {Size = UDim2.new(1, -14, 1, -14), Position = UDim2.fromOffset(7, 7), Image = AssetId(o.Logo), ZIndex = 61, Parent = tb}) end
		tb.Activated:Connect(function() self:Toggle() end)
	end

	function self:Destroy()
		for _, c in ipairs(self._conns) do c:Disconnect() end
		self.Sound:Stop(); self.BlurFx:Destroy(); Gui:Destroy(); UIS.MouseIconEnabled = true
	end

	---------------------------------------------------------------- config
	function self:SaveConfig(name)
		if not writefile then return false end
		pcall(function() if not isfolder("ClaudeUI") then makefolder("ClaudeUI") end end)
		local d = {}
		for f, ob in pairs(self.Flags) do if ob.Value ~= nil then d[f] = encode(ob.Value) end end
		return pcall(writefile, "ClaudeUI/" .. (name or "default") .. ".json", HttpService:JSONEncode(d))
	end
	function self:LoadConfig(name)
		if not (readfile and isfile) then return false end
		local p = "ClaudeUI/" .. (name or "default") .. ".json"
		if not isfile(p) then return false end
		local ok, d = pcall(function() return HttpService:JSONDecode(readfile(p)) end)
		if not ok then return false end
		for f, v in pairs(d) do if self.Flags[f] then self.Flags[f]:Set(decode(v)) end end
		return true
	end

	---------------------------------------------------------------- home (Main) tab
	function self:AddQuickAction(a)
		table.insert(self.QuickActions, a)
		if self._addTile then self._addTile(a) end
	end
	local function BuildHome()
		local tab = self:CreateTab(o.MainName or "Main", o.MainIcon or "home", 0)
		local page = tab.Page
		local hero = New("Frame", {Size = UDim2.new(1, 0, 0, 96), LayoutOrder = 1, ClipsDescendants = true, Parent = page})
		self:Bind(hero, "BackgroundColor3", "Surface"); Corner(hero, 14); self:Bind(Stroke(hero, self.Theme.Stroke), "Color", "Stroke")
		local ov = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(255, 255, 255), BackgroundTransparency = .84, Parent = hero}); Corner(ov, 14)
		self:BindGrad(New("UIGradient", {Rotation = 20, Parent = ov}))
		local w1 = New("TextLabel", {Position = UDim2.fromOffset(18, 14), Size = UDim2.fromOffset(200, 12), Text = "WELCOME BACK", Font = F.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = hero}); self:Bind(w1, "TextColor3", "Accent")
		local w2 = New("TextLabel", {Position = UDim2.fromOffset(18, 28), Size = UDim2.new(1, -90, 0, 28), Text = LP.DisplayName, Font = F.GothamBold, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = hero}); self:Bind(w2, "TextColor3", "Text")
		local w3 = New("TextLabel", {Position = UDim2.fromOffset(18, 60), Size = UDim2.new(1, -90, 0, 24), Text = self.Description ~= "" and self.Description or self.Title, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = hero}); self:Bind(w3, "TextColor3", "SubText")
		table.insert(self._descLbls, w3)
		if o.Logo then New("ImageLabel", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -18, .5, 0), Size = UDim2.fromOffset(52, 52), Image = AssetId(o.Logo), Parent = hero}) end

		local grid = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = page})
		local gl = New("UIGridLayout", {CellPadding = UDim2.fromOffset(10, 10), CellSize = UDim2.new(.5, -5, 0, 138), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid})
		table.insert(self._resize, function(sz)
			local cols = sz.X >= 560 and 2 or 1
			gl.CellSize = UDim2.new(1 / cols, -(10 * (cols - 1)) / cols, 0, 138)
		end)
		local function Card(title, ord)
			local f = New("Frame", {LayoutOrder = ord, Parent = grid}); self:Bind(f, "BackgroundColor3", "Surface"); Corner(f, 12); self:Bind(Stroke(f, self.Theme.Stroke), "Color", "Stroke")
			local t = New("TextLabel", {Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 14), Text = string.upper(title), Font = F.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = f}); self:Bind(t, "TextColor3", "SubText")
			return f
		end
		local function Txt(p, props, key) local l = New("TextLabel", props); l.Parent = p; self:Bind(l, "TextColor3", key or "Text"); return l end

		-- performance
		local pc = Card("Performance", 1)
		local fpsL = Txt(pc, {Position = UDim2.fromOffset(14, 26), Size = UDim2.fromOffset(90, 34), Text = "--", Font = F.GothamBold, TextSize = 30, TextXAlignment = Enum.TextXAlignment.Left})
		Txt(pc, {Position = UDim2.fromOffset(14, 58), Size = UDim2.fromOffset(60, 12), Text = "FPS", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, "SubText")
		local pingL = Txt(pc, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 36), Size = UDim2.fromOffset(110, 16), Text = "-- ms", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right}, "SubText")
		local spark = New("Frame", {Position = UDim2.new(0, 14, 1, -66), Size = UDim2.new(1, -28, 0, 52), Parent = pc})
		local bars, hist = {}, {}
		for i = 1, 24 do
			hist[i] = 0
			local b = New("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / 24, 1, 1, 0), Size = UDim2.new(1 / 24, -2, 0, 2), Parent = spark}); Corner(b, 2); self:Bind(b, "BackgroundColor3", "Accent"); bars[i] = b
		end
		table.insert(self._tick, function(fps)
			if self.Current ~= tab then return end
			fpsL.Text = tostring(math.floor(fps + .5))
			local ok, ping = pcall(function() return StatsSvc.Network.ServerStatsItem["Data Ping"]:GetValue() end)
			pingL.Text = (ok and math.floor(ping) or "--") .. " ms"
			table.remove(hist, 1); table.insert(hist, math.clamp(fps / 90, .04, 1))
			for i, b in ipairs(bars) do Tween(b, {Size = UDim2.new(1 / 24, -2, hist[i], 0)}, .2) end
		end)

		-- profile
		local pr = Card("Profile", 2)
		local av = New("ImageLabel", {Position = UDim2.fromOffset(14, 32), Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 0, Parent = pr}); Corner(av, 28); self:Bind(av, "BackgroundColor3", "Surface2")
		task.spawn(function() local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end) if ok then av.Image = img end end)
		Txt(pr, {Position = UDim2.fromOffset(80, 38), Size = UDim2.new(1, -94, 0, 18), Text = LP.DisplayName, Font = F.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
		Txt(pr, {Position = UDim2.fromOffset(80, 58), Size = UDim2.new(1, -94, 0, 14), Text = "@" .. LP.Name, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, "SubText")
		local chips = New("Frame", {Position = UDim2.new(0, 14, 1, -38), Size = UDim2.new(1, -28, 0, 26), Parent = pr}); List(chips, 6, Enum.FillDirection.Horizontal)
		local function Chip(t)
			local c = New("TextLabel", {Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0, Text = t, TextSize = 11, Parent = chips}); Corner(c, 13); Pad(c, 10, 0)
			self:Bind(c, "BackgroundColor3", "Surface2"); self:Bind(c, "TextColor3", "Text"); return c
		end
		Chip("Account " .. LP.AccountAge .. "d")
		local plc = Chip(#Players:GetPlayers() .. " players")
		table.insert(self._tick, function() plc.Text = #Players:GetPlayers() .. " players" end)

		-- music
		local mc = Card("Now playing", 3)
		local tn = Txt(mc, {Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -28, 0, 18), Text = "Nothing playing", Font = F.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
		local ts = Txt(mc, {Position = UDim2.fromOffset(14, 47), Size = UDim2.new(1, -28, 0, 14), Text = #self.Playlist > 0 and "Press play" or "Add a playlist with Music = {...}", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, "SubText")
		local pbar = New("Frame", {Position = UDim2.fromOffset(14, 72), Size = UDim2.new(1, -28, 0, 4), Parent = mc}); Corner(pbar, 2); self:Bind(pbar, "BackgroundColor3", "Stroke")
		local pfill = New("Frame", {Size = UDim2.fromScale(0, 1), Parent = pbar}); Corner(pfill, 2); self:Bind(pfill, "BackgroundColor3", "Accent")
		local ctr = New("Frame", {AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -8), Size = UDim2.fromOffset(150, 38), Parent = mc}); List(ctr, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local function CB(g, ord, big, fn)
			local b = New("TextButton", {Size = UDim2.fromOffset(big and 38 or 30, big and 38 or 30), BackgroundTransparency = 0, Text = g, Font = F.GothamBold, TextSize = 13, LayoutOrder = ord, Parent = ctr}); Corner(b, 20)
			self:Bind(b, "BackgroundColor3", big and "Accent" or "Surface2"); b.TextColor3 = big and C3(255, 255, 255) or self.Theme.Text
			b.Activated:Connect(fn)
			b.MouseEnter:Connect(function() Tween(b, {Size = UDim2.fromOffset((big and 38 or 30) + 3, (big and 38 or 30) + 3)}, .12) end)
			b.MouseLeave:Connect(function() Tween(b, {Size = UDim2.fromOffset(big and 38 or 30, big and 38 or 30)}, .12) end)
			return b
		end
		CB("◀", 1, false, function() self:Prev() end)
		local pp = CB("▶", 2, true, function() self:TogglePlay() end)
		CB("▶▶", 3, false, function() self:Next() end)
		local function mUpd()
			local t = self.Playlist[self.TrackIndex]
			tn.Text = t and (t.Name or "Loading...") or "Nothing playing"
			ts.Text = t and (t.Artist or (self.Sound.IsPlaying and "Playing" or "Paused")) or ts.Text
			pp.Text = self.Sound.IsPlaying and "II" or "▶"
		end
		table.insert(self._musicHooks, mUpd)
		table.insert(self._tick, function()
			local L = self.Sound.TimeLength
			if L > 0 then Tween(pfill, {Size = UDim2.fromScale(self.Sound.TimePosition / L, 1)}, .25, Enum.EasingStyle.Linear) end
		end)

		-- quick actions
		local qa = Card("Quick actions", 4)
		local qs = New("ScrollingFrame", {Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 1, -40), ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = qa})
		New("UIGridLayout", {CellPadding = UDim2.fromOffset(8, 8), CellSize = UDim2.new(1 / 3, -6, 0, 60), SortOrder = Enum.SortOrder.LayoutOrder, Parent = qs})
		self._addTile = function(a)
			local t = New("TextButton", {BackgroundTransparency = 0, Parent = qs}); Corner(t, 10); self:Bind(t, "BackgroundColor3", "Surface2")
			local ic, prop = MakeIcon(a.Icon or a.Name, 18, t); ic.AnchorPoint = Vector2.new(.5, 0); ic.Position = UDim2.new(.5, 0, 0, 9)
			self:Bind(ic, prop, "Accent")
			local l = New("TextLabel", {Position = UDim2.new(0, 0, 1, -22), Size = UDim2.new(1, 0, 0, 14), Text = a.Name, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Parent = t}); self:Bind(l, "TextColor3", "Text")
			t.Activated:Connect(function()
				Tween(t, {BackgroundColor3 = self.Theme.Accent}, .08); task.delay(.1, function() Tween(t, {BackgroundColor3 = self.Theme.Surface2}, .3) end)
				Call(a.Callback)
			end)
		end
		for _, a in ipairs(self.QuickActions) do self._addTile(a) end
		return tab
	end

	---------------------------------------------------------------- settings tab
	local function BuildSettings()
		local t = self:CreateTab(o.SettingsName or "Settings", "settings", 1000)
		local ap = t:AddSection("Appearance")
		local names = {}
		for n in pairs(Themes) do table.insert(names, n) end
		table.sort(names)
		self._pickers = {}
		ap:AddDropdown({Name = "Theme", Options = names, Default = self.ThemeName, Flag = "ClaudeUI_Theme", Callback = function(v) self:SetTheme(v) end})
		self._pickers.Accent = ap:AddColorPicker({Name = "Accent color", Default = self.Theme.Accent, Flag = "ClaudeUI_Accent", Callback = function(c) self:SetThemeColor("Accent", c) end})
		self._pickers.Accent2 = ap:AddColorPicker({Name = "Secondary color", Default = self.Theme.Accent2, Flag = "ClaudeUI_Accent2", Callback = function(c) self:SetThemeColor("Accent2", c) end})
		ap:AddSlider({Name = "Window opacity", Min = 20, Max = 100, Default = self.Opacity * 100, Suffix = "%", Flag = "ClaudeUI_Opacity", Callback = function(v) self:SetOpacity(v / 100) end})
		ap:AddToggle({Name = "Background blur", Default = self.BlurOn, Flag = "ClaudeUI_Blur", Callback = function(v) self:SetBlur(v) end})
		ap:AddSlider({Name = "Blur amount", Min = 4, Max = 40, Default = self.BlurAmount, Flag = "ClaudeUI_BlurAmt", Callback = function(v) self:SetBlur(self.BlurOn, v) end})
		local ip = t:AddSection("Input")
		ip:AddKeybind({Name = "Toggle UI key", Default = self.ToggleKey, Flag = "ClaudeUI_Key", OnChanged = function(k) if k then self:SetToggleKey(k) end end})
		ip:AddToggle({Name = "Custom cursor", Default = self.CursorEnabled, Flag = "ClaudeUI_Cursor", Callback = function(v) self:SetCursor(v) end})
		ip:AddSlider({Name = "Cursor size", Min = 8, Max = 32, Default = self.CursorSize, Flag = "ClaudeUI_CursorSize", Callback = function(v) self:SetCursorSize(v) end})
		local au = t:AddSection("Audio")
		au:AddSlider({Name = "Music volume", Min = 0, Max = 100, Default = self.Sound.Volume * 100, Suffix = "%", Flag = "ClaudeUI_Volume", Callback = function(v) self:SetVolume(v / 100) end})
		local cf = t:AddSection("Config")
		local cname = "default"
		cf:AddInput({Name = "Config name", Default = cname, Callback = function(v) cname = v end})
		cf:AddButton({Name = "Save config", Callback = function() self:Notify({Title = "Config", Content = self:SaveConfig(cname) and "Saved " .. cname or "Saving unsupported", Type = "success"}) end})
		cf:AddButton({Name = "Load config", Callback = function() self:Notify({Title = "Config", Content = self:LoadConfig(cname) and "Loaded " .. cname or "Config not found", Type = "info"}) end})
		cf:AddButton({Name = "Destroy UI", Callback = function() self:Destroy() end})
	end

	-- defaults
	self:AddQuickAction({Name = "Rejoin", Icon = "refresh", Callback = function() TeleportService:Teleport(game.PlaceId, LP) end})
	self:AddQuickAction({Name = "Copy JobId", Icon = "copy", Callback = function() if setclipboard then setclipboard(game.JobId) end self:Notify({Title = "Copied", Content = "Server JobId copied", Type = "success"}) end})
	self:AddQuickAction({Name = "Reset", Icon = "reset", Callback = function() local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health = 0 end end})

	if o.Home == nil then o.Home = opus end
	if o.Home then BuildHome() end
	if o.Settings ~= false then BuildSettings() end
	for _, f in ipairs(self._resize) do f(self.Size) end
	self:_applyBlur()
	if o.Intro ~= false then self:SetVisible(true) end
	if o.Notify ~= false then task.delay(.4, function() self:Notify({Title = self.Title, Content = "Loaded. Press " .. self.ToggleKey.Name .. " to toggle the UI.", Type = "info"}) end) end
	return self
end

return ClaudeUI

--[[ EXAMPLE
local ClaudeUI = loadstring(readfile("ClaudeUILib.lua"))()
local Win = ClaudeUI:CreateWindow({
	Title = "My Hub", Subtitle = "v1.0", Description = "Made with Claude UI Lib",
	Style = "Opus",            -- or "Haiku"
	NavStyle = "Inline",       -- Opus: "Inline" = (Logo) Title, "Stacked" = logo over small title
	Theme = "Midnight", Blur = true, Opacity = .96, Keybind = Enum.KeyCode.RightShift,
	Cursor = {Enabled = false}, Music = {{Name = "Track", Id = 1837879082}},
})
local Tab = Win:CreateTab("Combat", "star")
local S = Tab:AddSection("Aimbot")
S:AddToggle({Name = "Enabled", Flag = "aim", Callback = function(v) print(v) end})
S:AddSlider({Name = "FOV", Min = 10, Max = 360, Default = 90, Flag = "fov"})
S:AddDropdown({Name = "Part", Options = {"Head", "Torso"}, Default = "Head"})
S:AddKeybind({Name = "Key", Default = Enum.KeyCode.E, Callback = function() print("pressed") end})
Win:Notify({Title = "Hello", Content = "It works", Type = "success"})
]]
