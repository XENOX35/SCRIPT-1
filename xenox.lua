-- XENOX HUB - Version complète et stable
print("XENOX HUB chargé !")

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local flying = false
local noclipping = false
local infiniteJump = false
local antiAfk = false
local flySpeed = 50
local currentWalkSpeed = 50
local espEnabled = false
local espDistance = 300
local antiRagdoll = false

local origBrightness = Lighting.Brightness
local origAmbient = Lighting.Ambient
local origOutdoorAmbient = Lighting.OutdoorAmbient
local origClockTime = Lighting.ClockTime
local origFogEnd = Lighting.FogEnd

local bg, bv = nil, nil
local noclipConn = nil
local antiAfkConn = nil
local antiRagdollConn = nil
local highlights = {}
local char, root, humanoid

local function getChar()
	char = player.Character or player.CharacterAdded:Wait()
	root = char:WaitForChild("HumanoidRootPart")
	humanoid = char:WaitForChild("Humanoid")
end

getChar()

-- ==================== SPLASH RGB ====================
local splashBg = Instance.new("Frame")
splashBg.Size = UDim2.new(1, 0, 1, 0)
splashBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
splashBg.BackgroundTransparency = 0.35
splashBg.BorderSizePixel = 0
splashBg.ZIndex = 10
splashBg.Parent = playerGui

local titleSplash = Instance.new("TextLabel")
titleSplash.Size = UDim2.new(0.85, 0, 0.14, 0)
titleSplash.Position = UDim2.new(0.075, 0, 0.42, 0)
titleSplash.BackgroundTransparency = 1
titleSplash.Text = "XENOX HUB"
titleSplash.Font = Enum.Font.GothamBlack
titleSplash.TextScaled = true
titleSplash.TextStrokeTransparency = 0.2
titleSplash.TextStrokeColor3 = Color3.new(0, 0, 0)
titleSplash.ZIndex = 11
titleSplash.Parent = playerGui

local subSplash = Instance.new("TextLabel")
subSplash.Size = UDim2.new(0.6, 0, 0.05, 0)
subSplash.Position = UDim2.new(0.2, 0, 0.57, 0)
subSplash.BackgroundTransparency = 1
subSplash.Text = "Chargement en cours..."
subSplash.TextColor3 = Color3.fromRGB(180, 180, 180)
subSplash.Font = Enum.Font.GothamBold
subSplash.TextScaled = true
subSplash.ZIndex = 11
subSplash.Parent = playerGui

local hue = 0
local splashConn = RunService.Heartbeat:Connect(function()
	hue = (hue + 0.014) % 1
	titleSplash.TextColor3 = Color3.fromHSV(hue, 1, 1)
	titleSplash.TextStrokeColor3 = Color3.fromHSV((hue + 0.5) % 1, 1, 0.3)
end)

wait(3)
splashConn:Disconnect()
titleSplash:Destroy()
subSplash:Destroy()
splashBg:Destroy()

-- ==================== INTERFACE ====================
local sg = Instance.new("ScreenGui")
sg.Name = "XENOXGUI"
sg.ResetOnSpawn = false
sg.Parent = playerGui

local uiHue = 0
local hideBtn

local rainbowList = {}
local function addRainbow(el, offset, prop)
	table.insert(rainbowList, {el=el, off=offset or 0, prop=prop or "BackgroundColor3"})
end

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 280, 0, 300)
mainFrame.Position = UDim2.new(0, 80, 0, 100)
mainFrame.BackgroundColor3 = Color3.fromRGB(11, 13, 20)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = sg
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.3
addRainbow(mainStroke, 0, "Color")

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 34)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 14)
addRainbow(titleBar, 0, "BackgroundColor3")

local titleBarCover = Instance.new("Frame")
titleBarCover.Size = UDim2.new(1, 0, 0, 14)
titleBarCover.Position = UDim2.new(0, 0, 1, -14)
titleBarCover.BorderSizePixel = 0
titleBarCover.Parent = titleBar
addRainbow(titleBarCover, 0, "BackgroundColor3")

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "✦  XENOX HUB"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 14
titleLabel.Parent = titleBar

RunService.Heartbeat:Connect(function()
	uiHue = (uiHue + 0.004) % 1
	for _, r in ipairs(rainbowList) do
		local h = (uiHue + r.off) % 1
		pcall(function()
			r.el[r.prop] = Color3.fromHSV(h, 0.8, 0.75)
		end)
	end
	if hideBtn then
		hideBtn.BackgroundColor3 = Color3.fromHSV(uiHue, 0.8, 0.65)
	end
end)

local dragging, dragStartPos, frameStartPos = false, nil, nil
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStartPos = input.Position
		frameStartPos = Vector2.new(mainFrame.AbsolutePosition.X, mainFrame.AbsolutePosition.Y)
	end
end)
titleBar.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement
		and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local delta = input.Position - dragStartPos
	local vp = workspace.CurrentCamera.ViewportSize
	local newX = math.clamp(frameStartPos.X + delta.X, 0, vp.X - mainFrame.AbsoluteSize.X)
	local newY = math.clamp(frameStartPos.Y + delta.Y, 0, vp.Y - mainFrame.AbsoluteSize.Y)
	mainFrame.Position = UDim2.new(0, newX, 0, newY)
end)

local tabCol = Instance.new("Frame")
tabCol.Size = UDim2.new(0, 72, 1, -36)
tabCol.Position = UDim2.new(0, 0, 0, 36)
tabCol.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
tabCol.BorderSizePixel = 0
tabCol.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout", tabCol)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Padding = UDim.new(0, 4)

local tabPad = Instance.new("UIPadding", tabCol)
tabPad.PaddingTop = UDim.new(0, 6)
tabPad.PaddingLeft = UDim.new(0, 5)
tabPad.PaddingRight = UDim.new(0, 5)

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -74, 1, -36)
contentArea.Position = UDim2.new(0, 74, 0, 36)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

local sep = Instance.new("Frame")
sep.Size = UDim2.new(0, 1, 1, -36)
sep.Position = UDim2.new(0, 72, 0, 36)
sep.BackgroundColor3 = Color3.fromRGB(30, 36, 50)
sep.BorderSizePixel = 0
sep.Parent = mainFrame

local tabs = {}
local tabButtons = {}

local function makeScrollContent(parent)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, 0, 1, 0)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 3
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.ElasticBehavior = Enum.ElasticBehavior.Always
	sf.Visible = false
	sf.Parent = parent
	addRainbow(sf, 0.1, "ScrollBarImageColor3")

	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundTransparency = 1
	f.Parent = sf

	local l = Instance.new("UIListLayout", f)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 4)

	local p = Instance.new("UIPadding", f)
	p.PaddingLeft = UDim.new(0, 5)
	p.PaddingRight = UDim.new(0, 5)
	p.PaddingTop = UDim.new(0, 5)
	p.PaddingBottom = UDim.new(0, 6)

	return sf, f
end

local function selectTab(name)
	for n, data in pairs(tabs) do
		data.scroll.Visible = (n == name)
		local btn = tabButtons[n]
		if n == name then
			btn.TextColor3 = Color3.new(1, 1, 1)
			btn.BackgroundTransparency = 0
		else
			btn.TextColor3 = Color3.fromRGB(130, 140, 160)
			btn.BackgroundTransparency = 0.7
		end
	end
end

local tabHueOffset = 0
local function addTab(name, icon, order)
	local scroll, content = makeScrollContent(contentArea)
	tabs[name] = {scroll = scroll, content = content}

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 50)
	btn.BackgroundColor3 = Color3.fromRGB(15, 18, 28)
	btn.BorderSizePixel = 0
	btn.Text = icon .. "\n" .. name
	btn.TextColor3 = Color3.fromRGB(130, 140, 160)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 8
	btn.LayoutOrder = order
	btn.Parent = tabCol
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	addRainbow(btn, tabHueOffset, "BackgroundColor3")
	tabHueOffset = tabHueOffset + 0.15

	tabButtons[name] = btn
	btn.MouseButton1Click:Connect(function() selectTab(name) end)

	return content
end

local mainContent = addTab("Main",   "🏠", 1)
local volContent  = addTab("Vol",    "🚀", 2)
local espContent  = addTab("ESP",    "👁",  3)
local miscContent = addTab("Divers", "⚙️", 4)

local elemHueOffset = 0

local function makeToggle(labelText, order, parent, onToggle)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.LayoutOrder = order
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke", btn)
	stroke.Thickness = 1
	addRainbow(stroke, elemHueOffset, "Color")
	elemHueOffset = (elemHueOffset + 0.07) % 1

	local lbl = Instance.new("TextLabel", btn)
	lbl.Size = UDim2.new(1, -50, 1, 0)
	lbl.Position = UDim2.new(0, 9, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(210, 218, 228)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local pill = Instance.new("Frame", btn)
	pill.Size = UDim2.new(0, 34, 0, 16)
	pill.Position = UDim2.new(1, -40, 0.5, -8)
	pill.BackgroundColor3 = Color3.fromRGB(190, 50, 50)
	pill.BorderSizePixel = 0
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local pillText = Instance.new("TextLabel", pill)
	pillText.Size = UDim2.new(1, 0, 1, 0)
	pillText.BackgroundTransparency = 1
	pillText.Text = "OFF"
	pillText.TextColor3 = Color3.new(1, 1, 1)
	pillText.Font = Enum.Font.GothamBold
	pillText.TextSize = 8

	local state = false
	btn.MouseButton1Click:Connect(function()
		state = not state
		pill.BackgroundColor3 = state and Color3.fromRGB(0, 185, 115) or Color3.fromRGB(190, 50, 50)
		pillText.Text = state and "ON" or "OFF"
		stroke.Transparency = state and 0 or 0.3
		onToggle(state)
	end)
end

local function makeSlider(labelText, order, parent, minVal, maxVal, defaultVal, onUpdate)
	local block = Instance.new("Frame")
	block.Size = UDim2.new(1, 0, 0, 46)
	block.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	block.BorderSizePixel = 0
	block.LayoutOrder = order
	block.Parent = parent
	Instance.new("UICorner", block).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke", block)
	stroke.Thickness = 1
	addRainbow(stroke, elemHueOffset, "Color")
	elemHueOffset = (elemHueOffset + 0.07) % 1

	local lbl = Instance.new("TextLabel", block)
	lbl.Size = UDim2.new(1, -10, 0, 20)
	lbl.Position = UDim2.new(0, 9, 0, 3)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText .. "  " .. defaultVal
	lbl.TextColor3 = Color3.fromRGB(210, 218, 228)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local track = Instance.new("Frame", block)
	track.Size = UDim2.new(1, -18, 0, 5)
	track.Position = UDim2.new(0, 9, 0, 30)
	track.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
	track.BorderSizePixel = 0
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local defaultPercent = (defaultVal - minVal) / (maxVal - minVal)

	local fill = Instance.new("Frame", track)
	fill.Size = UDim2.new(defaultPercent, 0, 1, 0)
	fill.BorderSizePixel = 0
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	addRainbow(fill, elemHueOffset, "BackgroundColor3")

	local knob = Instance.new("Frame", track)
	knob.Size = UDim2.new(0, 13, 0, 13)
	knob.Position = UDim2.new(defaultPercent, -6, 0.5, -6)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local draggingSlider = false
	knob.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if not draggingSlider then return end
		local rel = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local val = math.floor(minVal + (maxVal - minVal) * rel)
		lbl.Text = labelText .. "  " .. val
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, -6, 0.5, -6)
		onUpdate(val)
	end)
	UserInputService.InputEnded:Connect(function() draggingSlider = false end)
end

-- ==================== MAIN ====================
makeToggle("Saut Infini", 1, mainContent, function(state)
	infiniteJump = state
end)

makeSlider("Vitesse Marche", 2, mainContent, 16, 200, 50, function(val)
	currentWalkSpeed = val
	if humanoid then humanoid.WalkSpeed = val end
end)

local animIds = {
	{name = "Normal", id = ""},
	{name = "Glide",  id = "rbxassetid://616010382"},
	{name = "Ninja",  id = "rbxassetid://616066032"},
	{name = "Zombie", id = "rbxassetid://616163682"},
	{name = "Robot",  id = "rbxassetid://616091342"},
}

local animLabel = Instance.new("TextLabel")
animLabel.Size = UDim2.new(1, 0, 0, 16)
animLabel.BackgroundTransparency = 1
animLabel.Text = "Animation de marche"
animLabel.TextColor3 = Color3.fromRGB(210, 218, 228)
animLabel.Font = Enum.Font.GothamBold
animLabel.TextSize = 10
animLabel.TextXAlignment = Enum.TextXAlignment.Left
animLabel.LayoutOrder = 3
animLabel.Parent = mainContent

local animGrid = Instance.new("Frame")
animGrid.Size = UDim2.new(1, 0, 0, 70)
animGrid.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
animGrid.BorderSizePixel = 0
animGrid.LayoutOrder = 4
animGrid.Parent = mainContent
Instance.new("UICorner", animGrid).CornerRadius = UDim.new(0, 8)
local agStroke = Instance.new("UIStroke", animGrid)
agStroke.Thickness = 1
addRainbow(agStroke, 0.2, "Color")

local agLayout = Instance.new("UIGridLayout", animGrid)
agLayout.CellSize = UDim2.new(0, 54, 0, 24)
agLayout.CellPadding = UDim2.new(0, 4, 0, 4)
local agPad = Instance.new("UIPadding", animGrid)
agPad.PaddingLeft = UDim.new(0, 6)
agPad.PaddingTop = UDim.new(0, 6)

local currentAnimTrack = nil

local function applyWalkAnim(id)
	if not humanoid then return end
	if currentAnimTrack then
		pcall(function() currentAnimTrack:Stop() end)
		currentAnimTrack = nil
	end
	if id == "" then
		local animateScript = char:FindFirstChild("Animate")
		if animateScript then animateScript.Disabled = false end
		return
	end
	local animateScript = char:FindFirstChild("Animate")
	if animateScript then animateScript.Disabled = true end
	local anim = Instance.new("Animation")
	anim.AnimationId = id
	currentAnimTrack = humanoid.Animator:LoadAnimation(anim)
	currentAnimTrack.Looped = true
	currentAnimTrack:Play()
end

for _, animData in ipairs(animIds) do
	local btn = Instance.new("TextButton")
	btn.BackgroundColor3 = Color3.fromRGB(28, 33, 46)
	btn.BorderSizePixel = 0
	btn.Text = animData.name
	btn.TextColor3 = Color3.fromRGB(210, 218, 228)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 9
	btn.Parent = animGrid
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
	btn.MouseButton1Click:Connect(function()
		applyWalkAnim(animData.id)
	end)
end

-- ==================== VOL ====================
makeToggle("Voler", 1, volContent, function(state)
	flying = state
	if flying then
		if not root then return end
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		bg = Instance.new("BodyGyro")
		bg.MaxTorque = Vector3.new(4e5, 4e5, 4e5)
		bg.P = 9e4
		bg.D = 1e3
		bg.CFrame = root.CFrame
		bg.Parent = root
		bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bv.Velocity = Vector3.new(0, 0, 0)
		bv.Parent = root
	else
		if bg then bg:Destroy() bg = nil end
		if bv then bv:Destroy() bv = nil end
		humanoid.WalkSpeed = currentWalkSpeed
		humanoid.JumpPower = 50
	end
end)

makeSlider("Vitesse Vol", 2, volContent, 10, 200, 50, function(val)
	flySpeed = val
end)

-- ==================== ESP ====================
makeToggle("Aura ESP", 1, espContent, function(state)
	espEnabled = state
	if not espEnabled then
		for _, h in pairs(highlights) do h:Destroy() end
		highlights = {}
	end
end)

makeSlider("Distance ESP", 2, espContent, 50, 1000, 300, function(val)
	espDistance = val
end)

-- ==================== DIVERS ====================
makeToggle("Noclip", 1, miscContent, function(state)
	noclipping = state
	if noclipping then
		noclipConn = RunService.Stepped:Connect(function()
			if char then
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = false end
				end
			end
		end)
	else
		if noclipConn then noclipConn:Disconnect() noclipConn = nil end
	end
end)

makeToggle("Anti-AFK", 2, miscContent, function(state)
	antiAfk = state
	if antiAfk then
		local VirtualUser = game:GetService("VirtualUser")
		antiAfkConn = player.Idled:Connect(function()
			VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			wait(1)
			VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
		end)
	else
		if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
	end
end)

makeToggle("Fullbright", 3, miscContent, function(state)
	if state then
		Lighting.Brightness = 2
		Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect")
				or v:IsA("SunRaysEffect") or v:IsA("DepthOfFieldEffect") then
				v.Enabled = false
			end
		end
	else
		Lighting.Brightness = origBrightness
		Lighting.Ambient = origAmbient
		Lighting.OutdoorAmbient = origOutdoorAmbient
		Lighting.ClockTime = origClockTime
		Lighting.FogEnd = origFogEnd
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect")
				or v:IsA("SunRaysEffect") or v:IsA("DepthOfFieldEffect") then
				v.Enabled = true
			end
		end
	end
end)

makeToggle("Anti-Ragdoll", 4, miscContent, function(state)
	antiRagdoll = state
	if antiRagdoll then
		antiRagdollConn = RunService.Stepped:Connect(function()
			if humanoid then
				if humanoid:GetState() == Enum.HumanoidStateType.Ragdoll
					or humanoid:GetState() == Enum.HumanoidStateType.FallingDown then
					humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
		end)
	else
		if antiRagdollConn then antiRagdollConn:Disconnect() antiRagdollConn = nil end
	end
end)

local tpBlock = Instance.new("Frame")
tpBlock.Size = UDim2.new(1, 0, 0, 76)
tpBlock.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
tpBlock.BorderSizePixel = 0
tpBlock.LayoutOrder = 5
tpBlock.Parent = miscContent
Instance.new("UICorner", tpBlock).CornerRadius = UDim.new(0, 8)
local tpStroke = Instance.new("UIStroke", tpBlock)
tpStroke.Thickness = 1
addRainbow(tpStroke, elemHueOffset, "Color")

local tpLabel = Instance.new("TextLabel", tpBlock)
tpLabel.Size = UDim2.new(1, -10, 0, 18)
tpLabel.Position = UDim2.new(0, 9, 0, 4)
tpLabel.BackgroundTransparency = 1
tpLabel.Text = "Téléportation joueur"
tpLabel.TextColor3 = Color3.fromRGB(210, 218, 228)
tpLabel.Font = Enum.Font.GothamBold
tpLabel.TextSize = 10
tpLabel.TextXAlignment = Enum.TextXAlignment.Left

local tpInput = Instance.new("TextBox", tpBlock)
tpInput.Size = UDim2.new(0.62, 0, 0, 24)
tpInput.Position = UDim2.new(0, 7, 0, 26)
tpInput.BackgroundColor3 = Color3.fromRGB(28, 33, 46)
tpInput.BorderSizePixel = 0
tpInput.Text = ""
tpInput.PlaceholderText = "Pseudo..."
tpInput.TextColor3 = Color3.fromRGB(220, 225, 235)
tpInput.PlaceholderColor3 = Color3.fromRGB(90, 100, 120)
tpInput.Font = Enum.Font.GothamBold
tpInput.TextSize = 10
tpInput.ClearTextOnFocus = false
Instance.new("UICorner", tpInput).CornerRadius = UDim.new(0, 6)

local tpBtn = Instance.new("TextButton", tpBlock)
tpBtn.Size = UDim2.new(0.33, 0, 0, 24)
tpBtn.Position = UDim2.new(0.65, 0, 0, 26)
tpBtn.BorderSizePixel = 0
tpBtn.Text = "TP !"
tpBtn.TextColor3 = Color3.new(1, 1, 1)
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 10
Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)
addRainbow(tpBtn, 0.3, "BackgroundColor3")

local tpFeedback = Instance.new("TextLabel", tpBlock)
tpFeedback.Size = UDim2.new(1, -10, 0, 14)
tpFeedback.Position = UDim2.new(0, 9, 0, 56)
tpFeedback.BackgroundTransparency = 1
tpFeedback.Text = ""
tpFeedback.TextColor3 = Color3.fromRGB(0, 220, 170)
tpFeedback.Font = Enum.Font.GothamBold
tpFeedback.TextSize = 9
tpFeedback.TextXAlignment = Enum.TextXAlignment.Left

tpBtn.MouseButton1Click:Connect(function()
	local pseudo = tpInput.Text:lower()
	if pseudo == "" then
		tpFeedback.TextColor3 = Color3.fromRGB(255, 80, 80)
		tpFeedback.Text = "Entre un pseudo !"
		return
	end
	local target = nil
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Name:lower():find(pseudo) and plr ~= player then
			target = plr
			break
		end
	end
	if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
		if root then
			root.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
			tpFeedback.TextColor3 = Color3.fromRGB(0, 220, 170)
			tpFeedback.Text = "TP vers " .. target.Name .. " ✓"
		end
	else
		tpFeedback.TextColor3 = Color3.fromRGB(255, 80, 80)
		tpFeedback.Text = "Joueur introuvable !"
	end
	task.delay(2, function() tpFeedback.Text = "" end)
end)

-- ==================== PING + FPS WIDGET ====================
local statsFrame = Instance.new("Frame")
statsFrame.Size = UDim2.new(0, 110, 0, 50)
statsFrame.Position = UDim2.new(1, -120, 0, 10)
statsFrame.BackgroundColor3 = Color3.fromRGB(11, 13, 20)
statsFrame.BackgroundTransparency = 0.3
statsFrame.BorderSizePixel = 0
statsFrame.ZIndex = 5
statsFrame.Visible = false
statsFrame.Parent = sg
Instance.new("UICorner", statsFrame).CornerRadius = UDim.new(0, 10)
local statsStroke = Instance.new("UIStroke", statsFrame)
statsStroke.Thickness = 1.5
addRainbow(statsStroke, 0.5, "Color")

local fpsLabel = Instance.new("TextLabel", statsFrame)
fpsLabel.Size = UDim2.new(1, -10, 0.5, 0)
fpsLabel.Position = UDim2.new(0, 8, 0, 4)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS : --"
fpsLabel.TextColor3 = Color3.fromRGB(0, 220, 170)
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextSize = 15
fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
fpsLabel.TextStrokeTransparency = 0
fpsLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

local pingLabel = Instance.new("TextLabel", statsFrame)
pingLabel.Size = UDim2.new(1, -10, 0.5, 0)
pingLabel.Position = UDim2.new(0, 8, 0.5, 0)
pingLabel.BackgroundTransparency = 1
pingLabel.Text = "PING : --"
pingLabel.TextColor3 = Color3.fromRGB(0, 220, 170)
pingLabel.Font = Enum.Font.GothamBold
pingLabel.TextSize = 15
pingLabel.TextXAlignment = Enum.TextXAlignment.Left
pingLabel.TextStrokeTransparency = 0
pingLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

local frameCount = 0
local elapsed = 0

RunService.RenderStepped:Connect(function(dt)
	if not statsFrame.Visible then return end
	frameCount = frameCount + 1
	elapsed = elapsed + dt
	if elapsed >= 0.5 then
		local fps = math.floor(frameCount / elapsed)
		fpsLabel.Text = "FPS : " .. fps
		fpsLabel.TextColor3 = Color3.fromRGB(0, 220, 170)
		frameCount = 0
		elapsed = 0
	end
end)

RunService.Heartbeat:Connect(function()
	if not statsFrame.Visible then return end
	local ping = math.floor(player:GetNetworkPing() * 1000)
	pingLabel.Text = "PING : " .. ping .. "ms"
	pingLabel.TextColor3 = Color3.fromRGB(0, 220, 170)
end)

makeToggle("Ping + FPS", 6, miscContent, function(state)
	statsFrame.Visible = state
end)

selectTab("Main")

-- ==================== FLY LOGIC ====================
RunService.RenderStepped:Connect(function()
	if not flying or not bv or not bg or not root or not humanoid then return end
	local cam = workspace.CurrentCamera
	local camCF = cam.CFrame
	bg.CFrame = camCF
	local lookFlat = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
	local rightFlat = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
	if lookFlat.Magnitude > 0 then lookFlat = lookFlat.Unit end
	if rightFlat.Magnitude > 0 then rightFlat = rightFlat.Unit end
	local move = humanoid.MoveDirection
	local velocity = Vector3.new(0, 0, 0)
	if move.Magnitude > 0.05 then
		velocity = (lookFlat * move:Dot(lookFlat) + rightFlat * move:Dot(rightFlat)) * flySpeed
		velocity = velocity + Vector3.new(0, camCF.LookVector.Y * flySpeed, 0)
	end
	bv.Velocity = velocity
end)

-- ==================== ESP LOGIC ====================
RunService.RenderStepped:Connect(function()
	if not espEnabled or not root then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			local dist = (plr.Character.HumanoidRootPart.Position - root.Position).Magnitude
			if dist <= espDistance then
				if not highlights[plr] then
					local h = Instance.new("Highlight")
					h.Adornee = plr.Character
					h.FillColor = Color3.fromRGB(255, 0, 0)
					h.OutlineColor = Color3.fromRGB(255, 80, 80)
					h.FillTransparency = 0.7
					h.OutlineTransparency = 0
					h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					h.Parent = sg
					highlights[plr] = h
				end
			elseif highlights[plr] then
				highlights[plr]:Destroy()
				highlights[plr] = nil
			end
		end
	end
end)

-- ==================== SAUT INFINI ====================
UserInputService.JumpRequest:Connect(function()
	if infiniteJump and humanoid then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

-- ==================== BOUTON HIDE/SHOW ====================
hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 46, 0, 46)
hideBtn.Position = UDim2.new(0, 10, 0, 10)
hideBtn.Text = "X"
hideBtn.TextColor3 = Color3.new(1, 1, 1)
hideBtn.TextSize = 15
hideBtn.Font = Enum.Font.GothamBlack
hideBtn.ZIndex = 5
hideBtn.BorderSizePixel = 0
hideBtn.Parent = sg
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(1, 0)

hideBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
	hideBtn.Text = mainFrame.Visible and "X" or "✦"
end)

-- ==================== RESPAWN ====================
player.CharacterAdded:Connect(function()
	wait(0.5)
	getChar()
	if humanoid then humanoid.WalkSpeed = currentWalkSpeed end
	if noclipping then
		noclipConn = RunService.Stepped:Connect(function()
			if char then
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = false end
				end
			end
		end)
	end
	if antiRagdoll then
		antiRagdollConn = RunService.Stepped:Connect(function()
			if humanoid then
				if humanoid:GetState() == Enum.HumanoidStateType.Ragdoll
					or humanoid:GetState() == Enum.HumanoidStateType.FallingDown then
					humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
		end)
	end
	if flying then
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		bg = Instance.new("BodyGyro")
		bg.MaxTorque = Vector3.new(4e5, 4e5, 4e5)
		bg.P = 9e4
		bg.D = 1e3
		bg.CFrame = root.CFrame
		bg.Parent = root
		bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bv.Velocity = Vector3.new(0, 0, 0)
		bv.Parent = root
	end
end)

-- ==================== MESSAGE CHARGEMENT ====================
local msg = Instance.new("TextLabel")
msg.Size = UDim2.new(0.65, 0, 0.07, 0)
msg.Position = UDim2.new(0.175, 0, 0.04, 0)
msg.BackgroundTransparency = 0.35
msg.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
msg.Text = "XENOX HUB chargé ✓"
msg.TextSize = 15
msg.Font = Enum.Font.GothamBold
msg.Parent = sg
Instance.new("UICorner", msg).CornerRadius = UDim.new(0, 8)
addRainbow(msg, 0, "TextColor3")
wait(3)
msg:Destroy()
