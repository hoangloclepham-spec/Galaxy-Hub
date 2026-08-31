local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local currentSpeed = 16
local speedEnabled = true

local currentJump = 50
local jumpEnabled = true

local flySpeed = 60
local flying = false

local minimized = false
local closed = false

local galaxyAnimationEnabled = true
local settingsOpen = false

--==================================================
-- SPECTATE SETTINGS
--==================================================

local spectateOpen = false
local spectating = false
local selectedPlayer = nil
local spectateCharacterConnection = nil

--==================================================
-- CHARACTER
--==================================================

local character
local humanoid
local root

local bodyVelocity
local bodyGyro

local function getCharacter()
	character = player.Character or player.CharacterAdded:Wait()
	humanoid = character:WaitForChild("Humanoid")
	root = character:WaitForChild("HumanoidRootPart")

	return character, humanoid, root
end

getCharacter()

--==================================================
-- SPEED
--==================================================

local function applySpeed()
	if not speedEnabled then
		return
	end

	if humanoid then
		humanoid.WalkSpeed = currentSpeed
	end
end

--==================================================
-- JUMP
--==================================================

local function applyJump()
	if not jumpEnabled then
		return
	end

	if humanoid then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = currentJump
	end
end

--==================================================
-- FLY
--==================================================

local function stopFly()
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end

	if humanoid then
		humanoid.PlatformStand = false
	end
end

local function startFly()
	if not root or not humanoid then
		return
	end

	stopFly()

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bodyVelocity.P = 10000
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = root

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	bodyGyro.P = 10000
	bodyGyro.D = 500
	bodyGyro.CFrame = root.CFrame
	bodyGyro.Parent = root

	humanoid.PlatformStand = true
end

--==================================================
-- OLD GUI CLEANUP
--==================================================

local oldGui = playerGui:FindFirstChild("LocNerinGalaxyHub")

if oldGui then
	oldGui:Destroy()
end

--==================================================
-- GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "LocNerinGalaxyHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

--==================================================
-- MAIN FRAME
--==================================================

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 345)
frame.Position = UDim2.new(0.5, -170, 0.5, -172)
frame.BackgroundColor3 = Color3.fromRGB(5, 7, 20)
frame.BorderSizePixel = 0
frame.Active = true
frame.ClipsDescendants = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(110, 125, 230)
stroke.Thickness = 1.5
stroke.Transparency = 0.15
stroke.Parent = frame

--==================================================
-- GALAXY BACKGROUND
--==================================================

local galaxy = Instance.new("Frame")
galaxy.Name = "GalaxyBackground"
galaxy.Size = UDim2.new(1, 0, 1, 0)
galaxy.Position = UDim2.fromOffset(0, 0)
galaxy.BackgroundColor3 = Color3.fromRGB(5, 7, 20)
galaxy.BorderSizePixel = 0
galaxy.ZIndex = 0
galaxy.ClipsDescendants = true
galaxy.Parent = frame

local galaxyCorner = Instance.new("UICorner")
galaxyCorner.CornerRadius = UDim.new(0, 16)
galaxyCorner.Parent = galaxy

--==================================================
-- GALAXY GRADIENT
--==================================================

local galaxyGradient = Instance.new("UIGradient")

galaxyGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(
		0,
		Color3.fromRGB(4, 6, 20)
	),

	ColorSequenceKeypoint.new(
		0.3,
		Color3.fromRGB(17, 10, 45)
	),

	ColorSequenceKeypoint.new(
		0.5,
		Color3.fromRGB(7, 20, 48)
	),

	ColorSequenceKeypoint.new(
		0.72,
		Color3.fromRGB(26, 9, 49)
	),

	ColorSequenceKeypoint.new(
		1,
		Color3.fromRGB(3, 5, 18)
	)
})

galaxyGradient.Rotation = 0
galaxyGradient.Parent = galaxy

--==================================================
-- NEBULA
--==================================================

local nebulaData = {
	{
		size = UDim2.fromOffset(230, 110),
		position = UDim2.new(0.05, 0, 0.18, 0),
		color = Color3.fromRGB(55, 35, 120),
		transparency = 0.82,
		speed = 0.16
	},

	{
		size = UDim2.fromOffset(260, 125),
		position = UDim2.new(0.50, 0, 0.48, 0),
		color = Color3.fromRGB(25, 70, 135),
		transparency = 0.84,
		speed = -0.12
	},

	{
		size = UDim2.fromOffset(200, 100),
		position = UDim2.new(0.15, 0, 0.70, 0),
		color = Color3.fromRGB(105, 30, 120),
		transparency = 0.87,
		speed = 0.09
	}
}

local nebulaObjects = {}

for _, data in ipairs(nebulaData) do

	local nebula = Instance.new("Frame")

	nebula.Size = data.size
	nebula.Position = data.position
	nebula.BackgroundColor3 = data.color
	nebula.BackgroundTransparency = data.transparency
	nebula.BorderSizePixel = 0
	nebula.ZIndex = 1
	nebula.Parent = galaxy

	local nebulaCorner = Instance.new("UICorner")
	nebulaCorner.CornerRadius = UDim.new(1, 0)
	nebulaCorner.Parent = nebula

	local gradient = Instance.new("UIGradient")

	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.2),
		NumberSequenceKeypoint.new(1, 1)
	})

	gradient.Rotation = 30
	gradient.Parent = nebula

	table.insert(nebulaObjects, {
		object = nebula,
		speed = data.speed,
		rotation = 30
	})
end

--==================================================
-- STAR FIELD
--==================================================

local stars = {}

math.randomseed(os.clock() * 100000)

for i = 1, 95 do

	local star = Instance.new("Frame")

	local size = math.random(1, 3)

	star.Size = UDim2.fromOffset(size, size)

	local baseX = math.random(2, 98) / 100
	local baseY = math.random(2, 98) / 100

	star.Position = UDim2.new(
		baseX,
		0,
		baseY,
		0
	)

	local brightness = math.random(175, 255)

	star.BackgroundColor3 = Color3.fromRGB(
		brightness,
		math.random(180, 245),
		255
	)

	star.BackgroundTransparency =
		math.random(25, 80) / 100

	star.BorderSizePixel = 0
	star.ZIndex = 2
	star.Parent = galaxy

	local starCorner = Instance.new("UICorner")
	starCorner.CornerRadius = UDim.new(1, 0)
	starCorner.Parent = star

	table.insert(stars, {
		object = star,
		baseX = baseX,
		baseY = baseY,
		speed = math.random(2, 10) / 1000,
		phase = math.random() * math.pi * 2,
		twinkle = math.random(1, 4)
	})
end

--==================================================
-- SPIRAL GALAXIES
--==================================================

local galaxies = {}

local function createSpiralGalaxy(
	centerX,
	centerY,
	scale,
	rotationSpeed,
	starCount,
	transparency
)

	local container = Instance.new("Frame")

	container.Size = UDim2.fromOffset(
		220 * scale,
		150 * scale
	)

	container.AnchorPoint =
		Vector2.new(0.5, 0.5)

	container.Position = UDim2.new(
		centerX,
		0,
		centerY,
		0
	)

	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.ZIndex = 1
	container.Parent = galaxy

	local core = Instance.new("Frame")

	core.Size = UDim2.fromOffset(
		34 * scale,
		34 * scale
	)

	core.AnchorPoint =
		Vector2.new(0.5, 0.5)

	core.Position =
		UDim2.fromScale(0.5, 0.5)

	core.BackgroundColor3 =
		Color3.fromRGB(215, 220, 255)

	core.BackgroundTransparency =
		transparency

	core.BorderSizePixel = 0
	core.ZIndex = 2
	core.Parent = container

	local coreCorner = Instance.new("UICorner")
	coreCorner.CornerRadius = UDim.new(1, 0)
	coreCorner.Parent = core

	local galaxyStars = {}

	for i = 1, starCount do

		local particle = Instance.new("Frame")

		local size = math.random(1, 3)

		particle.Size =
			UDim2.fromOffset(size, size)

		particle.AnchorPoint =
			Vector2.new(0.5, 0.5)

		local t = i / starCount

		local radius =
			8 + t * (72 * scale)

		local armOffset =
			(i % 2 == 0 and 0 or math.pi)
			+ math.random(-30, 30) / 100

		local angle =
			t * math.pi * 4
			+ armOffset

		local x =
			0.5
			+ math.cos(angle)
			* radius
			/ (220 * scale)

		local y =
			0.5
			+ math.sin(angle)
			* radius
			/ (150 * scale)

		particle.Position =
			UDim2.fromScale(x, y)

		particle.BackgroundColor3 =
			Color3.fromRGB(
				math.random(150, 255),
				math.random(160, 235),
				255
			)

		particle.BackgroundTransparency =
			math.clamp(
				transparency
				+ math.random(-10, 15) / 100,
				0,
				0.95
			)

		particle.BorderSizePixel = 0
		particle.ZIndex = 2
		particle.Parent = container

		local particleCorner = Instance.new("UICorner")
		particleCorner.CornerRadius = UDim.new(1, 0)
		particleCorner.Parent = particle

		table.insert(galaxyStars, {
			object = particle,
			radius = radius,
			angle = angle,
			orbitSpeed =
				rotationSpeed
				* (0.45 + math.random() * 0.8),
			verticalScale =
				0.7 + math.random() * 0.25
		})
	end

	table.insert(galaxies, {
		container = container,
		core = core,
		stars = galaxyStars,
		rotation = 0,
		speed = rotationSpeed
	})
end

createSpiralGalaxy(
	0.23,
	0.30,
	0.72,
	0.22,
	55,
	0.45
)

createSpiralGalaxy(
	0.80,
	0.68,
	0.52,
	-0.17,
	42,
	0.58
)

createSpiralGalaxy(
	0.48,
	0.82,
	0.34,
	0.12,
	28,
	0.68
)

--==================================================
-- SHOOTING STARS
--==================================================

local shootingStars = {}

for i = 1, 3 do

	local meteor = Instance.new("Frame")

	meteor.Size = UDim2.fromOffset(
		math.random(25, 50),
		1
	)

	meteor.BackgroundColor3 =
		Color3.fromRGB(190, 225, 255)

	meteor.BackgroundTransparency = 1
	meteor.BorderSizePixel = 0
	meteor.Rotation = -25
	meteor.ZIndex = 3
	meteor.Parent = galaxy

	table.insert(shootingStars, {
		object = meteor,
		timer = math.random(2, 8),
		progress = 0,
		speed = math.random(25, 45) / 100
	})
end

--==================================================
-- TOP BAR
--==================================================

local topBar = Instance.new("Frame")

topBar.Size =
	UDim2.new(1, 0, 0, 50)

topBar.BackgroundColor3 =
	Color3.fromRGB(13, 17, 40)

topBar.BackgroundTransparency = 0.12
topBar.BorderSizePixel = 0
topBar.ZIndex = 5
topBar.Parent = frame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 16)
topCorner.Parent = topBar

local topGradient = Instance.new("UIGradient")

topGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(
		0,
		Color3.fromRGB(15, 24, 60)
	),

	ColorSequenceKeypoint.new(
		0.5,
		Color3.fromRGB(35, 19, 70)
	),

	ColorSequenceKeypoint.new(
		1,
		Color3.fromRGB(10, 20, 52)
	)
})

topGradient.Parent = topBar

--==================================================
-- TITLE
--==================================================

local title = Instance.new("TextLabel")

title.Size =
	UDim2.new(1, -195, 1, 0)

title.Position =
	UDim2.fromOffset(16, 0)

title.BackgroundTransparency = 1
title.Text = "✦  GALAXY HUB"
title.TextColor3 =
	Color3.fromRGB(235, 240, 255)

title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment =
	Enum.TextXAlignment.Left

title.ZIndex = 6
title.Parent = topBar

--==================================================
-- SPECTATE BUTTON
--==================================================

local spectateButton = Instance.new("TextButton")

spectateButton.Size =
	UDim2.fromOffset(34, 34)

spectateButton.Position =
	UDim2.new(1, -156, 0, 8)

spectateButton.BackgroundColor3 =
	Color3.fromRGB(45, 50, 82)

spectateButton.Text = "◉"

spectateButton.TextColor3 =
	Color3.fromRGB(225, 230, 255)

spectateButton.TextSize = 17
spectateButton.Font = Enum.Font.GothamBold
spectateButton.BorderSizePixel = 0
spectateButton.ZIndex = 7
spectateButton.Parent = topBar

local spectateButtonCorner = Instance.new("UICorner")
spectateButtonCorner.CornerRadius =
	UDim.new(0, 9)
spectateButtonCorner.Parent =
	spectateButton

--==================================================
-- MINIMIZE
--==================================================

local minimize = Instance.new("TextButton")

minimize.Size =
	UDim2.fromOffset(34, 34)

minimize.Position =
	UDim2.new(1, -116, 0, 8)

minimize.BackgroundColor3 =
	Color3.fromRGB(45, 50, 82)

minimize.Text = "−"

minimize.TextColor3 =
	Color3.fromRGB(230, 235, 255)

minimize.TextSize = 21
minimize.Font = Enum.Font.GothamBold
minimize.BorderSizePixel = 0
minimize.ZIndex = 7
minimize.Parent = topBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius =
	UDim.new(0, 9)
minCorner.Parent = minimize

--==================================================
-- SETTINGS BUTTON
--==================================================

local settingsButton = Instance.new("TextButton")

settingsButton.Size =
	UDim2.fromOffset(34, 34)

settingsButton.Position =
	UDim2.new(1, -76, 0, 8)

settingsButton.BackgroundColor3 =
	Color3.fromRGB(45, 50, 82)

settingsButton.Text = "⚙"

settingsButton.TextColor3 =
	Color3.fromRGB(225, 230, 255)

settingsButton.TextSize = 18
settingsButton.Font = Enum.Font.GothamBold
settingsButton.BorderSizePixel = 0
settingsButton.ZIndex = 7
settingsButton.Parent = topBar

local settingsCorner = Instance.new("UICorner")
settingsCorner.CornerRadius =
	UDim.new(0, 9)
settingsCorner.Parent =
	settingsButton

--==================================================
-- CLOSE
--==================================================

local close = Instance.new("TextButton")

close.Size =
	UDim2.fromOffset(34, 34)

close.Position =
	UDim2.new(1, -38, 0, 8)

close.BackgroundColor3 =
	Color3.fromRGB(75, 35, 58)

close.Text = "×"

close.TextColor3 =
	Color3.fromRGB(255, 215, 230)

close.TextSize = 21
close.Font = Enum.Font.GothamBold
close.BorderSizePixel = 0
close.ZIndex = 7
close.Parent = topBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius =
	UDim.new(0, 9)
closeCorner.Parent = close

--==================================================
-- CREDIT
--==================================================

local creator = Instance.new("TextLabel")

creator.Size =
	UDim2.fromOffset(120, 22)

creator.Position =
	UDim2.fromOffset(16, 52)

creator.BackgroundTransparency = 1
creator.Text = "by LocNerin"
creator.TextColor3 =
	Color3.fromRGB(145, 160, 210)

creator.TextSize = 11
creator.Font = Enum.Font.GothamMedium
creator.TextXAlignment =
	Enum.TextXAlignment.Left

creator.ZIndex = 6
creator.Parent = frame

--==================================================
-- HELPERS
--==================================================

local function createLabel(text, y)

	local label = Instance.new("TextLabel")

	label.Size =
		UDim2.fromOffset(130, 20)

	label.Position =
		UDim2.fromOffset(16, y)

	label.BackgroundTransparency = 1
	label.Text = text

	label.TextColor3 =
		Color3.fromRGB(170, 185, 225)

	label.TextSize = 11
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment =
		Enum.TextXAlignment.Left

	label.ZIndex = 6
	label.Parent = frame

	return label
end

local function createBox(x, y, width, text)

	local box = Instance.new("TextBox")

	box.Size =
		UDim2.fromOffset(width, 42)

	box.Position =
		UDim2.fromOffset(x, y)

	box.BackgroundColor3 =
		Color3.fromRGB(19, 24, 48)

	box.BackgroundTransparency = 0.08
	box.TextColor3 =
		Color3.fromRGB(240, 243, 255)

	box.Text = text
	box.TextSize = 16
	box.Font = Enum.Font.Gotham
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.ZIndex = 6
	box.Parent = frame

	local c = Instance.new("UICorner")
	c.CornerRadius =
		UDim.new(0, 10)
	c.Parent = box

	local s = Instance.new("UIStroke")
	s.Color =
		Color3.fromRGB(80, 100, 175)

	s.Transparency = 0.3
	s.Parent = box

	return box
end

local function createToggle(x, y)

	local button = Instance.new("TextButton")

	button.Size =
		UDim2.fromOffset(105, 42)

	button.Position =
		UDim2.fromOffset(x, y)

	button.BorderSizePixel = 0
	button.TextSize = 15
	button.Font = Enum.Font.GothamBold
	button.ZIndex = 6
	button.Parent = frame

	local c = Instance.new("UICorner")

	c.CornerRadius =
		UDim.new(0, 10)

	c.Parent = button

	return button
end

--==================================================
-- SPEED UI
--==================================================

local speedLabel =
	createLabel("SPEED", 76)

local speedBox =
	createBox(
		16,
		98,
		175,
		tostring(currentSpeed)
	)

speedBox.PlaceholderText = "Speed"

local speedToggle =
	createToggle(215, 98)

--==================================================
-- JUMP UI
--==================================================

local jumpLabel =
	createLabel("JUMP POWER", 151)

local jumpBox =
	createBox(
		16,
		173,
		175,
		tostring(currentJump)
	)

jumpBox.PlaceholderText =
	"Jump Power"

local jumpToggle =
	createToggle(215, 173)

--==================================================
-- FLY UI
--==================================================

local flyLabel =
	createLabel("FLY", 226)

local flySpeedBox =
	createBox(
		16,
		248,
		175,
		tostring(flySpeed)
	)

flySpeedBox.PlaceholderText =
	"Fly Speed"

local flyButton =
	createToggle(215, 248)

--==================================================
-- STATUS
--==================================================

local status = Instance.new("TextLabel")

status.Size =
	UDim2.new(1, -32, 0, 35)

status.Position =
	UDim2.fromOffset(16, 300)

status.BackgroundTransparency = 1
status.TextSize = 11
status.Font = Enum.Font.GothamMedium
status.TextXAlignment =
	Enum.TextXAlignment.Left

status.ZIndex = 6
status.Parent = frame

--==================================================
-- SETTINGS PANEL
--==================================================

local settingsPanel = Instance.new("Frame")

settingsPanel.Size =
	UDim2.fromOffset(300, 230)

settingsPanel.Position =
	UDim2.new(0.5, -150, 0.5, -115)

settingsPanel.BackgroundColor3 =
	Color3.fromRGB(10, 13, 30)

settingsPanel.BackgroundTransparency = 0.03
settingsPanel.BorderSizePixel = 0
settingsPanel.Visible = false
settingsPanel.ZIndex = 20
settingsPanel.Parent = frame

local settingsCorner = Instance.new("UICorner")
settingsCorner.CornerRadius =
	UDim.new(0, 14)
settingsCorner.Parent =
	settingsPanel

local settingsStroke = Instance.new("UIStroke")
settingsStroke.Color =
	Color3.fromRGB(105, 125, 225)

settingsStroke.Thickness = 1.5
settingsStroke.Transparency = 0.15
settingsStroke.Parent = settingsPanel

local settingsTitle = Instance.new("TextLabel")

settingsTitle.Size =
	UDim2.new(1, -55, 0, 45)

settingsTitle.Position =
	UDim2.fromOffset(16, 0)

settingsTitle.BackgroundTransparency = 1
settingsTitle.Text = "⚙  SETTINGS"

settingsTitle.TextColor3 =
	Color3.fromRGB(235, 240, 255)

settingsTitle.TextSize = 16
settingsTitle.Font = Enum.Font.GothamBold
settingsTitle.TextXAlignment =
	Enum.TextXAlignment.Left

settingsTitle.ZIndex = 21
settingsTitle.Parent = settingsPanel

local settingsClose = Instance.new("TextButton")

settingsClose.Size =
	UDim2.fromOffset(32, 32)

settingsClose.Position =
	UDim2.new(1, -40, 0, 7)

settingsClose.BackgroundColor3 =
	Color3.fromRGB(50, 53, 78)

settingsClose.Text = "×"

settingsClose.TextColor3 =
	Color3.fromRGB(235, 238, 255)

settingsClose.TextSize = 19
settingsClose.Font = Enum.Font.GothamBold
settingsClose.BorderSizePixel = 0
settingsClose.ZIndex = 22
settingsClose.Parent = settingsPanel

local settingsCloseCorner =
	Instance.new("UICorner")

settingsCloseCorner.CornerRadius =
	UDim.new(0, 8)

settingsCloseCorner.Parent =
	settingsClose

local animationText = Instance.new("TextLabel")

animationText.Size =
	UDim2.new(1, -140, 0, 42)

animationText.Position =
	UDim2.fromOffset(18, 62)

animationText.BackgroundTransparency = 1
animationText.Text =
	"Galaxy Animation"

animationText.TextColor3 =
	Color3.fromRGB(220, 225, 245)

animationText.TextSize = 13
animationText.Font =
	Enum.Font.GothamMedium

animationText.TextXAlignment =
	Enum.TextXAlignment.Left

animationText.ZIndex = 21
animationText.Parent =
	settingsPanel

local animationDescription =
	Instance.new("TextLabel")

animationDescription.Size =
	UDim2.new(1, -140, 0, 30)

animationDescription.Position =
	UDim2.fromOffset(18, 92)

animationDescription.BackgroundTransparency = 1

animationDescription.Text =
	"Stars, galaxies & nebula movement"

animationDescription.TextColor3 =
	Color3.fromRGB(135, 145, 180)

animationDescription.TextSize = 9
animationDescription.Font = Enum.Font.Gotham
animationDescription.TextXAlignment =
	Enum.TextXAlignment.Left

animationDescription.ZIndex = 21
animationDescription.Parent =
	settingsPanel

local animationToggle =
	Instance.new("TextButton")

animationToggle.Size =
	UDim2.fromOffset(90, 38)

animationToggle.Position =
	UDim2.new(1, -108, 0, 70)

animationToggle.BorderSizePixel = 0
animationToggle.TextSize = 13
animationToggle.Font =
	Enum.Font.GothamBold

animationToggle.ZIndex = 22
animationToggle.Parent =
	settingsPanel

local animationToggleCorner =
	Instance.new("UICorner")

animationToggleCorner.CornerRadius =
	UDim.new(0, 9)

animationToggleCorner.Parent =
	animationToggle

local settingsInfo =
	Instance.new("TextLabel")

settingsInfo.Size =
	UDim2.new(1, -36, 0, 50)

settingsInfo.Position =
	UDim2.fromOffset(18, 145)

settingsInfo.BackgroundTransparency = 1

settingsInfo.Text =
	"Animation is client-side and does not affect gameplay."

settingsInfo.TextColor3 =
	Color3.fromRGB(120, 130, 165)

settingsInfo.TextSize = 10
settingsInfo.Font = Enum.Font.Gotham
settingsInfo.TextWrapped = true
settingsInfo.TextXAlignment =
	Enum.TextXAlignment.Left

settingsInfo.ZIndex = 21
settingsInfo.Parent =
	settingsPanel

--==================================================
-- SPECTATE PANEL
--==================================================

local spectatePanel = Instance.new("Frame")

spectatePanel.Name = "SpectatePanel"

spectatePanel.Size =
	UDim2.fromOffset(300, 285)

spectatePanel.Position =
	UDim2.new(
		0.5,
		-150,
		0.5,
		-142
	)

spectatePanel.BackgroundColor3 =
	Color3.fromRGB(10, 13, 30)

spectatePanel.BackgroundTransparency = 0.03
spectatePanel.BorderSizePixel = 0
spectatePanel.Visible = false
spectatePanel.ZIndex = 30
spectatePanel.Parent = frame

local spectateCorner =
	Instance.new("UICorner")

spectateCorner.CornerRadius =
	UDim.new(0, 14)

spectateCorner.Parent =
	spectatePanel

local spectateStroke =
	Instance.new("UIStroke")

spectateStroke.Color =
	Color3.fromRGB(105, 125, 225)

spectateStroke.Thickness = 1.5
spectateStroke.Transparency = 0.15
spectateStroke.Parent =
	spectatePanel

local spectateTitle =
	Instance.new("TextLabel")

spectateTitle.Size =
	UDim2.new(1, -60, 0, 42)

spectateTitle.Position =
	UDim2.fromOffset(16, 0)

spectateTitle.BackgroundTransparency = 1
spectateTitle.Text = "◉  SPECTATE"

spectateTitle.TextColor3 =
	Color3.fromRGB(235, 240, 255)

spectateTitle.TextSize = 16
spectateTitle.Font =
	Enum.Font.GothamBold

spectateTitle.TextXAlignment =
	Enum.TextXAlignment.Left

spectateTitle.ZIndex = 31
spectateTitle.Parent =
	spectatePanel

local spectateClose =
	Instance.new("TextButton")

spectateClose.Size =
	UDim2.fromOffset(32, 32)

spectateClose.Position =
	UDim2.new(1, -40, 0, 7)

spectateClose.BackgroundColor3 =
	Color3.fromRGB(50, 53, 78)

spectateClose.Text = "×"

spectateClose.TextColor3 =
	Color3.fromRGB(235, 238, 255)

spectateClose.TextSize = 19
spectateClose.Font =
	Enum.Font.GothamBold

spectateClose.BorderSizePixel = 0
spectateClose.ZIndex = 32
spectateClose.Parent =
	spectatePanel

local spectateCloseCorner =
	Instance.new("UICorner")

spectateCloseCorner.CornerRadius =
	UDim.new(0, 8)

spectateCloseCorner.Parent =
	spectateClose

--==================================================
-- SELECTED PLAYER LABEL
--==================================================

local selectedLabel =
	Instance.new("TextLabel")

selectedLabel.Size =
	UDim2.new(1, -36, 0, 24)

selectedLabel.Position =
	UDim2.fromOffset(18, 40)

selectedLabel.BackgroundTransparency = 1

selectedLabel.Text =
	"Selected: None"

selectedLabel.TextColor3 =
	Color3.fromRGB(145, 160, 200)

selectedLabel.TextSize = 10
selectedLabel.Font =
	Enum.Font.GothamMedium

selectedLabel.TextXAlignment =
	Enum.TextXAlignment.Left

selectedLabel.ZIndex = 31
selectedLabel.Parent =
	spectatePanel

--==================================================
-- PLAYER LIST
--==================================================

local playerList =
	Instance.new("ScrollingFrame")

playerList.Size =
	UDim2.new(1, -36, 0, 145)

playerList.Position =
	UDim2.fromOffset(18, 67)

playerList.BackgroundColor3 =
	Color3.fromRGB(16, 20, 42)

playerList.BackgroundTransparency = 0.15
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.ScrollBarImageTransparency = 0.25
playerList.CanvasSize =
	UDim2.new(0, 0, 0, 0)

playerList.AutomaticCanvasSize =
	Enum.AutomaticSize.Y

playerList.ZIndex = 31
playerList.Parent =
	spectatePanel

local playerListCorner =
	Instance.new("UICorner")

playerListCorner.CornerRadius =
	UDim.new(0, 10)

playerListCorner.Parent =
	playerList

local playerListPadding =
	Instance.new("UIPadding")

playerListPadding.PaddingTop =
	UDim.new(0, 6)

playerListPadding.PaddingBottom =
	UDim.new(0, 6)

playerListPadding.PaddingLeft =
	UDim.new(0, 6)

playerListPadding.PaddingRight =
	UDim.new(0, 6)

playerListPadding.Parent =
	playerList

local playerListLayout =
	Instance.new("UIListLayout")

playerListLayout.Padding =
	UDim.new(0, 5)

playerListLayout.SortOrder =
	Enum.SortOrder.Name

playerListLayout.Parent =
	playerList

--==================================================
-- SPECTATE TOGGLE
--==================================================

local spectateToggle =
	Instance.new("TextButton")

spectateToggle.Size =
	UDim2.fromOffset(120, 40)

spectateToggle.Position =
	UDim2.fromOffset(18, 225)

spectateToggle.BackgroundColor3 =
	Color3.fromRGB(55, 57, 72)

spectateToggle.Text = "OFF"

spectateToggle.TextColor3 =
	Color3.fromRGB(195, 200, 215)

spectateToggle.TextSize = 14
spectateToggle.Font =
	Enum.Font.GothamBold

spectateToggle.BorderSizePixel = 0
spectateToggle.ZIndex = 32
spectateToggle.Parent =
	spectatePanel

local spectateToggleCorner =
	Instance.new("UICorner")

spectateToggleCorner.CornerRadius =
	UDim.new(0, 10)

spectateToggleCorner.Parent =
	spectateToggle

--==================================================
-- REFRESH BUTTON
--==================================================

local refreshPlayers =
	Instance.new("TextButton")

refreshPlayers.Size =
	UDim2.fromOffset(120, 40)

refreshPlayers.Position =
	UDim2.new(1, -138, 0, 225)

refreshPlayers.BackgroundColor3 =
	Color3.fromRGB(45, 55, 90)

refreshPlayers.Text = "REFRESH"

refreshPlayers.TextColor3 =
	Color3.fromRGB(220, 230, 255)

refreshPlayers.TextSize = 13
refreshPlayers.Font =
	Enum.Font.GothamBold

refreshPlayers.BorderSizePixel = 0
refreshPlayers.ZIndex = 32
refreshPlayers.Parent =
	spectatePanel

local refreshCorner =
	Instance.new("UICorner")

refreshCorner.CornerRadius =
	UDim.new(0, 10)

refreshCorner.Parent =
	refreshPlayers

--==================================================
-- UPDATE UI
--==================================================

local function updateSpeedToggle()

	if speedEnabled then

		speedToggle.Text = "ON"

		speedToggle.BackgroundColor3 =
			Color3.fromRGB(45, 115, 95)

		speedToggle.TextColor3 =
			Color3.fromRGB(220, 255, 240)

	else

		speedToggle.Text = "OFF"

		speedToggle.BackgroundColor3 =
			Color3.fromRGB(55, 57, 72)

		speedToggle.TextColor3 =
			Color3.fromRGB(195, 200, 215)
	end
end

local function updateJumpToggle()

	if jumpEnabled then

		jumpToggle.Text = "ON"

		jumpToggle.BackgroundColor3 =
			Color3.fromRGB(70, 90, 145)

		jumpToggle.TextColor3 =
			Color3.fromRGB(225, 235, 255)

	else

		jumpToggle.Text = "OFF"

		jumpToggle.BackgroundColor3 =
			Color3.fromRGB(55, 57, 72)

		jumpToggle.TextColor3 =
			Color3.fromRGB(195, 200, 215)
	end
end

local function updateFlyButton()

	if flying then

		flyButton.Text = "ON"

		flyButton.BackgroundColor3 =
			Color3.fromRGB(75, 100, 155)

		flyButton.TextColor3 =
			Color3.fromRGB(225, 240, 255)

	else

		flyButton.Text = "OFF"

		flyButton.BackgroundColor3 =
			Color3.fromRGB(55, 57, 72)

		flyButton.TextColor3 =
			Color3.fromRGB(195, 200, 215)
	end
end

local function updateStatus()

	local speedState =
		speedEnabled and "ON" or "OFF"

	local jumpState =
		jumpEnabled and "ON" or "OFF"

	local flyState =
		flying and "ON" or "OFF"

	status.Text =
		"● SPEED "
		.. speedState
		.. "  "
		.. tostring(currentSpeed)
		.. "   •   JUMP "
		.. jumpState
		.. "  "
		.. tostring(currentJump)
		.. "   •   FLY "
		.. flyState
		.. "  "
		.. tostring(flySpeed)

	if speedEnabled
		or jumpEnabled
		or flying then

		status.TextColor3 =
			Color3.fromRGB(120, 225, 180)

	else

		status.TextColor3 =
			Color3.fromRGB(145, 150, 170)
	end
end

local function updateAnimationToggle()

	if galaxyAnimationEnabled then

		animationToggle.Text = "ON"

		animationToggle.BackgroundColor3 =
			Color3.fromRGB(55, 110, 105)

		animationToggle.TextColor3 =
			Color3.fromRGB(220, 255, 245)

	else

		animationToggle.Text = "OFF"

		animationToggle.BackgroundColor3 =
			Color3.fromRGB(55, 57, 72)

		animationToggle.TextColor3 =
			Color3.fromRGB(195, 200, 215)
	end
end

local function updateSpectateToggle()

	if spectating then

		spectateToggle.Text = "ON"

		spectateToggle.BackgroundColor3 =
			Color3.fromRGB(65, 105, 125)

		spectateToggle.TextColor3 =
			Color3.fromRGB(220, 250, 255)

	else

		spectateToggle.Text = "OFF"

		spectateToggle.BackgroundColor3 =
			Color3.fromRGB(55, 57, 72)

		spectateToggle.TextColor3 =
			Color3.fromRGB(195, 200, 215)
	end

	if selectedPlayer then

		selectedLabel.Text =
			"Selected: "
			.. selectedPlayer.DisplayName
			.. "  @"
			.. selectedPlayer.Name

	else

		selectedLabel.Text =
			"Selected: None"
	end
end

--==================================================
-- CAMERA
--==================================================

local function restoreCamera()

	local camera =
		workspace.CurrentCamera

	if not camera then
		return
	end

	camera.CameraType =
		Enum.CameraType.Custom

	if humanoid
		and humanoid.Parent then

		camera.CameraSubject =
			humanoid
	end
end

local function spectateTarget(target)

	if not target then
		return false
	end

	if target == player then
		return false
	end

	local targetCharacter =
		target.Character

	if not targetCharacter then
		return false
	end

	local targetHumanoid =
		targetCharacter:FindFirstChildOfClass(
			"Humanoid"
		)

	if not targetHumanoid then
		return false
	end

	local camera =
		workspace.CurrentCamera

	if not camera then
		return false
	end

	camera.CameraType =
		Enum.CameraType.Custom

	camera.CameraSubject =
		targetHumanoid

	return true
end

local function stopSpectate()

	spectating = false

	if spectateCharacterConnection then
		spectateCharacterConnection:Disconnect()
		spectateCharacterConnection = nil
	end

	restoreCamera()
	updateSpectateToggle()
end

local function startSpectate()

	if not selectedPlayer then
		return
	end

	if selectedPlayer == player then
		selectedPlayer = nil
		updateSpectateToggle()
		return
	end

	if not spectateTarget(selectedPlayer) then
		spectating = false
		updateSpectateToggle()
		return
	end

	spectating = true

	if spectateCharacterConnection then
		spectateCharacterConnection:Disconnect()
	end

	spectateCharacterConnection =
		selectedPlayer.CharacterAdded:Connect(
			function(newCharacter)

				if not spectating then
					return
				end

				task.wait(0.2)

				local targetHumanoid =
					newCharacter:FindFirstChildOfClass(
						"Humanoid"
					)

				local camera =
					workspace.CurrentCamera

				if targetHumanoid
					and camera
					and spectating then

					camera.CameraType =
						Enum.CameraType.Custom

					camera.CameraSubject =
						targetHumanoid
				end
			end
		)

	updateSpectateToggle()
end

--==================================================
-- PLAYER LIST
--==================================================

local function clearPlayerList()

	for _, child in ipairs(playerList:GetChildren()) do

		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
end

local function createPlayerButton(target)

	local button =
		Instance.new("TextButton")

	button.Size =
		UDim2.new(1, -2, 0, 38)

	button.BackgroundColor3 =
		Color3.fromRGB(25, 30, 58)

	button.BackgroundTransparency = 0.08

	button.BorderSizePixel = 0

	button.Text =
		target.DisplayName
		.. "  @"
		.. target.Name

	button.TextColor3 =
		Color3.fromRGB(220, 225, 245)

	button.TextSize = 12

	button.Font =
		Enum.Font.GothamMedium

	button.TextXAlignment =
		Enum.TextXAlignment.Left

	button.ZIndex = 32
	button.Parent = playerList

	local padding =
		Instance.new("UIPadding")

	padding.PaddingLeft =
		UDim.new(0, 12)

	padding.Parent = button

	local buttonCorner =
		Instance.new("UICorner")

	buttonCorner.CornerRadius =
		UDim.new(0, 8)

	buttonCorner.Parent =
		button

	button.MouseButton1Click:Connect(
		function()

			selectedPlayer = target

			updateSpectateToggle()

			for _, otherButton in ipairs(
				playerList:GetChildren()
			) do

				if otherButton:IsA("TextButton") then

					otherButton.BackgroundColor3 =
						Color3.fromRGB(25, 30, 58)
				end
			end

			button.BackgroundColor3 =
				Color3.fromRGB(55, 75, 125)
		end
	)
end

local function refreshPlayerList()

	clearPlayerList()

	local playerArray =
		Players:GetPlayers()

	table.sort(
		playerArray,
		function(a, b)
			return a.Name:lower()
				< b.Name:lower()
		end
	)

	for _, target in ipairs(playerArray) do

		if target ~= player then
			createPlayerButton(target)
		end
	end

	if #playerArray <= 1 then

		local emptyLabel =
			Instance.new("TextLabel")

		emptyLabel.Size =
			UDim2.new(1, 0, 0, 35)

		emptyLabel.BackgroundTransparency = 1

		emptyLabel.Text =
			"No other players"

		emptyLabel.TextColor3 =
			Color3.fromRGB(135, 145, 175)

		emptyLabel.TextSize = 11
		emptyLabel.Font =
			Enum.Font.GothamMedium

		emptyLabel.ZIndex = 32
		emptyLabel.Parent =
			playerList
	end
end

--==================================================
-- SPEED INPUT
--==================================================

speedBox.FocusLost:Connect(function()

	local value =
		tonumber(speedBox.Text)

	if value then

		currentSpeed =
			math.clamp(value, 0, 500)

		speedBox.Text =
			tostring(currentSpeed)

		if speedEnabled then
			applySpeed()
		end

	else

		speedBox.Text =
			tostring(currentSpeed)
	end

	updateStatus()
end)

--==================================================
-- JUMP INPUT
--==================================================

jumpBox.FocusLost:Connect(function()

	local value =
		tonumber(jumpBox.Text)

	if value then

		currentJump =
			math.clamp(value, 0, 500)

		jumpBox.Text =
			tostring(currentJump)

		if jumpEnabled then
			applyJump()
		end

	else

		jumpBox.Text =
			tostring(currentJump)
	end

	updateStatus()
end)

--==================================================
-- FLY SPEED INPUT
--==================================================

flySpeedBox.FocusLost:Connect(function()

	local value =
		tonumber(flySpeedBox.Text)

	if value then

		flySpeed =
			math.clamp(value, 1, 500)

		flySpeedBox.Text =
			tostring(flySpeed)

	else

		flySpeedBox.Text =
			tostring(flySpeed)
	end

	updateStatus()
end)

--==================================================
-- SPEED TOGGLE
--==================================================

speedToggle.MouseButton1Click:Connect(function()

	speedEnabled =
		not speedEnabled

	if speedEnabled then

		applySpeed()

	else

		if humanoid then
			humanoid.WalkSpeed = 16
		end
	end

	updateSpeedToggle()
	updateStatus()
end)

--==================================================
-- JUMP TOGGLE
--==================================================

jumpToggle.MouseButton1Click:Connect(function()

	jumpEnabled =
		not jumpEnabled

	if jumpEnabled then

		applyJump()

	else

		if humanoid then

			humanoid.UseJumpPower = true
			humanoid.JumpPower = 50

		end
	end

	updateJumpToggle()
	updateStatus()
end)

--==================================================
-- FLY TOGGLE
--==================================================

flyButton.MouseButton1Click:Connect(function()

	flying =
		not flying

	if flying then
		startFly()
	else
		stopFly()
	end

	updateFlyButton()
	updateStatus()
end)

--==================================================
-- GALAXY ANIMATION TOGGLE
--==================================================

animationToggle.MouseButton1Click:Connect(function()

	galaxyAnimationEnabled =
		not galaxyAnimationEnabled

	updateAnimationToggle()
end)

--==================================================
-- SPECTATE BUTTON
--==================================================

local function openSpectate()

	spectateOpen = true

	spectatePanel.Visible = true

	spectatePanel.Size =
		UDim2.fromOffset(260, 245)

	spectatePanel.Position =
		UDim2.new(
			0.5,
			-130,
			0.5,
			-122
		)

	refreshPlayerList()

	TweenService:Create(
		spectatePanel,

		TweenInfo.new(
			0.25,
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		),

		{
			Size =
				UDim2.fromOffset(300, 285),

			Position =
				UDim2.new(
					0.5,
					-150,
					0.5,
					-142
				)
		}
	):Play()
end

local function closeSpectate()

	spectateOpen = false

	local tween =
		TweenService:Create(
			spectatePanel,

			TweenInfo.new(
				0.18,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In
			),

			{
				Size =
					UDim2.fromOffset(260, 245),

				Position =
					UDim2.new(
						0.5,
						-130,
						0.5,
						-122
					)
			}
		)

	tween:Play()

	tween.Completed:Connect(function()

		if not spectateOpen then
			spectatePanel.Visible = false
		end
	end)
end

spectateButton.MouseButton1Click:Connect(function()

	if settingsOpen then
		closeSettings()
	end

	if spectateOpen then
		closeSpectate()
	else
		openSpectate()
	end
end)

spectateClose.MouseButton1Click:Connect(function()
	closeSpectate()
end)

spectateToggle.MouseButton1Click:Connect(function()

	if spectating then

		stopSpectate()

	else

		startSpectate()
	end
end)

refreshPlayers.MouseButton1Click:Connect(function()
	refreshPlayerList()
end)

--==================================================
-- PLAYER JOIN / LEAVE
--==================================================

Players.PlayerAdded:Connect(function()
	if spectateOpen then
		refreshPlayerList()
	end
end)

Players.PlayerRemoving:Connect(function(leavingPlayer)

	if selectedPlayer == leavingPlayer then

		selectedPlayer = nil

		if spectating then
			stopSpectate()
		else
			updateSpectateToggle()
		end
	end

	if spectateOpen then
		task.defer(refreshPlayerList)
	end
end)

--==================================================
-- FLY MOVEMENT
--==================================================

RunService.RenderStepped:Connect(function()

	if closed or not flying then
		return
	end

	if not root
		or not humanoid
		or not bodyVelocity
		or not bodyGyro then

		return
	end

	local camera =
		workspace.CurrentCamera

	if not camera then
		return
	end

	local move =
		humanoid.MoveDirection

	local direction =
		Vector3.zero

	if move.Magnitude > 0.001 then

		local cameraLook =
			camera.CFrame.LookVector

		local cameraRight =
			camera.CFrame.RightVector

		direction =
			cameraLook
			* move:Dot(cameraLook)
			+ cameraRight
			* move:Dot(cameraRight)

		if direction.Magnitude > 0.001 then

			direction =
				direction.Unit
		end
	end

	bodyVelocity.Velocity =
		direction * flySpeed

	bodyGyro.CFrame =
		CFrame.lookAt(
			root.Position,
			root.Position +
				camera.CFrame.LookVector
		)
end)

--==================================================
-- GALAXY ANIMATION
--==================================================

local animationTime = 0

local animationConnection

animationConnection =
	RunService.RenderStepped:Connect(
		function(deltaTime)

			if closed then
				return
			end

			if not galaxyAnimationEnabled then
				return
			end

			animationTime += deltaTime

			-- Gradient

			galaxyGradient.Rotation =
				(animationTime * 3) % 360

			-- Nebula

			for _, data in ipairs(
				nebulaObjects
			) do

				data.rotation +=
					data.speed
					* deltaTime
					* 12

				data.object.Rotation =
					data.rotation
			end

			-- Stars

			for _, starData in ipairs(stars) do

				local star =
					starData.object

				local driftX =
					math.sin(
						animationTime
						* starData.speed
						* 100
						+ starData.phase
					) * 0.003

				local driftY =
					math.cos(
						animationTime
						* starData.speed
						* 80
						+ starData.phase
					) * 0.003

				star.Position =
					UDim2.new(
						starData.baseX
							+ driftX,
						0,

						starData.baseY
							+ driftY,
						0
					)

				local twinkle =
					(
						math.sin(
							animationTime
							* starData.twinkle
							+ starData.phase
						) + 1
					) * 0.5

				star.BackgroundTransparency =
					math.clamp(
						0.35
						+ twinkle * 0.45,
						0.25,
						0.9
					)
			end

			-- Spiral galaxies

			for _, galaxyData in ipairs(
				galaxies
			) do

				galaxyData.rotation +=
					galaxyData.speed
					* deltaTime

				for _, starData in ipairs(
					galaxyData.stars
				) do

					starData.angle +=
						starData.orbitSpeed
						* deltaTime

					local x =
						0.5
						+ math.cos(
							starData.angle
						)
						* starData.radius
						/ galaxyData.container.AbsoluteSize.X

					local y =
						0.5
						+ math.sin(
							starData.angle
						)
						* starData.radius
						/ galaxyData.container.AbsoluteSize.Y
						* starData.verticalScale

					starData.object.Position =
						UDim2.fromScale(x, y)
				end

				galaxyData.core.Rotation =
					math.sin(
						animationTime * 0.5
					) * 3
			end

			-- Shooting stars

			for _, meteorData in ipairs(
				shootingStars
			) do

				meteorData.timer -=
					deltaTime

				if meteorData.timer <= 0 then

					meteorData.timer =
						math.random(4, 10)

					meteorData.progress = 0

					meteorData.object.Position =
						UDim2.new(
							math.random(-10, 40) / 100,
							0,

							math.random(0, 50) / 100,
							0
						)
				end

				if meteorData.progress < 1 then

					meteorData.progress +=
						deltaTime
						* meteorData.speed

					local p =
						meteorData.progress

					local startX =
						meteorData.object.Position.X.Scale

					local startY =
						meteorData.object.Position.Y.Scale

					meteorData.object.Position =
						UDim2.new(
							startX + p * 0.9,
							0,

							startY + p * 0.45,
							0
						)

					meteorData.object.BackgroundTransparency =
						1
						- math.sin(
							p * math.pi
						) * 0.75
				end
			end
		end
	)

--==================================================
-- RESPAWN
--==================================================

player.CharacterAdded:Connect(
	function(newCharacter)

		character =
			newCharacter

		humanoid =
			newCharacter:WaitForChild(
				"Humanoid"
			)

		root =
			newCharacter:WaitForChild(
				"HumanoidRootPart"
			)

		task.wait(0.15)

		humanoid.UseJumpPower = true

		if speedEnabled then
			humanoid.WalkSpeed =
				currentSpeed
		else
			humanoid.WalkSpeed = 16
		end

		if jumpEnabled then
			humanoid.JumpPower =
				currentJump
		else
			humanoid.JumpPower = 50
		end

		if flying then

			task.wait(0.15)

			startFly()
		end

		if not spectating then
			restoreCamera()
		end
	end
)

--==================================================
-- SETTINGS OPEN
--==================================================

local function openSettings()

	settingsOpen = true

	if spectateOpen then
		closeSpectate()
	end

	settingsPanel.Visible = true

	settingsPanel.Size =
		UDim2.fromOffset(260, 190)

	settingsPanel.Position =
		UDim2.new(
			0.5,
			-130,
			0.5,
			-95
		)

	TweenService:Create(
		settingsPanel,

		TweenInfo.new(
			0.25,
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		),

		{
			Size =
				UDim2.fromOffset(
					300,
					230
				),

			Position =
				UDim2.new(
					0.5,
					-150,
					0.5,
					-115
				)
		}
	):Play()
end

local function closeSettings()

	settingsOpen = false

	local tween =
		TweenService:Create(
			settingsPanel,

			TweenInfo.new(
				0.18,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In
			),

			{
				Size =
					UDim2.fromOffset(
						260,
						190
					),

				Position =
					UDim2.new(
						0.5,
						-130,
						0.5,
						-95
					)
			}
		)

	tween:Play()

	tween.Completed:Connect(function()

		if not settingsOpen then
			settingsPanel.Visible = false
		end
	end)
end

settingsButton.MouseButton1Click:Connect(function()

	if settingsOpen then
		closeSettings()
	else
		openSettings()
	end
end)

settingsClose.MouseButton1Click:Connect(function()
	closeSettings()
end)

--==================================================
-- MINIMIZE
--==================================================

local normalSize =
	UDim2.fromOffset(340, 345)

local minimizedSize =
	UDim2.fromOffset(340, 50)

minimize.MouseButton1Click:Connect(function()

	if settingsOpen then
		closeSettings()
	end

	if spectateOpen then
		closeSpectate()
	end

	minimized =
		not minimized

	if minimized then

		minimize.Text = "+"

		TweenService:Create(
			frame,

			TweenInfo.new(
				0.35,
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			),

			{
				Size =
					minimizedSize
			}
		):Play()

	else

		minimize.Text = "−"

		TweenService:Create(
			frame,

			TweenInfo.new(
				0.4,
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			),

			{
				Size =
					normalSize
			}
		):Play()
	end
end)

--==================================================
-- CLOSE
--==================================================

close.MouseButton1Click:Connect(function()

	if closed then
		return
	end

	closed = true

	speedEnabled = false
	jumpEnabled = false
	flying = false

	if spectating then
		stopSpectate()
	end

	stopFly()

	if humanoid then

		humanoid.WalkSpeed = 16

		humanoid.UseJumpPower = true

		humanoid.JumpPower = 50
	end

	local closeTween =
		TweenService:Create(
			frame,

			TweenInfo.new(
				0.4,
				Enum.EasingStyle.Back,
				Enum.EasingDirection.In
			),

			{
				Size =
					UDim2.fromOffset(
						20,
						20
					),

				Position =
					UDim2.new(
						0.5,
						-10,
						0.5,
						-10
					),

				BackgroundTransparency = 1
			}
		)

	closeTween:Play()

	TweenService:Create(
		stroke,

		TweenInfo.new(0.25),

		{
			Transparency = 1
		}
	):Play()

	closeTween.Completed:Connect(function()

		if animationConnection then
			animationConnection:Disconnect()
		end

		gui:Destroy()
	end)
end)

--==================================================
-- DRAG
--==================================================

local dragging = false
local dragStart
local startPosition

topBar.InputBegan:Connect(function(input)

	if input.UserInputType ==
		Enum.UserInputType.MouseButton1
		or input.UserInputType ==
		Enum.UserInputType.Touch then

		dragging = true

		dragStart =
			input.Position

		startPosition =
			frame.Position

		input.Changed:Connect(function()

			if input.UserInputState ==
				Enum.UserInputState.End then

				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)

	if not dragging then
		return
	end

	if input.UserInputType ==
		Enum.UserInputType.MouseMovement
		or input.UserInputType ==
		Enum.UserInputType.Touch then

		local delta =
			input.Position -
			dragStart

		frame.Position =
			UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset
					+ delta.X,

				startPosition.Y.Scale,
				startPosition.Y.Offset
					+ delta.Y
			)
	end
end)

--==================================================
-- STARTUP ANIMATION
--==================================================

frame.Size =
	UDim2.fromOffset(20, 20)

frame.Position =
	UDim2.new(
		0.5,
		-10,
		0.5,
		-10
	)

frame.BackgroundTransparency = 1

stroke.Transparency = 1

topBar.BackgroundTransparency = 1
title.TextTransparency = 1
creator.TextTransparency = 1

TweenService:Create(
	frame,

	TweenInfo.new(
		0.65,
		Enum.EasingStyle.Quint,
		Enum.EasingDirection.Out
	),

	{
		Size = normalSize,

		Position =
			UDim2.new(
				0.5,
				-170,
				0.5,
				-172
			),

		BackgroundTransparency = 0
	}
):Play()

TweenService:Create(
	stroke,

	TweenInfo.new(0.5),

	{
		Transparency = 0.15
	}
):Play()

task.delay(0.15, function()

	TweenService:Create(
		topBar,

		TweenInfo.new(0.45),

		{
			BackgroundTransparency = 0.12
		}
	):Play()

	TweenService:Create(
		title,

		TweenInfo.new(0.45),

		{
			TextTransparency = 0
		}
	):Play()

	TweenService:Create(
		creator,

		TweenInfo.new(0.5),

		{
			TextTransparency = 0
		}
	):Play()
end)

--==================================================
-- INITIALIZE
--==================================================

updateSpeedToggle()
updateJumpToggle()
updateFlyButton()
updateAnimationToggle()
updateSpectateToggle()
updateStatus()

applySpeed()
applyJump()
