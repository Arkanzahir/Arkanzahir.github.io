--========================================================
-- File: StarterPlayerScripts/SettingsTopRight.client.lua (fixed)
--========================================================
-- Settings (kanan) + Freecam (kiri) berdampingan otomatis saat Settings dibuka.
-- Freecam all-devices (Keyboard/Mouse, Touch, Gamepad), UI modern autoscale.
-- Hide UI hanya mematikan ScreenGui custom (CoreGui aman). Animasi panel stabil.

-- IMPORTANT FIX NOTES:
-- - Replaced Lua 5.1-incompatible operators (+=, -=) with explicit assignments.
-- - Avoided :Once on RBXScriptSignal; use :Connect and disconnect guards.
-- - Protected references to functions before reassignments.
-- - Debounced panel open/close and height calculations.
-- - Avoided creating instances with nil parents; ensured ReplicatedStorage folders exist.
-- - Added defensive checks for camera existence.

local RunService = game:GetService("RunService")
if not RunService:IsClient() then return end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local LOCAL_PLAYER = Players.LocalPlayer
local playerGui = LOCAL_PLAYER:WaitForChild("PlayerGui")

-- Ensure folders/remotes
local sys = ReplicatedStorage:FindFirstChild("SettingsSystem")
if not sys then
	sys = Instance.new("Folder")
	sys.Name = "SettingsSystem"
	sys.Parent = ReplicatedStorage
end
local SettingsCmd = sys:FindFirstChild("SettingsCmd")
if not SettingsCmd then
	SettingsCmd = Instance.new("RemoteEvent")
	SettingsCmd.Name = "SettingsCmd"
	SettingsCmd.Parent = sys
end

-- =========================
-- Personal Time (per-pemain)
-- =========================
local TimePersonal = {
	paused = false,
	cycleMinutes = 20,
	tickInterval = 0.15,
	hoursPerSecond = 0,
	_acc = 0,
	_conn = nil,
}

local function recomputeHPS()
	local secondsPerCycle = math.max(1, TimePersonal.cycleMinutes * 60)
	TimePersonal.hoursPerSecond = 24 / secondsPerCycle
end
recomputeHPS()

local function ensurePersonalLoop()
	if TimePersonal._conn then return end
	TimePersonal._conn = RunService.Heartbeat:Connect(function(dt)
		if TimePersonal.paused then return end
		TimePersonal._acc = TimePersonal._acc + dt
		if TimePersonal._acc >= TimePersonal.tickInterval then
			local step = TimePersonal._acc
			TimePersonal._acc = 0
			Lighting.ClockTime = (Lighting.ClockTime + TimePersonal.hoursPerSecond * step) % 24
		end
	end)
end
ensurePersonalLoop()

-- =========================
-- Helpers UI
-- =========================
local function cooldown(minDelay)
	local last = 0
	return function()
		local now = os.clock()
		if now - last < minDelay then return false end
		last = now
		return true
	end
end

local canToggle = cooldown(0.2)
local canClick  = cooldown(0.12)

local function viewport()
	local cam = workspace.CurrentCamera
	if cam then return cam.ViewportSize end
	return Vector2.new(1280, 720)
end

local function getDeviceType()
	local isConsole = UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
	if isConsole then return "console" end
	if UserInputService.TouchEnabled then return "mobile" end
	return "desktop"
end

local function getUISizes()
	local device = getDeviceType()
	local vp = viewport()
	local base = {
		cornerRadius = 10, padding = 8, spacing = 6,
		headerFontSize = 16, fontSize = 14, buttonHeight = 32,
		toggleSize = 34, toastWidth = 300, toastFontSize = 13,
		panelMaxHeightFrac = 0.6,
		gapBetweenPanels = 8,
	}
	if device == "mobile" then
		base.headerFontSize = 15; base.fontSize = 13; base.buttonHeight = 30
		base.toggleSize = 34; base.toastWidth = 230; base.toastFontSize = 12
	elseif device == "console" then
		base.headerFontSize = 16; base.fontSize = 14; base.buttonHeight = 30
		base.toggleSize = 36; base.toastWidth = 260; base.toastFontSize = 12
	end
	local idealFrac = (device == "mobile") and 0.44 or (device == "console") and 0.34 or 0.30
	local idealWidth = math.floor(vp.X * idealFrac)
	local minW = (device == "mobile") and 160 or (device == "console") and 200 or 240
	local maxW = (device == "mobile") and 260 or (device == "console") and 320 or 360
	if maxW < minW then maxW = minW end
	base.settingsPanelWidth = math.clamp(idealWidth, minW, maxW)
	base.freecamPanelWidth  = base.settingsPanelWidth
	return base
end

local sizes = getUISizes()

-- GUI root
local gui = Instance.new("ScreenGui")
gui.Name = "SettingsTopRight"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 2100
gui.Parent = playerGui

-- Toast
local toastRoot = Instance.new("Frame")
toastRoot.Name = "ToastRoot"
toastRoot.AnchorPoint = Vector2.new(1,1)
toastRoot.Position = UDim2.new(1, -8, 1, -8)
toastRoot.BackgroundTransparency = 1
toastRoot.Size = UDim2.new(0, sizes.toastWidth, 0, 0)
toastRoot.ZIndex = 70
toastRoot.Parent = gui
local toastList = Instance.new("UIListLayout")
toastList.FillDirection = Enum.FillDirection.Vertical
toastList.HorizontalAlignment = Enum.HorizontalAlignment.Right
toastList.VerticalAlignment = Enum.VerticalAlignment.Bottom
toastList.Padding = UDim.new(0, 6)
toastList.Parent = toastRoot

local function showToast(text)
	local item = Instance.new("TextLabel")
	item.Name = "Toast"
	item.BackgroundColor3 = Color3.fromRGB(26,28,36)
	item.Text = text
	item.Font = Enum.Font.GothamBold
	item.TextSize = sizes.toastFontSize
	item.TextColor3 = Color3.fromRGB(235,236,245)
	item.TextWrapped = true
	item.AutomaticSize = Enum.AutomaticSize.Y
	item.Size = UDim2.new(0, sizes.toastWidth, 0, 0)
	item.ZIndex = 71
	item.Parent = toastRoot
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, sizes.cornerRadius); c.Parent = item
	local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(70,72,90); s.Thickness = 1; s.Parent = item
	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.PaddingTop = UDim.new(0, 6); pad.PaddingBottom = UDim.new(0, 6); pad.Parent = item
	item.BackgroundTransparency = 1; item.TextTransparency = 1
	TweenService:Create(item, TweenInfo.new(0.15), {BackgroundTransparency = 0, TextTransparency = 0}):Play()
	task.delay(2, function()
		local t = TweenService:Create(item, TweenInfo.new(0.15), {BackgroundTransparency = 1, TextTransparency = 1})
		t:Play()
		t.Completed:Connect(function()
			if item and item.Parent then item:Destroy() end
		end)
	end)
end

-- Top bar kanan (FPS + Settings)
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.BackgroundTransparency = 1
topBar.Size = UDim2.new(1, -16, 0, sizes.toggleSize)
topBar.Position = UDim2.new(0, 8, 0, 8)
topBar.ZIndex = 50
topBar.Parent = gui

local rightGroup = Instance.new("Frame")
rightGroup.Name = "RightGroup"
rightGroup.BackgroundTransparency = 1
rightGroup.AnchorPoint = Vector2.new(1,0)
rightGroup.Position = UDim2.new(1, 0, 0, 0)
rightGroup.Size = UDim2.new(0, sizes.toggleSize * 2 + 12 + 80, 1, 0)
rightGroup.ZIndex = 50
rightGroup.Parent = topBar

local rightList = Instance.new("UIListLayout")
rightList.FillDirection = Enum.FillDirection.Horizontal
rightList.HorizontalAlignment = Enum.HorizontalAlignment.Right
rightList.VerticalAlignment = Enum.VerticalAlignment.Center
rightList.Padding = UDim.new(0, 6)
rightList.Parent = rightGroup

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Name = "FPS"
fpsLabel.BackgroundColor3 = Color3.fromRGB(26,28,36)
fpsLabel.Text = "FPS: 60"
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextSize = sizes.fontSize
fpsLabel.TextColor3 = Color3.fromRGB(235,236,245)
fpsLabel.AutomaticSize = Enum.AutomaticSize.X
fpsLabel.Size = UDim2.new(0, 0, 1, 0)
fpsLabel.Visible = false
fpsLabel.ZIndex = 50
fpsLabel.Parent = rightGroup
local c_fps = Instance.new("UICorner"); c_fps.CornerRadius = UDim.new(0, sizes.cornerRadius); c_fps.Parent = fpsLabel
local s_fps = Instance.new("UIStroke"); s_fps.Color = Color3.fromRGB(70,72,90); s_fps.Thickness = 1; s_fps.Parent = fpsLabel
local pad_fps = Instance.new("UIPadding"); pad_fps.PaddingLeft = UDim.new(0, 8); pad_fps.PaddingRight = UDim.new(0, 8); pad_fps.Parent = fpsLabel

local settingsToggleBtn = Instance.new("TextButton")
settingsToggleBtn.Name = "SettingsToggle"
settingsToggleBtn.Text = ""
settingsToggleBtn.BackgroundColor3 = Color3.fromRGB(26,28,36)
settingsToggleBtn.AutoButtonColor = true
settingsToggleBtn.Size = UDim2.new(0, sizes.toggleSize, 1, 0)
settingsToggleBtn.ZIndex = 50
settingsToggleBtn.Parent = rightGroup
local c_st = Instance.new("UICorner"); c_st.CornerRadius = UDim.new(0, sizes.cornerRadius); c_st.Parent = settingsToggleBtn
local s_st = Instance.new("UIStroke"); s_st.Color = Color3.fromRGB(70,72,90); s_st.Thickness = 1; s_st.Parent = settingsToggleBtn

local settingsBadge = Instance.new("TextLabel")
settingsBadge.Name = "Badge"
settingsBadge.BackgroundTransparency = 1
settingsBadge.Text = "⚙️"
settingsBadge.Font = Enum.Font.GothamBold
settingsBadge.TextScaled = true
settingsBadge.TextColor3 = Color3.fromRGB(255,255,255)
settingsBadge.AnchorPoint = Vector2.new(0.5, 0.5)
settingsBadge.Position = UDim2.new(0.5, 0, 0.5, 0)
settingsBadge.Size = UDim2.new(0, math.floor(sizes.toggleSize*0.7), 0, math.floor(sizes.toggleSize*0.7))
settingsBadge.ZIndex = 51
settingsBadge.Parent = settingsToggleBtn

-- Scrim
local scrim = Instance.new("TextButton")
scrim.Name = "Scrim"
scrim.Text = ""
scrim.AutoButtonColor = false
scrim.BackgroundColor3 = Color3.fromRGB(0,0,0)
scrim.BackgroundTransparency = 1
scrim.Visible = false
scrim.Active = true
scrim.ZIndex = 40
scrim.Size = UDim2.new(1,0,1,0)
scrim.Parent = gui

-- LookPad (mobile look)
local lookPad = Instance.new("TextButton")
lookPad.Name = "FreecamLookPad"
lookPad.Text = ""
lookPad.AutoButtonColor = false
lookPad.BackgroundTransparency = 1
lookPad.BackgroundColor3 = Color3.fromRGB(0,0,0)
lookPad.Visible = false
lookPad.Active = true
lookPad.ZIndex = 41
lookPad.Size = UDim2.new(1,0,1,0)
lookPad.Parent = gui

-- Panel Settings (kanan)
local settingsPanel = Instance.new("Frame")
settingsPanel.Name = "SettingsPanel"
settingsPanel.BackgroundColor3 = Color3.fromRGB(20,22,30)
settingsPanel.AnchorPoint = Vector2.new(1,0)
settingsPanel.Position = UDim2.new(1, -8, 0, sizes.toggleSize + 16)
settingsPanel.Size = UDim2.new(0, sizes.settingsPanelWidth, 0, 0)
settingsPanel.Visible = false
settingsPanel.ClipsDescendants = true
settingsPanel.ZIndex = 45
settingsPanel.Parent = gui
local c_sp = Instance.new("UICorner"); c_sp.CornerRadius = UDim.new(0, sizes.cornerRadius); c_sp.Parent = settingsPanel
local s_sp = Instance.new("UIStroke"); s_sp.Color = Color3.fromRGB(70,72,90); s_sp.Thickness = 1; s_sp.Parent = settingsPanel

local settingsContainer = Instance.new("ScrollingFrame")
settingsContainer.Name = "Container"
settingsContainer.Active = true
settingsContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsContainer.CanvasSize = UDim2.new(0,0,0,0)
settingsContainer.ScrollBarThickness = 4
settingsContainer.BackgroundTransparency = 1
settingsContainer.Size = UDim2.new(1, -12, 1, -12)
settingsContainer.Position = UDim2.new(0, 6, 0, 6)
settingsContainer.ZIndex = 46
settingsContainer.Parent = settingsPanel

local settingsList = Instance.new("UIListLayout")
settingsList.Padding = UDim.new(0, sizes.spacing)
settingsList.SortOrder = Enum.SortOrder.LayoutOrder
settingsList.Parent = settingsContainer

-- Header Settings + tombol Freecam
local settingsHeader = Instance.new("Frame")
settingsHeader.Name = "Header"
settingsHeader.BackgroundTransparency = 1
settingsHeader.Size = UDim2.new(1,0,0, sizes.buttonHeight)
settingsHeader.ZIndex = 47
settingsHeader.Parent = settingsContainer

local settingsHeaderLabel = Instance.new("TextLabel")
settingsHeaderLabel.Name = "Title"
settingsHeaderLabel.BackgroundTransparency = 1
settingsHeaderLabel.Size = UDim2.new(1, -(sizes.buttonHeight + 6), 1, 0)
settingsHeaderLabel.Font = Enum.Font.GothamBold
settingsHeaderLabel.TextSize = sizes.headerFontSize
settingsHeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
settingsHeaderLabel.TextColor3 = Color3.fromRGB(235,236,245)
settingsHeaderLabel.Text = "Settings"
settingsHeaderLabel.Parent = settingsHeader

local headerFreecamBtn = Instance.new("TextButton")
headerFreecamBtn.Name = "OpenFreecamPanel"
headerFreecamBtn.Text = "🎥"
headerFreecamBtn.Font = Enum.Font.GothamBold
headerFreecamBtn.TextScaled = true
headerFreecamBtn.TextColor3 = Color3.fromRGB(255,255,255)
headerFreecamBtn.BackgroundColor3 = Color3.fromRGB(28,30,40)
headerFreecamBtn.AutoButtonColor = true
headerFreecamBtn.AnchorPoint = Vector2.new(1,0)
headerFreecamBtn.Position = UDim2.new(1, 0, 0, 0)
headerFreecamBtn.Size = UDim2.new(0, sizes.buttonHeight, 0, sizes.buttonHeight)
headerFreecamBtn.ZIndex = 47
headerFreecamBtn.Parent = settingsHeader
local c_hf = Instance.new("UICorner"); c_hf.CornerRadius = UDim.new(0, sizes.cornerRadius); c_hf.Parent = headerFreecamBtn
local s_hf = Instance.new("UIStroke"); s_hf.Color = Color3.fromRGB(58,60,74); s_hf.Thickness = 1; s_hf.Parent = headerFreecamBtn

local function makeSettingsRow(text)
	local btn = Instance.new("TextButton")
	btn.Name = "Row_"..text
	btn.Text = text
	btn.Font = Enum.Font.Gotham
	btn.TextSize = sizes.fontSize
	btn.TextColor3 = Color3.fromRGB(230,232,240)
	btn.BackgroundColor3 = Color3.fromRGB(28,30,40)
	btn.AutoButtonColor = true
	btn.Size = UDim2.new(1,0,0, sizes.buttonHeight)
	btn.ZIndex = 46
	btn.Parent = settingsContainer
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, sizes.cornerRadius); c.Parent = btn
	local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(58,60,74); s.Thickness = 1; s.Parent = btn
	return btn
end

-- Rows Settings
local rowHigh   = makeSettingsRow("Grafik: High")
local rowLow    = makeSettingsRow("Grafik: Low")
local rowPagi   = makeSettingsRow("Waktu: Pagi")
local rowSiang  = makeSettingsRow("Waktu: Siang")
local rowSore   = makeSettingsRow("Waktu: Sore")
local rowMalam  = makeSettingsRow("Waktu: Malam")
local rowHideUi = makeSettingsRow("Hide UI: ON/OFF")
local rowFps    = makeSettingsRow("FPS: Show/Hide")
local rowHideOverhead = makeSettingsRow("Hide Overhead: ON/OFF")
local rowStartTime = makeSettingsRow("Start Time (Personal)")
local rowStopTime  = makeSettingsRow("Stop Time (Personal)")
local rowPOVMinus = makeSettingsRow("POV Distance -")
local rowPOVPlus  = makeSettingsRow("POV Distance +")

-- Panel Freecam (kiri), berdampingan
local freecamPanel = Instance.new("Frame")
freecamPanel.Name = "FreecamPanel"
freecamPanel.BackgroundColor3 = Color3.fromRGB(20,22,30)
freecamPanel.AnchorPoint = Vector2.new(1,0)
freecamPanel.Size = UDim2.new(0, sizes.freecamPanelWidth, 0, 0)
freecamPanel.Visible = false
freecamPanel.ClipsDescendants = true
freecamPanel.ZIndex = 45
freecamPanel.Parent = gui
local c_fp = Instance.new("UICorner"); c_fp.CornerRadius = UDim.new(0, sizes.cornerRadius); c_fp.Parent = freecamPanel
local s_fp = Instance.new("UIStroke"); s_fp.Color = Color3.fromRGB(70,72,90); s_fp.Thickness = 1; s_fp.Parent = freecamPanel

local function positionFreecamBesideSettings()
	local gap = sizes.gapBetweenPanels or 8
	freecamPanel.Position = UDim2.new(1, -(sizes.settingsPanelWidth + gap + 8), 0, sizes.toggleSize + 16)
end
positionFreecamBesideSettings()

local freecamContainer = Instance.new("ScrollingFrame")
freecamContainer.Name = "Container"
freecamContainer.Active = true
freecamContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
freecamContainer.CanvasSize = UDim2.new(0,0,0,0)
freecamContainer.ScrollBarThickness = 4
freecamContainer.BackgroundTransparency = 1
freecamContainer.Size = UDim2.new(1, -12, 1, -12)
freecamContainer.Position = UDim2.new(0, 6, 0, 6)
freecamContainer.ZIndex = 46
freecamContainer.Parent = freecamPanel

local freecamList = Instance.new("UIListLayout")
freecamList.Padding = UDim.new(0, sizes.spacing)
freecamList.SortOrder = Enum.SortOrder.LayoutOrder
freecamList.Parent = freecamContainer

local function makeFreecamRow(text)
	local btn = Instance.new("TextButton")
	btn.Name = "Row_"..text
	btn.Text = text
	btn.Font = Enum.Font.Gotham
	btn.TextSize = sizes.fontSize
	btn.TextColor3 = Color3.fromRGB(230,232,240)
	btn.BackgroundColor3 = Color3.fromRGB(28,30,40)
	btn.AutoButtonColor = true
	btn.Size = UDim2.new(1,0,0, sizes.buttonHeight)
	btn.ZIndex = 46
	btn.Parent = freecamContainer
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, sizes.cornerRadius); c.Parent = btn
	local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(58,60,74); s.Thickness = 1; s.Parent = btn
	return btn
end

-- Settings state
local OverheadFolder = ReplicatedStorage:FindFirstChild("Overhead")
if not OverheadFolder then
	OverheadFolder = Instance.new("Folder")
	OverheadFolder.Name = "Overhead"
	OverheadFolder.Parent = ReplicatedStorage
end
local OverheadCommand = OverheadFolder:FindFirstChild("OverheadCommand")
if not OverheadCommand then
	OverheadCommand = Instance.new("BindableEvent")
	OverheadCommand.Name = "OverheadCommand"
	OverheadCommand.Parent = OverheadFolder
end
local OverheadHiddenValue = OverheadFolder:FindFirstChild("OverheadHidden")
if not OverheadHiddenValue then
	OverheadHiddenValue = Instance.new("BoolValue")
	OverheadHiddenValue.Name = "OverheadHidden"
	OverheadHiddenValue.Value = false
	OverheadHiddenValue.Parent = OverheadFolder
end

local settings = {
	backup = nil,
	lowActive = false,
	hideUi = false,
	fpsVisible = false,
	overheadHidden = OverheadHiddenValue.Value,
}

-- Snapshot/restore Lighting
local postEffectStates = nil
local function snapshotDefaults()
	if settings.backup then return end
	postEffectStates = {}
	for _,child in ipairs(Lighting:GetChildren()) do
		if child:IsA("PostEffect") then postEffectStates[child] = child.Enabled end
	end
	settings.backup = {
		GlobalShadows = Lighting.GlobalShadows,
		Brightness = Lighting.Brightness,
		FogEnd = Lighting.FogEnd,
		ClockTime = Lighting.ClockTime,
	}
end

local function restorePostEffects()
	if not postEffectStates then return end
	for inst, enabled in pairs(postEffectStates) do
		if inst and inst.Parent == Lighting then inst.Enabled = enabled end
	end
end

-- Actions Settings
local function applyHigh()
	snapshotDefaults()
	local b = settings.backup
	Lighting.GlobalShadows = b.GlobalShadows
	Lighting.Brightness = b.Brightness
	Lighting.FogEnd = b.FogEnd
	restorePostEffects()
	settings.lowActive = false
	pcall(function() SettingsCmd:FireServer({ action = "High" }) end)
	showToast("Grafik: High")
end

local function applyLow()
	snapshotDefaults()
	Lighting.GlobalShadows = false
	Lighting.Brightness = 1
	Lighting.FogEnd = 100
	for _,child in ipairs(Lighting:GetChildren()) do
		if child:IsA("PostEffect") then child.Enabled = false end
	end
	settings.lowActive = true
	pcall(function() SettingsCmd:FireServer({ action = "Low" }) end)
	showToast("Grafik: Low (Boost FPS)")
end

-- Preset waktu: set manual + auto-cycle STOP
local function stopAutoAndSet(hour, label)
	TimePersonal.paused = true
	Lighting.ClockTime = hour % 24
	pcall(function()
		SettingsCmd:FireServer({ action = label })
		SettingsCmd:FireServer({ action = "Time_Set", value = hour })
	end)
	showToast(("Waktu: %s (Manual) — Auto loop STOP"):format(label))
end
local function setPagi()  stopAutoAndSet(7.0,  "Pagi")  end
local function setSiang() stopAutoAndSet(12.0, "Siang") end
local function setSore()  stopAutoAndSet(17.0, "Sore")  end
local function setMalam() stopAutoAndSet(0.0,  "Malam") end

-- Hide UI (ScreenGui custom saja)
local hiddenGuis = {}
local function setHideUi(on)
	settings.hideUi = on
	if on then
		hiddenGuis = {}
		for _, sg in ipairs(playerGui:GetChildren()) do
			if sg ~= gui and sg:IsA("ScreenGui") and sg.Enabled ~= false then
				hiddenGuis[sg] = true
				sg.Enabled = false
			end
		end
	else
		for sg, _ in pairs(hiddenGuis) do
			if sg.Parent then
				sg.Enabled = true
			end
		end
		hiddenGuis = {}
	end
	pcall(function() SettingsCmd:FireServer({ action = on and "Hide_On" or "Hide_Off" }) end)
	showToast(on and "Hide UI: ON" or "Hide UI: OFF")
end

local function setHideOverhead(on)
	settings.overheadHidden = on
	pcall(function() OverheadCommand:Fire({ action = "set", hidden = on }) end)
	pcall(function() SettingsCmd:FireServer({ action = on and "Overhead_Off" or "Overhead_On" }) end)
	showToast(on and "Overhead: Hidden" or "Overhead: Shown")
end

local function setFpsVisible(on)
	settings.fpsVisible = on
	fpsLabel.Visible = on
	showToast(on and "FPS: ON" or "FPS: OFF")
end

-- Tombol Start/Stop personal
local function doStartTime()
	TimePersonal.paused = false
	pcall(function() SettingsCmd:FireServer({ action = "Time_Start" }) end)
	showToast("Personal Time: START (Auto loop ON)")
end
local function doStopTime()
	TimePersonal.paused = true
	pcall(function() SettingsCmd:FireServer({ action = "Time_Stop" }) end)
	showToast("Personal Time: STOP (Auto loop OFF)")
end

-- Wire rows
rowHigh.MouseButton1Click:Connect(function() if not canClick() then return end applyHigh() end)
rowLow.MouseButton1Click:Connect(function() if not canClick() then return end applyLow() end)
rowPagi.MouseButton1Click:Connect(function() if not canClick() then return end setPagi() end)
rowSiang.MouseButton1Click:Connect(function() if not canClick() then return end setSiang() end)
rowSore.MouseButton1Click:Connect(function() if not canClick() then return end setSore() end)
rowMalam.MouseButton1Click:Connect(function() if not canClick() then return end setMalam() end)
rowHideUi.MouseButton1Click:Connect(function() if not canClick() then return end setHideUi(not settings.hideUi) end)
rowFps.MouseButton1Click:Connect(function() if not canClick() then return end setFpsVisible(not settings.fpsVisible) end)
rowHideOverhead.MouseButton1Click:Connect(function() if not canClick() then return end setHideOverhead(not settings.overheadHidden) end)
rowStartTime.MouseButton1Click:Connect(function() if not canClick() then return end doStartTime() end)
rowStopTime.MouseButton1Click:Connect(function() if not canClick() then return end doStopTime() end)

--========================
-- FREECAM (smooth + PostFX) — all-devices
--========================
local Camera = workspace.CurrentCamera
local Freecam = {
	enabled = false,
	pos = nil, yaw = 0, pitch = 0,
	targetPos = nil, targetYaw = 0, targetPitch = 0,
	speed = 16, minSpeed = 2, maxSpeed = 256, speedStep = 1.25,
	accel = 1.0, rotAccel = 0.25,
	moveInput = Vector3.new(0,0,0), vertInput = 0,
	lookDelta = Vector2.new(0,0), isMouseDown = false,
	lockMouseOnDrag = true,
	_gpLook = Vector2.new(0,0),
	bloom = nil, dof = nil,
	pp = {
		bloomEnabled = false, bloomIntensity = 1.5, bloomThreshold = 1.0, bloomSize = 24,
		dofEnabled = false, dofFocus = 10, dofInFocusRadius = 10, dofFarIntensity = 0.6, dofNearIntensity = 0.6, dofBlur = 0.6,
	},
	_saved = { cameraType = nil, cameraSubject = nil, mouseIcon = nil }
}

local function ensurePostEffects()
	local bloom = Lighting:FindFirstChild("FreecamBloom")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "FreecamBloom"
		bloom.Enabled = false
		bloom.Intensity = Freecam.pp.bloomIntensity
		bloom.Threshold = Freecam.pp.bloomThreshold
		bloom.Size = Freecam.pp.bloomSize
		bloom.Parent = Lighting
	end
	local dof = Lighting:FindFirstChild("FreecamDOF")
	if not dof then
		dof = Instance.new("DepthOfFieldEffect")
		dof.Name = "FreecamDOF"
		dof.Enabled = false
		dof.FocusDistance = Freecam.pp.dofFocus
		dof.InFocusRadius = Freecam.pp.dofInFocusRadius
		dof.FarIntensity = Freecam.pp.dofFarIntensity
		dof.NearIntensity = Freecam.pp.dofNearIntensity
		dof.Parent = Lighting
	end
	Freecam.bloom = bloom
	Freecam.dof = dof
end

local function applyDOFBlur(val)
	local v = math.clamp(val, 0, 1)
	Freecam.pp.dofBlur = v
	if Freecam.dof then
		Freecam.dof.FarIntensity = v
		Freecam.dof.NearIntensity = v
	end
end

local function setBloomEnabled(on)
	Freecam.pp.bloomEnabled = on
	if Freecam.bloom then Freecam.bloom.Enabled = on end
	showToast(on and "Bloom: ON" or "Bloom: OFF")
end

local function setDOFEnabled(on)
	Freecam.pp.dofEnabled = on
	if Freecam.dof then Freecam.dof.Enabled = on end
	showToast(on and "DepthOfField: ON" or "DepthOfField: OFF")
end

local function adjustBloomIntensity(delta)
	Freecam.pp.bloomIntensity = math.clamp(Freecam.pp.bloomIntensity + delta, 0, 10)
	if Freecam.bloom then Freecam.bloom.Intensity = Freecam.pp.bloomIntensity end
	showToast(("Bloom Intensity: %.2f"):format(Freecam.pp.bloomIntensity))
end

local function adjustDOFBlur(delta)
	applyDOFBlur(Freecam.pp.dofBlur + delta)
	showToast(("DOF Blur: %.2f"):format(Freecam.pp.dofBlur))
end

local function setSpeed(v)
	Freecam.speed = math.clamp(v, Freecam.minSpeed, Freecam.maxSpeed)
	showToast(("Freecam Speed: %d"):format(math.floor(Freecam.speed+0.5)))
end
local function speedUp() setSpeed(Freecam.speed * Freecam.speedStep) end
local function speedDown() setSpeed(Freecam.speed / Freecam.speedStep) end

-- Mouse lock helper
local function updateMouseLock(lock)
	if Freecam.lockMouseOnDrag then
		pcall(function()
			UserInputService.MouseBehavior = lock and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
		end)
	end
end

-- Safe input handlers
local function onInputBegan(input, gpe)
	if gpe or not Freecam.enabled then return end
	local u = input.UserInputType
	local k = input.KeyCode
	if u == Enum.UserInputType.MouseButton2 then
		Freecam.isMouseDown = true
		updateMouseLock(true)
	end
	if k == Enum.KeyCode.PageUp then
		speedUp()
	elseif k == Enum.KeyCode.PageDown then
		speedDown()
	elseif k == Enum.KeyCode.F then
		setDOFEnabled(not Freecam.pp.dofEnabled)
	elseif k == Enum.KeyCode.B then
		setBloomEnabled(not Freecam.pp.bloomEnabled)
	end
end

local function onInputEnded(input, _gpe)
	local u = input.UserInputType
	if u == Enum.UserInputType.MouseButton2 then
		Freecam.isMouseDown = false
		updateMouseLock(false)
	end
end

local function onInputChanged(input, gpe)
	if gpe or not Freecam.enabled then return end
	local u = input.UserInputType
	local k = input.KeyCode
	if u == Enum.UserInputType.MouseMovement and Freecam.isMouseDown then
		local d = input.Delta or Vector2.new(0,0)
		Freecam.lookDelta = Vector2.new(Freecam.lookDelta.X + d.X, Freecam.lookDelta.Y + d.Y)
		return
	end
	if u == Enum.UserInputType.Gamepad1 and k == Enum.KeyCode.Thumbstick2 then
		local pos = input.Position or Vector3.new(0,0,0)
		Freecam._gpLook = Vector2.new(pos.X, -pos.Y)
		return
	end
end

-- Mobile look overlay
local mobileTouchActive = false
local function attachMobileLook()
	if not UserInputService.TouchEnabled then return end
	lookPad.Visible = true
end
local function detachMobileLook()
	lookPad.Visible = false
	mobileTouchActive = false
end

lookPad.InputBegan:Connect(function(input)
	if not Freecam.enabled then return end
	if input.UserInputType == Enum.UserInputType.Touch then
		mobileTouchActive = true
	end
end)
lookPad.InputChanged:Connect(function(input)
	if not Freecam.enabled then return end
	if input.UserInputType == Enum.UserInputType.Touch and mobileTouchActive then
		local d = input.Delta or Vector2.new(0,0)
		local sensMul = 1.2
		Freecam.lookDelta = Vector2.new(Freecam.lookDelta.X + d.X * sensMul, Freecam.lookDelta.Y + d.Y * sensMul)
	end
end)
lookPad.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		mobileTouchActive = false
	end
end)

-- Movement bindings (KB/Gamepad)
local function bindMove()
	local function handler(actionName, inputState, _inputObj)
		if inputState == Enum.UserInputState.Begin then
			if actionName == "fc_forward" then Freecam.moveInput = Freecam.moveInput + Vector3.new(0,0,-1) end
			if actionName == "fc_backward" then Freecam.moveInput = Freecam.moveInput + Vector3.new(0,0,1) end
			if actionName == "fc_left" then Freecam.moveInput = Freecam.moveInput + Vector3.new(-1,0,0) end
			if actionName == "fc_right" then Freecam.moveInput = Freecam.moveInput + Vector3.new(1,0,0) end
			if actionName == "fc_up" then Freecam.vertInput = Freecam.vertInput + 1 end
			if actionName == "fc_down" then Freecam.vertInput = Freecam.vertInput - 1 end
			if actionName == "fc_toggle" then toggleFreecam() end
			if actionName == "fc_speed_up" then speedUp() end
			if actionName == "fc_speed_down" then speedDown() end
			if actionName == "fc_bloom_toggle" then setBloomEnabled(not Freecam.pp.bloomEnabled) end
			if actionName == "fc_dof_toggle" then setDOFEnabled(not Freecam.pp.dofEnabled) end
		elseif inputState == Enum.UserInputState.End then
			if actionName == "fc_forward" then Freecam.moveInput = Freecam.moveInput - Vector3.new(0,0,-1) end
			if actionName == "fc_backward" then Freecam.moveInput = Freecam.moveInput - Vector3.new(0,0,1) end
			if actionName == "fc_left" then Freecam.moveInput = Freecam.moveInput - Vector3.new(-1,0,0) end
			if actionName == "fc_right" then Freecam.moveInput = Freecam.moveInput - Vector3.new(1,0,0) end
			if actionName == "fc_up" then Freecam.vertInput = Freecam.vertInput - 1 end
			if actionName == "fc_down" then Freecam.vertInput = Freecam.vertInput + 1 end
		end
		return Enum.ContextActionResult.Sink
	end
	ContextActionService:BindAction("fc_forward", handler, false, Enum.KeyCode.W)
	ContextActionService:BindAction("fc_backward", handler, false, Enum.KeyCode.S)
	ContextActionService:BindAction("fc_left", handler, false, Enum.KeyCode.A)
	ContextActionService:BindAction("fc_right", handler, false, Enum.KeyCode.D)
	ContextActionService:BindAction("fc_up", handler, false, Enum.KeyCode.E, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	ContextActionService:BindAction("fc_down", handler, false, Enum.KeyCode.Q, Enum.KeyCode.LeftControl, Enum.KeyCode.ButtonB)
	ContextActionService:BindAction("fc_speed_up", handler, false, Enum.KeyCode.ButtonY)
	ContextActionService:BindAction("fc_speed_down", handler, false, Enum.KeyCode.ButtonX)
	ContextActionService:BindAction("fc_bloom_toggle", handler, false, Enum.KeyCode.DPadUp)
	ContextActionService:BindAction("fc_dof_toggle", handler, false, Enum.KeyCode.DPadDown)
	ContextActionService:BindAction("fc_toggle", handler, false, Enum.KeyCode.ButtonStart)
end

local function unbindMove()
	local names = {
		"fc_forward","fc_backward","fc_left","fc_right","fc_up","fc_down",
		"fc_speed_up","fc_speed_down","fc_bloom_toggle","fc_dof_toggle","fc_toggle"
	}
	for _,name in ipairs(names) do
		pcall(function() ContextActionService:UnbindAction(name) end)
	end
end

local _connStepped, _connBegan, _connEnded, _connChanged

local function disablePlayerControls(disable)
	pcall(function()
		game:GetService("StarterPlayer").EnableMouseLockOption = not disable
	end)
end

local function freecamEnable()
	if Freecam.enabled then return end
	ensurePostEffects()
	Freecam.enabled = true
	Freecam.moveInput = Vector3.new(0,0,0)
	Freecam.vertInput = 0
	Freecam.lookDelta = Vector2.new(0,0)
	Freecam._gpLook = Vector2.new(0,0)
	Freecam._saved.cameraType = Camera and Camera.CameraType or nil
	Freecam._saved.cameraSubject = Camera and Camera.CameraSubject or nil
	Freecam._saved.mouseIcon = UserInputService.MouseIconEnabled
	local cf = Camera and Camera.CFrame or CFrame.new()
	local look = cf.LookVector
	Freecam.pos = cf.Position
	Freecam.yaw = math.atan2(-look.X, -look.Z)
	Freecam.pitch = math.asin(look.Y)
	Freecam.targetPos = Freecam.pos
	Freecam.targetYaw = Freecam.yaw
	Freecam.targetPitch = Freecam.pitch
	if Camera then Camera.CameraType = Enum.CameraType.Scriptable end
	UserInputService.MouseIconEnabled = false
	disablePlayerControls(true)
	bindMove()
	_connBegan = UserInputService.InputBegan:Connect(onInputBegan)
	_connEnded = UserInputService.InputEnded:Connect(onInputEnded)
	_connChanged = UserInputService.InputChanged:Connect(onInputChanged)
	_connStepped = RunService.RenderStepped:Connect(function(dt)
		local mult = 1
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then
			mult = 3
		elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
			mult = 0.35
		end
		if Freecam.lookDelta.Magnitude ~= 0 then
			local sens = 0.0025
			Freecam.targetYaw = Freecam.targetYaw - Freecam.lookDelta.X * sens
			Freecam.targetPitch = math.clamp(Freecam.targetPitch - Freecam.lookDelta.Y * sens, -1.35, 1.35)
			Freecam.lookDelta = Vector2.new(0,0)
		end
		if Freecam._gpLook.Magnitude > 0 then
			local gpSens = 2.5
			Freecam.targetYaw = Freecam.targetYaw - (Freecam._gpLook.X * gpSens * dt)
			Freecam.targetPitch = math.clamp(Freecam.targetPitch - (Freecam._gpLook.Y * gpSens * dt), -1.35, 1.35)
		end
		local yawDiff = Freecam.targetYaw - Freecam.yaw
		local pitchDiff = Freecam.targetPitch - Freecam.pitch
		Freecam.yaw = Freecam.yaw + yawDiff * math.clamp(Freecam.rotAccel * 60 * dt, 0, 1)
		Freecam.pitch = Freecam.pitch + pitchDiff * math.clamp(Freecam.rotAccel * 60 * dt, 0, 1)
		local rot = CFrame.fromAxisAngle(Vector3.yAxis, Freecam.yaw) * CFrame.fromAxisAngle(Vector3.xAxis, Freecam.pitch)
		local forward = rot.LookVector
		local right = rot.RightVector
		local up = Vector3.yAxis
		local dir = (right * Freecam.moveInput.X) + (forward * -Freecam.moveInput.Z) + (up * Freecam.vertInput)
		if dir.Magnitude > 0 then dir = dir.Unit else dir = Vector3.new(0,0,0) end
		Freecam.targetPos = Freecam.targetPos + dir * (Freecam.speed * mult * dt)
		Freecam.pos = Freecam.pos:Lerp(Freecam.targetPos, math.clamp(Freecam.accel * 60 * dt, 0, 1))
		if Camera then
			Camera.CFrame = CFrame.new(Freecam.pos) * rot
		end
	end)
	attachMobileLook()
	showToast("Freecam: ON")
	pcall(function() SettingsCmd:FireServer({ action = "Freecam_On" }) end)
end

local function freecamDisable()
	if not Freecam.enabled then return end
	Freecam.enabled = false
	if _connStepped then _connStepped:Disconnect() _connStepped = nil end
	if _connBegan then _connBegan:Disconnect() _connBegan = nil end
	if _connEnded then _connEnded:Disconnect() _connEnded = nil end
	if _connChanged then _connChanged:Disconnect() _connChanged = nil end
	unbindMove()
	updateMouseLock(false)
	if Camera then
		Camera.CameraType = Freecam._saved.cameraType or Enum.CameraType.Custom
		Camera.CameraSubject = Freecam._saved.cameraSubject
	end
	UserInputService.MouseIconEnabled = (Freecam._saved.mouseIcon ~= false)
	detachMobileLook()
	disablePlayerControls(false)
	showToast("Freecam: OFF")
	pcall(function() SettingsCmd:FireServer({ action = "Freecam_Off" }) end)
end

local function toggleFreecam()
	if Freecam.enabled then freecamDisable() else freecamEnable() end
end

_G.FreecamController = {
	enable = freecamEnable, disable = freecamDisable, toggle = toggleFreecam,
	setSpeed = setSpeed, speedUp = speedUp, speedDown = speedDown,
	setBloom = setBloomEnabled, setDOF = setDOFEnabled,
	setBloomIntensity = function(v)
		Freecam.pp.bloomIntensity = math.clamp(v,0,10)
		if Freecam.bloom then Freecam.bloom.Intensity = Freecam.pp.bloomIntensity end
	end,
	setDOFBlur = function(v) applyDOFBlur(math.clamp(v,0,1)) end
}

-- Build rows Freecam
local rowF_Toggle     = makeFreecamRow("Freecam: ON/OFF (Start/V)")
local rowF_SpeedMinus = makeFreecamRow("Freecam Speed - (X/PageDown)")
local rowF_SpeedPlus  = makeFreecamRow("Freecam Speed + (Y/PageUp)")
local rowF_Bloom      = makeFreecamRow("Bloom: ON/OFF (DPadUp/B)")
local rowF_BloomMin   = makeFreecamRow("Bloom Intensity -")
local rowF_BloomPlus  = makeFreecamRow("Bloom Intensity +")
local rowF_DOF        = makeFreecamRow("DepthOfField: ON/OFF (DPadDown/F)")
local rowF_DOFMin     = makeFreecamRow("DOF Blur -")
local rowF_DOFPlus    = makeFreecamRow("DOF Blur +")

rowF_Toggle.MouseButton1Click:Connect(function() if not canClick() then return end toggleFreecam() end)
rowF_SpeedMinus.MouseButton1Click:Connect(function() if not canClick() then return end speedDown() end)
rowF_SpeedPlus.MouseButton1Click:Connect(function() if not canClick() then return end speedUp() end)
rowF_Bloom.MouseButton1Click:Connect(function() if not canClick() then return end setBloomEnabled(not Freecam.pp.bloomEnabled) end)
rowF_BloomMin.MouseButton1Click:Connect(function() if not canClick() then return end adjustBloomIntensity(-0.25) end)
rowF_BloomPlus.MouseButton1Click:Connect(function() if not canClick() then return end adjustBloomIntensity(0.25) end)
rowF_DOF.MouseButton1Click:Connect(function() if not canClick() then return end setDOFEnabled(not Freecam.pp.dofEnabled) end)
rowF_DOFMin.MouseButton1Click:Connect(function() if not canClick() then return end adjustDOFBlur(-0.1) end)
rowF_DOFPlus.MouseButton1Click:Connect(function() if not canClick() then return end adjustDOFBlur(0.1) end)

local function refreshFreecamRows()
	rowF_Toggle.Text = Freecam.enabled and "Freecam: ON (Start/V)" or "Freecam: OFF (Start/V)"
	rowF_Bloom.Text  = Freecam.pp.bloomEnabled and "Bloom: ON (DPadUp/B)" or "Bloom: OFF (DPadUp/B)"
	rowF_DOF.Text    = Freecam.pp.dofEnabled and "DepthOfField: ON (DPadDown/F)" or "DepthOfField: OFF (DPadDown/F)"
	rowF_SpeedMinus.Text = ("Freecam Speed - (X/PageDown) | Now: %d"):format(math.floor(Freecam.speed+0.5))
	rowF_SpeedPlus.Text  = "Freecam Speed + (Y/PageUp)"
	rowF_BloomMin.Text   = ("Bloom Intensity - | Now: %.2f"):format(Freecam.pp.bloomIntensity)
	rowF_BloomPlus.Text  = "Bloom Intensity +"
	rowF_DOFMin.Text     = ("DOF Blur - | Now: %.2f"):format(Freecam.pp.dofBlur)
	rowF_DOFPlus.Text    = "DOF Blur +"
end
refreshFreecamRows()

local function hookRefresh(fn)
	return function(...)
		local r = {fn(...)}
		refreshFreecamRows()
		return table.unpack(r)
	end
end
setSpeed = hookRefresh(setSpeed)
speedUp = hookRefresh(speedUp)
speedDown = hookRefresh(speedDown)
setBloomEnabled = hookRefresh(setBloomEnabled)
setDOFEnabled = hookRefresh(setDOFEnabled)
adjustBloomIntensity = hookRefresh(adjustBloomIntensity)
adjustDOFBlur = hookRefresh(adjustDOFBlur)
toggleFreecam = hookRefresh(toggleFreecam)

--========================
-- Panel open/close (stabil)
--========================
local settingsOpen, freecamOpen, anim = false, false, false

local function clampToViewportHeight(desired)
	local vp = viewport()
	local maxH = math.floor(vp.Y * (sizes.panelMaxHeightFrac or 0.6))
	if maxH < 80 then maxH = 80 end
	if desired ~= desired or desired <= 0 then desired = 120 end
	return math.min(desired, maxH)
end

local function desiredHeightFor(container)
	local rows = 0
	for _,child in ipairs(container:GetChildren()) do
		if child:IsA("TextButton") and string.sub(child.Name, 1, 4) == "Row_" then
			rows = rows + 1
		end
	end
	rows = math.max(rows, 1)
	local h = (rows * sizes.buttonHeight) + ((rows - 1) * sizes.spacing) + sizes.padding * 2
	return clampToViewportHeight(h)
end

local function afterAnyClose()
	if not settingsOpen and not freecamOpen then
		scrim.Visible = false
		scrim.BackgroundTransparency = 1
	end
end

local function openPanel(panel, width, container, which)
	if anim then return end
	anim = true
	scrim.Visible = true
	scrim.BackgroundTransparency = 1
	panel.Visible = true
	local h = desiredHeightFor(container)
	panel.Size = UDim2.new(0, width, 0, 0)
	local t1 = TweenService:Create(panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, width, 0, h)
	})
	local t2 = TweenService:Create(scrim, TweenInfo.new(0.16), { BackgroundTransparency = 0.3 })
	t1:Play(); t2:Play()
	local done = false
	local conn
	conn = t1.Completed:Connect(function()
		if done then return end
		done = true
		if conn then conn:Disconnect() end
		if which == "settings" then
			settingsOpen = true
			if settingsBadge and settingsBadge:IsA("TextLabel") then settingsBadge.Text = "❌" end
			if positionFreecamBesideSettings then positionFreecamBesideSettings() end
		else
			freecamOpen = true
		end
		anim = false
	end)
end

local function closePanel(panel, width, which)
	if anim then return end
	anim = true
	local t1 = TweenService:Create(panel, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.new(0, width, 0, 0)
	})
	t1:Play()
	local done = false
	local conn
	conn = t1.Completed:Connect(function()
		if done then return end
		done = true
		if conn then conn:Disconnect() end
		panel.Visible = false
		if which == "settings" then
			settingsOpen = false
			if settingsBadge and settingsBadge:IsA("TextLabel") then settingsBadge.Text = "⚙️" end
		else
			freecamOpen = false
		end
		afterAnyClose()
		anim = false
	end)
	if (which == "settings" and not freecamOpen) or (which ~= "settings" and not settingsOpen) then
		TweenService:Create(scrim, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
	end
end

-- Logika: Settings open => Freecam ikut buka berdampingan
settingsToggleBtn.MouseButton1Click:Connect(function()
	if not canToggle() then return end
	if settingsOpen then
		if freecamOpen then closePanel(freecamPanel, sizes.freecamPanelWidth, "freecam") end
		closePanel(settingsPanel, sizes.settingsPanelWidth, "settings")
	else
		openPanel(settingsPanel, sizes.settingsPanelWidth, settingsContainer, "settings")
		if not freecamOpen then
			openPanel(freecamPanel, sizes.freecamPanelWidth, freecamContainer, "freecam")
		end
	end
end)

-- Tombol 🎥 di header Settings untuk toggle panel Freecam
headerFreecamBtn.MouseButton1Click:Connect(function()
	if not canToggle() then return end
	if freecamOpen then
		closePanel(freecamPanel, sizes.freecamPanelWidth, "freecam")
	else
		openPanel(freecamPanel, sizes.freecamPanelWidth, freecamContainer, "freecam")
	end
end)

-- Scrim menutup keduanya
scrim.MouseButton1Click:Connect(function()
	if not canToggle() then return end
	if freecamOpen then closePanel(freecamPanel, sizes.freecamPanelWidth, "freecam") end
	if settingsOpen then closePanel(settingsPanel, sizes.settingsPanelWidth, "settings") end
end)

-- Global hotkeys (PC)
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Escape then
		if freecamOpen then closePanel(freecamPanel, sizes.freecamPanelWidth, "freecam") end
		if settingsOpen then closePanel(settingsPanel, sizes.settingsPanelWidth, "settings") end
	end
	if input.KeyCode == Enum.KeyCode.V then
		toggleFreecam()
	end
	if input.KeyCode == Enum.KeyCode.PageUp then speedUp() end
	if input.KeyCode == Enum.KeyCode.PageDown then speedDown() end
	if input.KeyCode == Enum.KeyCode.B then setBloomEnabled(not Freecam.pp.bloomEnabled) end
	if input.KeyCode == Enum.KeyCode.F then setDOFEnabled(not Freecam.pp.dofEnabled) end
end)

-- Layout + penempatan berdampingan
local function updateBesidePositions()
	settingsPanel.Position = UDim2.new(1, -8, 0, sizes.toggleSize + 16)
	positionFreecamBesideSettings()
end

local function updateLayout()
	sizes = getUISizes()
	-- Top bar
	topBar.Size = UDim2.new(1, -16, 0, sizes.toggleSize)
	rightGroup.Size = UDim2.new(0, sizes.toggleSize * 2 + 12 + 80, 1, 0)
	fpsLabel.Size = UDim2.new(0, 0, 1, 0)
	fpsLabel.TextSize = sizes.fontSize
	settingsToggleBtn.Size = UDim2.new(0, sizes.toggleSize, 1, 0)
	settingsBadge.Size = UDim2.new(0, math.floor(sizes.toggleSize * 0.7), 0, math.floor(sizes.toggleSize * 0.7))
	-- Panels width + posisi berdampingan
	settingsPanel.Size = UDim2.new(0, sizes.settingsPanelWidth, settingsPanel.Size.Y.Scale, settingsPanel.Size.Y.Offset)
	freecamPanel.Size  = UDim2.new(0, sizes.freecamPanelWidth,  freecamPanel.Size.Y.Scale,  freecamPanel.Size.Y.Offset)
	updateBesidePositions()
	-- Header + font
	settingsHeader.Size = UDim2.new(1,0,0, sizes.buttonHeight)
	settingsHeaderLabel.TextSize = sizes.headerFontSize
	headerFreecamBtn.Size = UDim2.new(0, sizes.buttonHeight, 0, sizes.buttonHeight)
	-- Rows text/size
	for _, child in ipairs(settingsContainer:GetChildren()) do
		if child:IsA("TextButton") and string.sub(child.Name,1,4) == "Row_" then
			child.Size = UDim2.new(1,0,0, sizes.buttonHeight)
			child.TextSize = sizes.fontSize
		end
	end
	for _, child in ipairs(freecamContainer:GetChildren()) do
		if child:IsA("TextButton") and string.sub(child.Name,1,4) == "Row_" then
			child.Size = UDim2.new(1,0,0, sizes.buttonHeight)
			child.TextSize = sizes.fontSize
		end
	end
	-- Corner radius update
	for _, panel in ipairs({settingsPanel, freecamPanel}) do
		for _, d in ipairs(panel:GetDescendants()) do
			if d:IsA("UICorner") then d.CornerRadius = UDim.new(0, sizes.cornerRadius) end
		end
	end
	-- Resize open panels to bound height
	if settingsOpen then
		local h = desiredHeightFor(settingsContainer)
		settingsPanel.Size = UDim2.new(0, sizes.settingsPanelWidth, 0, h)
	end
	if freecamOpen then
		local h = desiredHeightFor(freecamContainer)
		freecamPanel.Size = UDim2.new(0, sizes.freecamPanelWidth, 0, h)
	end
	-- Toast width
	toastRoot.Size = UDim2.new(0, sizes.toastWidth, 0, 0)
end

UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(function()
	updateLayout()
	if Freecam.enabled then
		if UserInputService.TouchEnabled then
			lookPad.Visible = true
		else
			lookPad.Visible = false
		end
	end
end)
UserInputService:GetPropertyChangedSignal("GamepadEnabled"):Connect(updateLayout)
UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(updateLayout)

do
	local camInst = workspace.CurrentCamera
	if camInst then camInst:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout) end
end

-- FPS updater (0.25s)

do
	local accum, count, elapsed = 0, 0, 0
	RunService.RenderStepped:Connect(function(dt)
		accum = accum + dt; count = count + 1; elapsed = elapsed + dt
		if elapsed >= 0.25 then
			local fps = math.clamp(math.floor(count / math.max(accum, 1e-6) + 0.5), 1, 999)
			if settings.fpsVisible then
				fpsLabel.Text = ("FPS: %d"):format(fps)
			end
			accum, count, elapsed = 0, 0, 0
		end
	end)
end

-- =========================
-- MOBILE FREECAM MOVE PAD
-- =========================
local movePadRoot = Instance.new("Frame")
movePadRoot.Name = "FreecamMovePad"
movePadRoot.BackgroundTransparency = 1
movePadRoot.Visible = false
movePadRoot.Active = false
movePadRoot.ZIndex = 41
movePadRoot.Size = UDim2.new(1,0,1,0)
movePadRoot.Parent = gui

local moveStickOuter = Instance.new("Frame")
moveStickOuter.Name = "Outer"
moveStickOuter.AnchorPoint = Vector2.new(0,1)
moveStickOuter.Position = UDim2.new(0, 18, 1, -18)
moveStickOuter.Size = UDim2.new(0, 110, 0, 110)
moveStickOuter.BackgroundColor3 = Color3.fromRGB(20,22,30)
moveStickOuter.BackgroundTransparency = 0.25
moveStickOuter.Parent = movePadRoot
local c_mo = Instance.new("UICorner"); c_mo.CornerRadius = UDim.new(1,0); c_mo.Parent = moveStickOuter
local s_mo = Instance.new("UIStroke"); s_mo.Color = Color3.fromRGB(70,72,90); s_mo.Thickness = 1; s_mo.Parent = moveStickOuter

local moveStickInner = Instance.new("Frame")
moveStickInner.Name = "Inner"
moveStickInner.AnchorPoint = Vector2.new(0.5,0.5)
moveStickInner.Position = UDim2.new(0.5, 0, 0.5, 0)
moveStickInner.Size = UDim2.new(0, 44, 0, 44)
moveStickInner.BackgroundColor3 = Color3.fromRGB(28,30,40)
moveStickInner.Parent = moveStickOuter
local c_mi = Instance.new("UICorner"); c_mi.CornerRadius = UDim.new(1,0); c_mi.Parent = moveStickInner
local s_mi = Instance.new("UIStroke"); s_mi.Color = Color3.fromRGB(58,60,74); s_mi.Thickness = 1; s_mi.Parent = moveStickInner

local ascendBtn = Instance.new("TextButton")
ascendBtn.Name = "Ascend"
ascendBtn.Text = "Y+"
ascendBtn.Font = Enum.Font.GothamBold
ascendBtn.TextSize = 14
ascendBtn.TextColor3 = Color3.fromRGB(235,236,245)
ascendBtn.BackgroundColor3 = Color3.fromRGB(28,30,40)
ascendBtn.AutoButtonColor = true
ascendBtn.AnchorPoint = Vector2.new(1,1)
ascendBtn.Position = UDim2.new(1, -18, 1, -130)
ascendBtn.Size = UDim2.new(0, 64, 0, 36)
ascendBtn.ZIndex = 41
ascendBtn.Parent = movePadRoot
local c_ab = Instance.new("UICorner"); c_ab.CornerRadius = UDim.new(0, 10); c_ab.Parent = ascendBtn
local s_ab = Instance.new("UIStroke"); s_ab.Color = Color3.fromRGB(58,60,74); s_ab.Thickness = 1; s_ab.Parent = ascendBtn

local descendBtn = ascendBtn:Clone()
descendBtn.Name = "Descend"
descendBtn.Text = "Y-"
descendBtn.Position = UDim2.new(1, -18, 1, -84)
descendBtn.Parent = movePadRoot

-- ====== State & helpers ======
local outerRadius = 52
local innerMaxOffset = 36

local function setMobileMove(vec2)
	if not Freecam.enabled then return end
	local x = math.clamp(vec2.X, -1, 1)
	local y = math.clamp(vec2.Y, -1, 1)
	Freecam.moveInput = Vector3.new(x, 0, -y)
end

local function resetMobileMove()
	if not Freecam.enabled then return end
	Freecam.moveInput = Vector3.new(0, 0, 0)
	moveStickInner.Position = UDim2.new(0.5, 0, 0.5, 0)
end

local function showMobileMoveUI(show)
	movePadRoot.Visible = show
	movePadRoot.Active = show
	lookPad.Visible = show
end

-- ====== Safe touch tracking ======
local activeTouch
movePadRoot.InputBegan:Connect(function(input)
	if not Freecam.enabled or not UserInputService.TouchEnabled then return end
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	local p = input.Position
	local absOuter = moveStickOuter.AbsolutePosition
	local sizeOuter = moveStickOuter.AbsoluteSize
	local inOuter = (p.X >= absOuter.X and p.X <= absOuter.X + sizeOuter.X and p.Y >= absOuter.Y and p.Y <= absOuter.Y + sizeOuter.Y)
	if inOuter and not activeTouch then
		activeTouch = input
	end
end)

movePadRoot.InputChanged:Connect(function(input)
	if not Freecam.enabled or not UserInputService.TouchEnabled then return end
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	if activeTouch and input == activeTouch then
		local center = moveStickOuter.AbsolutePosition + (moveStickOuter.AbsoluteSize/2)
		local delta = Vector2.new(input.Position.X - center.X, input.Position.Y - center.Y)
		local mag = math.sqrt(delta.X * delta.X + delta.Y * delta.Y)
		local clamped = (mag > outerRadius) and (delta * (outerRadius / mag)) or delta
		moveStickInner.Position = UDim2.new(0.5, clamped.X * (innerMaxOffset / outerRadius), 0.5, clamped.Y * (innerMaxOffset / outerRadius))
		local norm = Vector2.new(clamped.X / outerRadius, clamped.Y / outerRadius)
		setMobileMove(Vector2.new(norm.X, -norm.Y))
	end
end)

movePadRoot.InputEnded:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	if activeTouch and input == activeTouch then
		activeTouch = nil
		resetMobileMove()
	end
end)

-- ====== Vertical buttons hold ======
local ascendHeld, descendHeld = false, false
local function updateVerticalFromButtons()
	if not Freecam.enabled then return end
	local v = 0
	if ascendHeld then v = v + 1 end
	if descendHeld then v = v - 1 end
	Freecam.vertInput = v
end

local function wireHold(button, onChange)
	button.MouseButton1Down:Connect(function() onChange(true) end)
	button.MouseButton1Up:Connect(function() onChange(false) end)
	button.MouseLeave:Connect(function() onChange(false) end)
	button.TouchLongPress:Connect(function(_, state)
		if state == Enum.UserInputState.Begin then onChange(true) end
		if state == Enum.UserInputState.End then onChange(false) end
	end)
	button.TouchTap:Connect(function()
		onChange(true)
		task.delay(0.12, function() onChange(false) end)
	end)
end

wireHold(ascendBtn, function(state) ascendHeld = state; updateVerticalFromButtons() end)
wireHold(descendBtn, function(state) descendHeld = state; updateVerticalFromButtons() end)

-- ====== Lifecycle hook ======
local _freecamEnable_orig = freecamEnable
local _freecamDisable_orig = freecamDisable
freecamEnable = function()
	if _freecamEnable_orig then _freecamEnable_orig() end
	if UserInputService.TouchEnabled and Freecam.enabled and not settings.hideUi then
		showMobileMoveUI(true)
	end
end
freecamDisable = function()
	if _freecamDisable_orig then _freecamDisable_orig() end
	showMobileMoveUI(false)
	resetMobileMove()
	activeTouch = nil
	ascendHeld, descendHeld = false, false
	Freecam.vertInput = 0
end

-- ====== Hide UI hook ======
local _setHideUi_orig = setHideUi
setHideUi = function(on)
	if _setHideUi_orig then _setHideUi_orig(on) end
	if on then
		showMobileMoveUI(false)
	else
		if Freecam.enabled and UserInputService.TouchEnabled then
			showMobileMoveUI(true)
		end
	end
end

-- ====== Integrasi dengan updateLayout ======
local _updateLayout_orig = updateLayout
updateLayout = function()
	if _updateLayout_orig then _updateLayout_orig() end
	local device = getDeviceType()
	local baseSize = (device == "mobile") and 110 or 110
	local innerSize = (device == "mobile") and 44 or 44
	outerRadius = math.floor(baseSize/2 - 3)
	moveStickOuter.Size = UDim2.new(0, baseSize, 0, baseSize)
	moveStickInner.Size = UDim2.new(0, innerSize, 0, innerSize)
	moveStickInner.Position = UDim2.new(0.5, 0, 0.5, 0)
	local btnW = (device == "mobile") and 64 or 64
	local btnH = (device == "mobile") and 36 or 36
	ascendBtn.Size = UDim2.new(0, btnW, 0, btnH)
	descendBtn.Size = UDim2.new(0, btnW, 0, btnH)
	ascendBtn.Position = UDim2.new(1, -18, 1, -(btnH*2 + 18 + 10))
	descendBtn.Position = UDim2.new(1, -18, 1, -(btnH + 18))
end

-- Pastikan rows Freecam refresh tetap sinkron jika sudah hook toggleFreecam
if toggleFreecam then
	local _toggleFreecam_orig = toggleFreecam
	toggleFreecam = function(...)
		local r = {_toggleFreecam_orig(...)}
		if typeof(refreshFreecamRows) == "function" then
			refreshFreecamRows()
		end
		return table.unpack(r)
	end
end

-- Defaults
applyHigh()
setFpsVisible(false)
pcall(function() SettingsCmd:FireServer({ action = "Client_Ready_Freecam" }) end)
updateLayout()

-- =========================
-- POV/FOV controls
-- =========================
local POV = { min = 40, max = 90, step = 5 }
local function clampFOV(v) return math.clamp(v, POV.min, POV.max) end
local function getCamera() return workspace.CurrentCamera end
local function getFOV()
	local cam = getCamera()
	return cam and cam.FieldOfView or 70
end
local function setFOV(v)
	local cam = getCamera()
	if not cam then return end
	cam.FieldOfView = clampFOV(v)
end
local function adjustFOV(delta)
	local now = getFOV()
	local newV = clampFOV(now + delta)
	setFOV(newV)
	showToast(("POV FOV: %d"):format(math.floor(newV + 0.5)))
	if typeof(refreshPOVRows) == "function" then refreshPOVRows() end
end
function refreshPOVRows()
	local now = getFOV()
	rowPOVMinus.Text = ("POV Distance -  | Now: %d"):format(math.floor(now + 0.5))
	rowPOVPlus.Text  = "POV Distance +"
end
refreshPOVRows()
rowPOVMinus.MouseButton1Click:Connect(function() if not canClick() then return end adjustFOV(-POV.step) end)
rowPOVPlus.MouseButton1Click:Connect(function() if not canClick() then return end adjustFOV(POV.step) end)

-- ========================================================
-- Graphics Panel + Ultra/VeryUltra (HD, smooth) + Seasons + Fixes
-- Dibungkus IIFE untuk menghindari “Out of local registers”
-- ========================================================
(function()
	local function ensureEffect(className, name)
		local inst = Lighting:FindFirstChild(name)
		if not inst then
			inst = Instance.new(className)
			inst.Name = name
			inst.Parent = Lighting
		end
		return inst
	end
	local function ensureAllGraphicsEffects()
		local cc   = ensureEffect("ColorCorrectionEffect", "GraphicsColorCorrection")
		local bloom= ensureEffect("BloomEffect",          "GraphicsBloom")
		local dof  = ensureEffect("DepthOfFieldEffect",   "GraphicsDOF")
		local sun  = ensureEffect("SunRaysEffect",        "GraphicsSunRays")
		local atmo = ensureEffect("Atmosphere",           "GraphicsAtmosphere")
		return cc, bloom, dof, sun, atmo
	end
	local function extendBackup()
		settings.graphicsBackup = settings.graphicsBackup or {
			ExposureCompensation = Lighting.ExposureCompensation,
			EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
			EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
			Brightness = Lighting.Brightness,
			GlobalShadows = Lighting.GlobalShadows,
		}
		if not settings.graphicsBackup._hadOtherAtmosphere then
			for _,v in ipairs(Lighting:GetChildren()) do
				if v:IsA("Atmosphere") and v.Name ~= "GraphicsAtmosphere" then
					settings.graphicsBackup._hadOtherAtmosphere = true
					break
				end
			end
		end
	end
	local function disableGraphicsCustomEffects()
		local list = {"GraphicsColorCorrection","GraphicsBloom","GraphicsDOF","GraphicsSunRays","GraphicsAtmosphere"}
		for _, name in ipairs(list) do
			local v = Lighting:FindFirstChild(name)
			if v then
				if v:IsA("PostEffect") then v.Enabled = false end
			end
		end
	end
	if typeof(applyHigh) == "function" then
		local _applyHigh_orig = applyHigh
		applyHigh = function(...)
			extendBackup()
			local r = {_applyHigh_orig(...)}
			if settings.graphicsBackup then
				Lighting.ExposureCompensation    = settings.graphicsBackup.ExposureCompensation
				Lighting.EnvironmentDiffuseScale = settings.graphicsBackup.EnvironmentDiffuseScale
				Lighting.EnvironmentSpecularScale= settings.graphicsBackup.EnvironmentSpecularScale
				Lighting.Brightness              = settings.graphicsBackup.Brightness
				Lighting.GlobalShadows           = settings.graphicsBackup.GlobalShadows
			end
			disableGraphicsCustomEffects()
			showToast("Grafik: High (Default restored)")
			return table.unpack(r)
		end
	end
	local function applyUltra()
		extendBackup()
		snapshotDefaults()
		local cc, bloom, dof, sun, atmo = ensureAllGraphicsEffects()
		Lighting.GlobalShadows = true
		Lighting.Brightness = 3.0
		Lighting.ExposureCompensation = 0.15
		Lighting.EnvironmentDiffuseScale = 1.0
		Lighting.EnvironmentSpecularScale = 1.0
		bloom.Enabled = true
		bloom.Intensity = 0.95
		bloom.Threshold = 0.92
		bloom.Size = 36
		dof.Enabled = true
		dof.FocusDistance = 22
		dof.InFocusRadius = 22
		dof.FarIntensity = 0.18
		dof.NearIntensity = 0.18
		sun.Enabled = true
		sun.Intensity = 0.12
		sun.Spread = 0.6
		atmo.Color = Color3.fromRGB(205, 225, 255)
		atmo.Decay = Color3.fromRGB(145, 175, 210)
		atmo.Density = 0.30
		atmo.Offset = 0.04
		atmo.Glare = 0.14
		atmo.Haze = 0.9
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(255,255,255)
		cc.Saturation = 0.04
		cc.Contrast = 0.08
		cc.Brightness = 0.02
		settings.lowActive = false
		showToast("Grafik: Ultra (HD, smooth)")
	end
	local function applyVeryUltra()
		extendBackup()
		snapshotDefaults()
		local cc, bloom, dof, sun, atmo = ensureAllGraphicsEffects()
		Lighting.GlobalShadows = true
		Lighting.Brightness = 3.4
		Lighting.ExposureCompensation = 0.28
		Lighting.EnvironmentDiffuseScale = 1.05
		Lighting.EnvironmentSpecularScale = 1.08
		bloom.Enabled = true
		bloom.Intensity = 1.35
		bloom.Threshold = 0.88
		bloom.Size = 52
		dof.Enabled = true
		dof.FocusDistance = 20
		dof.InFocusRadius = 26
		dof.FarIntensity = 0.24
		dof.NearIntensity = 0.24
		sun.Enabled = true
		sun.Intensity = 0.20
		sun.Spread = 0.68
		atmo.Color = Color3.fromRGB(195, 215, 255)
		atmo.Decay = Color3.fromRGB(130, 165, 210)
		atmo.Density = 0.42
		atmo.Offset = 0.05
		atmo.Glare = 0.18
		atmo.Haze = 1.2
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(255,255,255)
		cc.Saturation = 0.07
		cc.Contrast = 0.12
		cc.Brightness = 0.04
		settings.lowActive = false
		showToast("Grafik: Very Ultra (HD, smooth vivid)")
	end
	local function applySeasonSpring()
		local cc, _, _, _, atmo = ensureAllGraphicsEffects()
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(235,255,235)
		cc.Saturation = 0.12
		cc.Contrast = 0.06
		cc.Brightness = 0.03
		atmo.Color = Color3.fromRGB(210,235,255)
		atmo.Decay = Color3.fromRGB(150,190,220)
		atmo.Density = 0.30
		showToast("Season: Spring")
	end
	local function applySeasonSummer()
		local cc, _, _, _, atmo = ensureAllGraphicsEffects()
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(255,250,220)
		cc.Saturation = 0.10
		cc.Contrast = 0.08
		cc.Brightness = 0.04
		atmo.Color = Color3.fromRGB(255,245,220)
		atmo.Decay = Color3.fromRGB(220,200,180)
		atmo.Density = 0.26
		showToast("Season: Summer")
	end
	local function applySeasonAutumn()
		local cc, _, _, _, atmo = ensureAllGraphicsEffects()
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(255,230,200)
		cc.Saturation = 0.05
		cc.Contrast = 0.10
		cc.Brightness = 0.00
		atmo.Color = Color3.fromRGB(255,220,180)
		atmo.Decay = Color3.fromRGB(200,160,120)
		atmo.Density = 0.38
		showToast("Season: Autumn")
	end
	local function applySeasonWinter()
		local cc, _, _, _, atmo = ensureAllGraphicsEffects()
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(220,235,255)
		cc.Saturation = -0.05
		cc.Contrast = 0.08
		cc.Brightness = -0.02
		atmo.Color = Color3.fromRGB(220,235,255)
		atmo.Decay = Color3.fromRGB(180,200,230)
		atmo.Density = 0.48
		showToast("Season: Winter")
	end
	local function applySeasonSakura()
		local cc, _, _, _, atmo = ensureAllGraphicsEffects()
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(255,225,245)
		cc.Saturation = 0.15
		cc.Contrast = 0.06
		cc.Brightness = 0.03
		atmo.Color = Color3.fromRGB(255,210,235)
		atmo.Decay = Color3.fromRGB(220,175,210)
		atmo.Density = 0.34
		showToast("Season: Sakura (Pink Sky)")
	end

	-- UI: Graphics Panel
	local graphicsPanel = Instance.new("Frame")
	graphicsPanel.Name = "GraphicsPanel"
	graphicsPanel.BackgroundColor3 = Color3.fromRGB(20,22,30)
	graphicsPanel.AnchorPoint = Vector2.new(1,0)
	graphicsPanel.Size = UDim2.new(0, sizes.freecamPanelWidth, 0, 0)
	graphicsPanel.Visible = false
	graphicsPanel.ClipsDescendants = true
	graphicsPanel.ZIndex = 45
	graphicsPanel.Parent = gui
	local c_gp = Instance.new("UICorner"); c_gp.CornerRadius = UDim.new(0, sizes.cornerRadius); c_gp.Parent = graphicsPanel
	local s_gp = Instance.new("UIStroke"); s_gp.Color = Color3.fromRGB(70,72,90); s_gp.Thickness = 1; s_gp.Parent = graphicsPanel

	local graphicsContainer = Instance.new("ScrollingFrame")
	graphicsContainer.Name = "Container"
	graphicsContainer.Active = true
	graphicsContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
	graphicsContainer.CanvasSize = UDim2.new(0,0,0,0)
	graphicsContainer.ScrollBarThickness = 4
	graphicsContainer.BackgroundTransparency = 1
	graphicsContainer.Size = UDim2.new(1, -12, 1, -12)
	graphicsContainer.Position = UDim2.new(0, 6, 0, 6)
	graphicsContainer.ZIndex = 46
	graphicsContainer.Parent = graphicsPanel

	local graphicsList = Instance.new("UIListLayout")
	graphicsList.Padding = UDim.new(0, sizes.spacing)
	graphicsList.SortOrder = Enum.SortOrder.LayoutOrder
	graphicsList.Parent = graphicsContainer

	local function makeGraphicsRow(text)
		local btn = Instance.new("TextButton")
		btn.Name = "Row_"..text
		btn.Text = text
		btn.Font = Enum.Font.Gotham
		btn.TextSize = sizes.fontSize
		btn.TextColor3 = Color3.fromRGB(230,232,240)
		btn.BackgroundColor3 = Color3.fromRGB(28,30,40)
		btn.AutoButtonColor = true
		btn.Size = UDim2.new(1,0,0, sizes.buttonHeight)
		btn.ZIndex = 46
		btn.Parent = graphicsContainer
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, sizes.cornerRadius); c.Parent = btn
		local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(58,60,74); s.Thickness = 1; s.Parent = btn
		return btn
	end

	-- Tombol 🎨 di header Settings
	local headerGraphicsBtn = Instance.new("TextButton")
	headerGraphicsBtn.Name = "OpenGraphicsPanel"
	headerGraphicsBtn.Text = "🎨"
	headerGraphicsBtn.Font = Enum.Font.GothamBold
	headerGraphicsBtn.TextScaled = true
	headerGraphicsBtn.TextColor3 = Color3.fromRGB(255,255,255)
	headerGraphicsBtn.BackgroundColor3 = Color3.fromRGB(28,30,40)
	headerGraphicsBtn.AutoButtonColor = true
	headerGraphicsBtn.AnchorPoint = Vector2.new(1,0)
	headerGraphicsBtn.Size = UDim2.new(0, sizes.buttonHeight, 0, sizes.buttonHeight)
	headerGraphicsBtn.ZIndex = 47
	headerGraphicsBtn.Parent = settingsHeader
	local c_hg = Instance.new("UICorner"); c_hg.CornerRadius = UDim.new(0, sizes.cornerRadius); c_hg.Parent = headerGraphicsBtn
	local s_hg = Instance.new("UIStroke"); s_hg.Color = Color3.fromRGB(58,60,74); s_hg.Thickness = 1; s_hg.Parent = headerGraphicsBtn

	-- Susunan header: [Label] [🎨] [🎥]
	headerFreecamBtn.Position = UDim2.new(1, 0, 0, 0)
	headerGraphicsBtn.Position = UDim2.new(1, -(sizes.buttonHeight + 6), 0, 0)
	settingsHeaderLabel.Size = UDim2.new(1, -((sizes.buttonHeight*2) + 12), 1, 0)

	local graphicsOpen = false
	local function positionPanelsChain()
		local gap = sizes.gapBetweenPanels or 8
		settingsPanel.Position = UDim2.new(1, -8, 0, sizes.toggleSize + 16)
		if freecamOpen then
			freecamPanel.Position = UDim2.new(1, -(sizes.settingsPanelWidth + gap + 8), 0, sizes.toggleSize + 16)
		end
		if graphicsOpen then
			local leftOffset = sizes.settingsPanelWidth + gap + 8
			if freecamOpen then
				leftOffset = leftOffset + sizes.freecamPanelWidth + gap
			end
			graphicsPanel.Position = UDim2.new(1, -leftOffset, 0, sizes.toggleSize + 16)
		end
	end
	graphicsPanel.Position = UDim2.new(1, -8, 0, sizes.toggleSize + 16)

	-- Anim open/close
	local animGraphics = false
	local function openGraphicsPanel()
		if animGraphics or graphicsOpen then return end
		animGraphics = true
		scrim.Visible = true
		scrim.BackgroundTransparency = 1
		graphicsPanel.Visible = true
		local h = desiredHeightFor(graphicsContainer)
		graphicsPanel.Size = UDim2.new(0, sizes.freecamPanelWidth, 0, 0)
		positionPanelsChain()
		local t1 = TweenService:Create(graphicsPanel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, sizes.freecamPanelWidth, 0, h)
		})
		local t2 = TweenService:Create(scrim, TweenInfo.new(0.18), { BackgroundTransparency = 0.3 })
		t1:Play(); t2:Play()
		local done, conn = false, nil
		conn = t1.Completed:Connect(function()
			if done then return end
			done = true; if conn then conn:Disconnect() end
			graphicsOpen = true
			animGraphics = false
		end)
	end
	local function closeGraphicsPanel()
		if animGraphics or not graphicsOpen then return end
		animGraphics = true
		local t1 = TweenService:Create(graphicsPanel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, sizes.freecamPanelWidth, 0, 0)
		})
		t1:Play()
		local done, conn = false, nil
		conn = t1.Completed:Connect(function()
			if done then return end
			done = true; if conn then conn:Disconnect() end
			graphicsPanel.Visible = false
			graphicsOpen = false
			if not (graphicsOpen or freecamOpen or settingsOpen) then
				TweenService:Create(scrim, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
				scrim.Visible = false
			end
			animGraphics = false
		end)
		if not (freecamOpen or settingsOpen) then
			TweenService:Create(scrim, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
		end
	end
	local function toggleGraphicsPanel()
		if graphicsOpen then closeGraphicsPanel() else openGraphicsPanel() end
	end

	_G.ApplySeasonSpring = _G.ApplySeasonSpring or applySeasonSpring
	_G.ApplySeasonSummer = _G.ApplySeasonSummer or applySeasonSummer
	_G.ApplySeasonAutumn = _G.ApplySeasonAutumn or applySeasonAutumn
	_G.ApplySeasonWinter = _G.ApplySeasonWinter or applySeasonWinter
	_G.ApplySeasonSakura = _G.ApplySeasonSakura or applySeasonSakura

	-- Rows
	local rowG_High   = makeGraphicsRow("Grafik: High (Restore Default)")
	local rowG_Low    = makeGraphicsRow("Grafik: Low (Boost FPS)")
	local rowG_Ultra  = makeGraphicsRow("Grafik: Ultra (HD)")
	local rowG_VUltra = makeGraphicsRow("Grafik: Very Ultra (HD Vivid)")
	local rowS_Spring = makeGraphicsRow("Season: Spring")
	local rowS_Summer = makeGraphicsRow("Season: Summer")
	local rowS_Autumn = makeGraphicsRow("Season: Autumn")
	local rowS_Winter = makeGraphicsRow("Season: Winter")
	local rowS_Sakura = makeGraphicsRow("Season: Sakura (Pink Sky)")
	rowG_High.MouseButton1Click:Connect(function() if applyHigh then applyHigh() end end)
	rowG_Low.MouseButton1Click:Connect(function() if applyLow then applyLow() end end)
	rowG_Ultra.MouseButton1Click:Connect(applyUltra)
	rowG_VUltra.MouseButton1Click:Connect(applyVeryUltra)
	rowS_Spring.MouseButton1Click:Connect(function() if _G.ApplySeasonSpring then _G.ApplySeasonSpring() else applySeasonSpring() end end)
	rowS_Summer.MouseButton1Click:Connect(function() if _G.ApplySeasonSummer then _G.ApplySeasonSummer() else applySeasonSummer() end end)
	rowS_Autumn.MouseButton1Click:Connect(function() if _G.ApplySeasonAutumn then _G.ApplySeasonAutumn() else applySeasonAutumn() end end)
	rowS_Winter.MouseButton1Click:Connect(function() if _G.ApplySeasonWinter then _G.ApplySeasonWinter() else applySeasonWinter() end end)
	rowS_Sakura.MouseButton1Click:Connect(function() if _G.ApplySeasonSakura then _G.ApplySeasonSakura() else applySeasonSakura() end end)

	-- Interaksi header
	headerGraphicsBtn.MouseButton1Click:Connect(function()
		toggleGraphicsPanel()
		positionPanelsChain()
	end)
	if settingsToggleBtn then
		settingsToggleBtn.MouseButton1Click:Connect(function()
			if settingsOpen then
				if graphicsOpen then closeGraphicsPanel() end
			end
		end)
	end
	scrim.MouseButton1Click:Connect(function()
		if graphicsOpen then closeGraphicsPanel() end
	end)
	UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.Escape then
			if graphicsOpen then closeGraphicsPanel() end
		end
		if input.KeyCode == Enum.KeyCode.G then
			toggleGraphicsPanel()
			positionPanelsChain()
		elseif input.KeyCode == Enum.KeyCode.U then
			applyUltra()
		elseif input.KeyCode == Enum.KeyCode.J then
			applyVeryUltra()
		elseif input.KeyCode == Enum.KeyCode.One or input.KeyCode == Enum.KeyCode.KeypadOne then
			applySeasonSpring()
		elseif input.KeyCode == Enum.KeyCode.Two or input.KeyCode == Enum.KeyCode.KeypadTwo then
			applySeasonSummer()
		elseif input.KeyCode == Enum.KeyCode.Three or input.KeyCode == Enum.KeyCode.KeypadThree then
			applySeasonAutumn()
		elseif input.KeyCode == Enum.KeyCode.Four or input.KeyCode == Enum.KeyCode.KeypadFour then
			applySeasonWinter()
		elseif input.KeyCode == Enum.KeyCode.Five or input.KeyCode == Enum.KeyCode.KeypadFive then
			applySeasonSakura()
		end
	end)
	-- Hook updateLayout
	do
		local __prevUpdate = updateLayout
		updateLayout = function()
			if __prevUpdate then __prevUpdate() end
			graphicsPanel.Size = UDim2.new(0, sizes.freecamPanelWidth, graphicsPanel.Size.Y.Scale, graphicsPanel.Size.Y.Offset)
			for _, child in ipairs(graphicsContainer:GetChildren()) do
				if child:IsA("TextButton") and string.sub(child.Name,1,4) == "Row_" then
					child.Size = UDim2.new(1,0,0, sizes.buttonHeight)
					child.TextSize = sizes.fontSize
				end
			end
			headerFreecamBtn.Position = UDim2.new(1, 0, 0, 0)
			headerFreecamBtn.Size = UDim2.new(0, sizes.buttonHeight, 0, sizes.buttonHeight)
			headerGraphicsBtn.Position = UDim2.new(1, -(sizes.buttonHeight + 6), 0, 0)
			headerGraphicsBtn.Size = UDim2.new(0, sizes.buttonHeight, 0, sizes.buttonHeight)
			settingsHeaderLabel.Size = UDim2.new(1, -((sizes.buttonHeight*2) + 12), 1, 0)
			if graphicsOpen then
				local h = desiredHeightFor(graphicsContainer)
				graphicsPanel.Size = UDim2.new(0, sizes.freecamPanelWidth, 0, h)
			end
			positionPanelsChain()
		end
	end
	-- Posisi awal
	positionPanelsChain()
end)()

-- ========================================================
-- PATCH IIFE: Partikel Musim + Reset Grafis + Kontrol Bloom/DOF/Brightness
-- ========================================================
(function()
	-- 1) Perbaiki rantai posisi saat open/close
	do
		local _openPanel = openPanel
		local _closePanel = closePanel
		if _openPanel and _closePanel then
			openPanel = function(panel, width, container, which)
				_openPanel(panel, width, container, which)
				task.defer(function()
					if typeof(positionFreecamBesideSettings)=="function" then positionFreecamBesideSettings() end
				end)
			end
			closePanel = function(panel, width, which)
				_closePanel(panel, width, which)
				task.defer(function()
					if typeof(positionFreecamBesideSettings)=="function" then positionFreecamBesideSettings() end
				end)
			end
		end
	end
	-- 2) Partikel Musim (Winter & Sakura)
	local MusimFX = { root=nil, salju=nil, kelopak=nil, aktif=false, mode="none", _conn=nil }
	local function pastikanRootMusim()
		if MusimFX.root and MusimFX.root.Parent then return MusimFX.root end
		local part = Instance.new("Part")
		part.Name = "AkarPartikelMusim"
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		part.Size = Vector3.new(200, 1, 200)
		part.Parent = workspace
		MusimFX.root = part
		return part
	end
	local function buatEmitter(props)
		local att = Instance.new("Attachment")
		att.Name = props.nama .. "_Attachment"
		att.Parent = MusimFX.root
		local em = Instance.new("ParticleEmitter")
		em.Name = props.nama
		em.Parent = att
		em.Enabled = false
		em.Lifetime = NumberRange.new(props.lifeMin or 5, props.lifeMax or 8)
		em.Rate = props.rate or 40
		em.Speed = NumberRange.new(props.speedMin or 3, props.speedMax or 6)
		em.SpreadAngle = Vector2.new(15, 15)
		em.Rotation = NumberRange.new(0, 360)
		em.RotSpeed = NumberRange.new(-10, 10)
		em.Transparency = NumberSequence.new{
			NumberSequenceKeypoint.new(0, props.alphaStart or 0.15),
			NumberSequenceKeypoint.new(0.85, props.alphaMid or 0.25),
			NumberSequenceKeypoint.new(1, props.alphaEnd or 0.35),
		}
		em.Size = NumberSequence.new{
			NumberSequenceKeypoint.new(0, props.size0 or 0.25),
			NumberSequenceKeypoint.new(1, props.size1 or 0.25)
		}
		em.Texture = props.texture
		em.Acceleration = props.accel or Vector3.new(0, -(props.gravity or 3.5), 0)
		em.EmissionDirection = Enum.NormalId.Bottom
		em.LightInfluence = 0
		em.Drag = props.drag or 1
		em.Color = props.color or ColorSequence.new(Color3.new(1,1,1))
		return em
	end
	local function pastikanEmitterMusim()
		pastikanRootMusim()
		if not MusimFX.salju then
			MusimFX.salju = buatEmitter({
				nama = "EmitorSalju", lifeMin=6, lifeMax=9, rate=55,
				speedMin=2, speedMax=4, alphaStart=0.2, alphaMid=0.3, alphaEnd=0.35,
				size0=0.35, size1=0.35, drag=2.0, gravity=2.2,
				color = ColorSequence.new(Color3.fromRGB(240,240,255)),
				texture = "rbxassetid://8139665947"
			})
		end
		if not MusimFX.kelopak then
			MusimFX.kelopak = buatEmitter({
				nama = "EmitorSakura", lifeMin=7, lifeMax=11, rate=40,
				speedMin=1.5, speedMax=3.5, alphaStart=0.18, alphaMid=0.28, alphaEnd=0.4,
				size0=0.5, size1=0.5, drag=1.3, gravity=1.5,
				color = ColorSequence.new{
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255,215,235)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255,180,220))
				},
				texture = "rbxassetid://10849668202"
			})
		end
	end
	local function setPartikelMusim(mode)
		pastikanEmitterMusim()
		MusimFX.mode = mode
		MusimFX.aktif = (mode ~= "none")
		if MusimFX.salju then MusimFX.salju.Enabled = (mode == "winter") end
		if MusimFX.kelopak then MusimFX.kelopak.Enabled = (mode == "sakura") end
		if MusimFX.aktif then
			if MusimFX._conn then MusimFX._conn:Disconnect() MusimFX._conn = nil end
			MusimFX._conn = RunService.RenderStepped:Connect(function()
				local cam = workspace.CurrentCamera
				if not MusimFX.root or not cam then return end
				local pos = cam.CFrame.Position + Vector3.new(0, 40, 0)
				MusimFX.root.CFrame = CFrame.new(pos)
			end)
		else
			if MusimFX._conn then MusimFX._conn:Disconnect() MusimFX._conn = nil end
		end
	end
	local function matikanPartikelMusim() setPartikelMusim("none") end

	-- Integrasi ke preset musim
	do
		local _spring = _G.ApplySeasonSpring
		local _summer = _G.ApplySeasonSummer
		local _autumn = _G.ApplySeasonAutumn
		local _winter = _G.ApplySeasonWinter
		local _sakura = _G.ApplySeasonSakura

		_G.ApplySeasonSpring = function(...) matikanPartikelMusim(); if _spring then return _spring(...) end end
		_G.ApplySeasonSummer = function(...) matikanPartikelMusim(); if _summer then return _summer(...) end end
		_G.ApplySeasonAutumn = function(...) matikanPartikelMusim(); if _autumn then return _autumn(...) end end
		_G.ApplySeasonWinter = function(...) setPartikelMusim("winter"); if _winter then return _winter(...) end end
		_G.ApplySeasonSakura = function(...) setPartikelMusim("sakura"); if _sakura then return _sakura(...) end end
	end

	-- 3) Reset grafis penuh
	local function resetGrafikPenuh()
		if applyHigh then applyHigh() end
		pcall(function()
			local v = Lighting:FindFirstChild("GraphicsBloom"); if v then v.Enabled = false end
			local d = Lighting:FindFirstChild("GraphicsDOF"); if d then d.Enabled = false end
		end)
		matikanPartikelMusim()
		pcall(function() local cam = workspace.CurrentCamera; if cam then cam.FieldOfView = 70 end end)
		pcall(function()
			if _G and _G.FreecamController then
				_G.FreecamController.setBloom(false)
				_G.FreecamController.setDOF(false)
				_G.FreecamController.setBloomIntensity(1.5)
				_G.FreecamController.setDOFBlur(0.6)
			end
		end)
		showToast("Grafik direset: kembali ke Default (High)")
	end
	do
		if typeof(makeSettingsRow) == "function" and settingsContainer then
			local resetRow = makeSettingsRow("Reset Grafik (Default)")
			resetRow.LayoutOrder = 99999
			resetRow.MouseButton1Click:Connect(function()
				if not canClick or canClick() then resetGrafikPenuh() end
			end)
		end
	end

	-- 4) Kontrol grafik (Bloom/Kecerahan/DOF Blur)
	local function ambilEfekGrafik()
		local cc = Lighting:FindFirstChild("GraphicsColorCorrection") or nil
		local bloom = Lighting:FindFirstChild("GraphicsBloom") or nil
		local dof = Lighting:FindFirstChild("GraphicsDOF") or nil
		return cc, bloom, dof
	end
	local function jepit(v, a, b) return math.max(a, math.min(b, v)) end
	local function pastikanDefaultGrafik()
		local _, bloom, dof = ambilEfekGrafik()
		if bloom then
			bloom.Enabled = (bloom.Enabled == true)
			bloom.Intensity = bloom.Intensity or 0.95
			bloom.Threshold = bloom.Threshold or 0.92
		end
		if dof then
			dof.Enabled = (dof.Enabled == true)
			dof.FarIntensity = dof.FarIntensity or 0.18
			dof.NearIntensity = dof.NearIntensity or 0.18
		end
	end
	pastikanDefaultGrafik()
	local function tBloom()
		local _, bloom = ambilEfekGrafik()
		if not bloom then return end
		bloom.Enabled = not bloom.Enabled
		showToast(bloom.Enabled and "Bloom: HIDUP" or "Bloom: MATI")
	end
	local function aturIntensitasBloom(delta)
		local _, bloom = ambilEfekGrafik()
		if not bloom then return end
		bloom.Intensity = jepit((bloom.Intensity or 1) + delta, 0, 10)
		showToast(("Intensitas Bloom: %.2f"):format(bloom.Intensity))
	end
	local function aturKecerahan(delta)
		Lighting.Brightness = jepit((Lighting.Brightness or 2) + delta, 0, 10)
		showToast(("Kecerahan: %.2f"):format(Lighting.Brightness))
	end
	local function tDOF()
		local _, _, dof = ambilEfekGrafik()
		if not dof then return end
		dof.Enabled = not dof.Enabled
		showToast(dof.Enabled and "DOF: HIDUP" or "DOF: MATI")
	end
	local function aturBlurDOF(delta)
		local _, _, dof = ambilEfekGrafik()
		if not dof then return end
		local dasar = (dof.FarIntensity or 0.18)
		local nv = jepit(dasar + delta, 0, 1)
		dof.FarIntensity = nv
		dof.NearIntensity = nv
		showToast(("Blur DOF: %.2f"):format(nv))
	end
	do
		local graphicsPanel = gui:FindFirstChild("GraphicsPanel", true)
		local graphicsContainer = graphicsPanel and graphicsPanel:FindFirstChild("Container")
		if graphicsContainer and typeof(graphicsContainer) == "Instance" then
			local function makeGraphicsRow(text)
				local btn = Instance.new("TextButton")
				btn.Name = "Row_"..text
				btn.Text = text
				btn.Font = Enum.Font.Gotham
				btn.TextSize = sizes.fontSize
				btn.TextColor3 = Color3.fromRGB(230,232,240)
				btn.BackgroundColor3 = Color3.fromRGB(28,30,40)
				btn.AutoButtonColor = true
				btn.Size = UDim2.new(1,0,0, sizes.buttonHeight)
				btn.ZIndex = 46
				btn.Parent = graphicsContainer
				local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, sizes.cornerRadius); c.Parent = btn
				local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(58,60,74); s.Thickness = 1; s.Parent = btn
				return btn
			end
			local row_BloomToggle  = makeGraphicsRow("Bloom: HIDUP/MATI (Toggle)")
			local row_BloomMinus   = makeGraphicsRow("Intensitas Bloom -")
			local row_BloomPlus    = makeGraphicsRow("Intensitas Bloom +")
			local row_BrightMinus  = makeGraphicsRow("Kecerahan -")
			local row_BrightPlus   = makeGraphicsRow("Kecerahan +")
			local row_DOF_Toggle   = makeGraphicsRow("DOF: HIDUP/MATI (Toggle)")
			local row_DOF_Minus    = makeGraphicsRow("Blur DOF -")
			local row_DOF_Plus     = makeGraphicsRow("Blur DOF +")
			local function segarkanLabelGrafik()
				local _, bloom, dof = ambilEfekGrafik()
				local bloomState = (bloom and bloom.Enabled) and "HIDUP" or "MATI"
				local bloomIntensity = (bloom and bloom.Intensity) or 0
				row_BloomToggle.Text = ("Bloom: %s (Toggle)"):format(bloomState)
				row_BloomMinus.Text = ("Intensitas Bloom - | Saat ini: %.2f"):format(bloomIntensity)
				row_BloomPlus.Text  = "Intensitas Bloom +"
				local br = Lighting.Brightness or 2
				row_BrightMinus.Text = ("Kecerahan - | Saat ini: %.2f"):format(br)
				row_BrightPlus.Text  = "Kecerahan +"
				local dofState = (dof and dof.Enabled) and "HIDUP" or "MATI"
				local blurNow = (dof and dof.FarIntensity) or 0
				row_DOF_Toggle.Text = ("DOF: %s (Toggle)"):format(dofState)
				row_DOF_Minus.Text  = ("Blur DOF - | Saat ini: %.2f"):format(blurNow)
				row_DOF_Plus.Text   = "Blur DOF +"
			end
			row_BloomToggle.MouseButton1Click:Connect(function() if not canClick or canClick() then tBloom(); segarkanLabelGrafik() end end)
			row_BloomMinus.MouseButton1Click:Connect(function() if not canClick or canClick() then aturIntensitasBloom(-0.15); segarkanLabelGrafik() end end)
			row_BloomPlus.MouseButton1Click:Connect(function() if not canClick or canClick() then aturIntensitasBloom(0.15); segarkanLabelGrafik() end end)
			row_BrightMinus.MouseButton1Click:Connect(function() if not canClick or canClick() then aturKecerahan(-0.2); segarkanLabelGrafik() end end)
			row_BrightPlus.MouseButton1Click:Connect(function() if not canClick or canClick() then aturKecerahan(0.2); segarkanLabelGrafik() end end)
			row_DOF_Toggle.MouseButton1Click:Connect(function() if not canClick or canClick() then tDOF(); segarkanLabelGrafik() end end)
			row_DOF_Minus.MouseButton1Click:Connect(function() if not canClick or canClick() then aturBlurDOF(-0.08); segarkanLabelGrafik() end end)
			row_DOF_Plus.MouseButton1Click:Connect(function() if not canClick or canClick() then aturBlurDOF(0.08); segarkanLabelGrafik() end end)
			-- Init
			task.defer(segarkanLabelGrafik)
			-- Hook updateLayout
			if typeof(updateLayout) == "function" then
				local _ul = updateLayout
				updateLayout = function(...)
					local r = {_ul(...)}
					task.defer(segarkanLabelGrafik)
					return table.unpack(r)
				end
			end
		end
	end

	-- Segarkan ukuran panel grafik saat preset ditekan + posisikan ulang
	do
		local function bungkusSegar(fn)
			return function(...)
				local r = {fn(...)}
				task.defer(function()
					local graphicsPanel = gui:FindFirstChild("GraphicsPanel", true)
					local graphicsContainer = graphicsPanel and graphicsPanel:FindFirstChild("Container")
					local isOpen = graphicsPanel and graphicsPanel.Visible
					if typeof(desiredHeightFor) == "function" and graphicsContainer and graphicsPanel and isOpen then
						local h = desiredHeightFor(graphicsContainer)
						graphicsPanel.Size = UDim2.new(0, sizes.freecamPanelWidth, 0, h)
						if typeof(positionFreecamBesideSettings)=="function" then positionFreecamBesideSettings() end
					end
				end)
				return table.unpack(r)
			end
		end
		if applyUltra then applyUltra = bungkusSegar(applyUltra) end
		if applyVeryUltra then applyVeryUltra = bungkusSegar(applyVeryUltra) end
		if applyHigh then applyHigh = bungkusSegar(applyHigh) end
		if applyLow then applyLow = bungkusSegar(applyLow) end
		if applySeasonSpring then applySeasonSpring = bungkusSegar(applySeasonSpring) end
		if applySeasonSummer then applySeasonSummer = bungkusSegar(applySeasonSummer) end
		if applySeasonAutumn then applySeasonAutumn = bungkusSegar(applySeasonAutumn) end
		if applySeasonWinter then applySeasonWinter = bungkusSegar(applySeasonWinter) end
		if applySeasonSakura then applySeasonSakura = bungkusSegar(applySeasonSakura) end
	end

	-- Dorongan awal agar posisi panel rapi
	task.defer(function()
		if typeof(positionFreecamBesideSettings)=="function" then positionFreecamBesideSettings() end
	end)
end)()

print("✅ Settings + Freecam + Personal Time siap. Preset waktu manual menghentikan auto-cycle. Gunakan Start/Stop Time (Personal) untuk mengubah status auto.")
