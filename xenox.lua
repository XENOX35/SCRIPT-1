-- XENOX HUB - Version complète et stable
print("XENOX HUB chargé !")

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local flying = false
local noclipping = false
local infiniteJump = false
local flySpeed = 50
local currentWalkSpeed = 50
local espEnabled = false
local espDistance = 300

local bg, bv = nil, nil
local noclipConn = nil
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
titleSplash.TextColor3 = Color3.fromRGB(255, 0, 255)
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

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 220, 0, 330)
mainFrame.Position = UDim2.new(0, 80, 0, 120)
mainFrame.BackgroundColor3 = Color3.fromRGB(11, 13, 20)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = sg
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.3

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.BackgroundColor3 = Color3.fromRGB(0, 175, 135)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 14)

local titleBarCover = Instance.new("Frame")
titleBarCover.Size = UDim2.new(1, 0, 0, 14)
titleBarCover.Position = UDim2.new(0, 0, 1, -14)
titleBarCover.BackgroundColor3 = titleBar.BackgroundColor3
titleBarCover.BorderSizePixel = 0
titleBarCover.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "✦  XENOX HUB"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 15
titleLabel.Parent = titleBar

RunService.Heartbeat:Connect(function()
	uiHue = (uiHue + 0.004) % 1
	local cDark = Color3.fromHSV(uiHue, 0.8, 0.65)
	mainStroke.Color = Color3.fromHSV(uiHue, 0.75, 1)
	titleBar.BackgroundColor3 = cDark
	titleBarCover.BackgroundColor3 = cDark
	if hideBtn then hideBtn.BackgroundColor3 = cDark end
end)

-- Drag
local dragging, dragStartPos, frameStartPos = false, nil, nil
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStartPos = input.Position
		frameStartPos = Vector2.new(mainFrame.Position.X.Offset, mainFrame.Position.Y.Offset)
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

-- Scroll
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, 0, 1, -40)
scrollFrame.Position = UDim2.new(0, 0, 0, 40)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 3
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 220, 170)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.ElasticBehavior = Enum.ElasticBehavior.Always
scrollFrame.Parent = mainFrame

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 0, 0)
content.AutomaticSize = Enum.AutomaticSize.Y
content.BackgroundTransparency = 1
content.Parent = scrollFrame

local layout = Instance.new("UIListLayout", content)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 5)

local uiPad = Instance.new("UIPadding", content)
uiPad.PaddingLeft = UDim.new(0, 8)
uiPad.PaddingRight = UDim.new(0, 8)
uiPad.PaddingTop = UDim.new(0, 6)
uiPad.PaddingBottom = UDim.new(0, 10)

-- ==================== UTILITAIRES ====================
local sectionLabels = {}
local sHue = 0
RunService.Heartbeat:Connect(function()
	sHue = (sHue + 0.005) % 1
	for _, lbl in ipairs(sectionLabels) do
		lbl.TextColor3 = Color3.fromHSV(sHue, 0.75, 1)
	end
end)

local function makeSection(text, order)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 16)
	lbl.BackgroundTransparency = 1
	lbl.Text = "── " .. text
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.LayoutOrder = order
	lbl.Parent = content
	table.insert(sectionLabels, lbl)
end

local function makeToggle(labelText, order, onToggle)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.LayoutOrder = order
	btn.Parent = content
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

	local stroke = Instance.new("UIStroke", btn)
	stroke.Thickness = 1
	stroke.Color = Color3.fromRGB(38, 44, 58)

	local lbl = Instance.new("TextLabel", btn)
	lbl.Size = UDim2.new(1, -52, 1, 0)
	lbl.Position = UDim2.new(0, 11, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(210, 218, 228)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local pill = Instance.new("Frame", btn)
	pill.Size = UDim2.new(0, 38, 0, 18)
	pill.Position = UDim2.new(1, -44, 0.5, -9)
	pill.BackgroundColor3 = Color3.fromRGB(190, 50, 50)
	pill.BorderSizePixel = 0
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local pillText = Instance.new("TextLabel", pill)
	pillText.Size = UDim2.new(1, 0, 1, 0)
	pillText.BackgroundTransparency = 1
	pillText.Text = "OFF"
	pillText.TextColor3 = Color3.new(1, 1, 1)
	pillText.Font = Enum.Font.GothamBold
	pillText.TextSize = 9

	local state = false
	btn.MouseButton1Click:Connect(function()
		state = not state
		pill.BackgroundColor3 = state and Color3.fromRGB(0, 185, 115) or Color3.fromRGB(190, 50, 50)
		pillText.Text = state and "ON" or "OFF"
		stroke.Color = state and Color3.fromRGB(0, 175, 120) or Color3.fromRGB(38, 44, 58)
		onToggle(state)
	end)
end

local function makeSlider(labelText, order, minVal, maxVal, defaultVal, color, onUpdate)
	local block = Instance.new("Frame")
	block.Size = UDim2.new(1, 0, 0, 50)
	block.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	block.BorderSizePixel = 0
	block.LayoutOrder = order
	block.Parent = content
	Instance.new("UICorner", block).CornerRadius = UDim.new(0, 9)
	local stroke = Instance.new("UIStroke", block)
	stroke.Thickness = 1
	stroke.Color = Color3.fromRGB(38, 44, 58)

	local lbl = Instance.new("TextLabel", block)
	lbl.Size = UDim2.new(1, -10, 0, 22)
	lbl.Position = UDim2.new(0, 11, 0, 4)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText .. "  " .. defaultVal
	lbl.TextColor3 = Color3.fromRGB(210, 218, 228)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local track = Instance.new("Frame", block)
	track.Size = UDim2.new(1, -22, 0, 5)
	track.Position = UDim2.new(0, 11, 0, 32)
	track.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
	track.BorderSizePixel = 0
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local defaultPercent = (defaultVal - minVal) / (maxVal - minVal)

	local fill = Instance.new("Frame", track)
	fill.Size = UDim2.new(defaultPercent, 0, 1, 0)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame", track)
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new(defaultPercent, -7, 0.5, -7)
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
		knob.Position = UDim2.new(rel, -7, 0.5, -7)
		onUpdate(val)
	end)
	UserInputService.InputEnded:Connect(function() draggingSlider = false end)
end

-- ==================== CONTENU ====================

makeSection("MOUVEMENT", 1)

makeSlider("Vitesse Marche", 2, 16, 200, 50, Color3.fromRGB(0, 200, 255), function(val)
	currentWalkSpeed = val
	if humanoid then humanoid.WalkSpeed = val end
end)

makeToggle("Saut Infini", 3, function(state)
	infiniteJump = state
end)

makeSection("VOL", 4)

makeToggle("Voler", 5, function(state)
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

makeSlider("Vitesse Vol", 6, 10, 200, 50, Color3.fromRGB(0, 180, 255), function(val)
	flySpeed = val
end)

makeSection("DIVERS", 7)

makeToggle("Noclip", 8, function(state)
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

makeSection("ESP", 9)

makeToggle("Aura ESP", 10, function(state)
	espEnabled = state
	if not espEnabled then
		for _, h in pairs(highlights) do h:Destroy() end
		highlights = {}
	end
end)

makeSlider("Distance ESP", 11, 50, 1000, 300, Color3.fromRGB(255, 80, 80), function(val)
	espDistance = val
end)

-- ==================== FLY LOGIC — MONTER/DESCENDRE CORRIGÉ ====================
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
		local dot_forward = move:Dot(lookFlat)
		local dot_right = move:Dot(rightFlat)
		velocity = (lookFlat * dot_forward + rightFlat * dot_right) * flySpeed
		-- ← Monter/descendre selon l'angle de la caméra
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
hideBtn.Size = UDim2.new(0, 52, 0, 52)
hideBtn.Position = UDim2.new(0, 10, 0, 10)
hideBtn.BackgroundColor3 = Color3.fromRGB(0, 175, 135)
hideBtn.Text = "X"
hideBtn.TextColor3 = Color3.new(1, 1, 1)
hideBtn.TextSize = 16
hideBtn.Font = Enum.Font.GothamBlack
hideBtn.ZIndex = 5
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
msg.TextColor3 = Color3.fromRGB(0, 220, 170)
msg.TextSize = 16
msg.Font = Enum.Font.GothamBold
msg.Parent = sg
Instance.new("UICorner", msg).CornerRadius = UDim.new(0, 8)
wait(3)
msg:Destroy()
