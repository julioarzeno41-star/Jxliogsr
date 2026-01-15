--------------------------------------------------
-- Brainrot Raw Hub (No Libraries)
-- Includes: Loader-ready structure, No-Lag toggle,
-- Desync (minimal lag-back), Laser Cape auto track/shoot
--------------------------------------------------

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

--------------------------------------------------
-- CHARACTER HANDLER
--------------------------------------------------
local Character, HRP

local function SetupCharacter(char)
	Character = char
	HRP = char:WaitForChild("HumanoidRootPart", 5)
end

if LP.Character then
	SetupCharacter(LP.Character)
end
LP.CharacterAdded:Connect(SetupCharacter)

--------------------------------------------------
-- STATES
--------------------------------------------------
local NoLagEnabled = false
local DesyncEnabled = false
local LaserEnabled = false

--------------------------------------------------
-- GUI
--------------------------------------------------
local Gui = Instance.new("ScreenGui")
Gui.Name = "BrainrotRawHub"
Gui.ResetOnSpawn = false
Gui.Parent = LP:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame", Gui)
Frame.Size = UDim2.fromScale(0.32, 0.42)
Frame.Position = UDim2.fromScale(0.34, 0.28)
Frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.fromScale(1, 0.15)
Title.BackgroundTransparency = 1
Title.Text = "Steal a Brainrot | Raw Hub"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.SourceSansBold
Title.TextScaled = true

local function Button(text, y)
	local b = Instance.new("TextButton", Frame)
	b.Size = UDim2.fromScale(0.9, 0.12)
	b.Position = UDim2.fromScale(0.05, y)
	b.Text = text
	b.BackgroundColor3 = Color3.fromRGB(45,45,45)
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.SourceSans
	b.TextScaled = true
	return b
end

local NoLagBtn  = Button("No-Lag Ability: OFF", 0.18)
local DesyncBtn = Button("Desync: OFF", 0.34)
local LaserBtn  = Button("Laser Cape: OFF", 0.50)

--------------------------------------------------
-- NO-LAG ABILITY (CLIENT SAFE)
--------------------------------------------------
NoLagBtn.MouseButton1Click:Connect(function()
	NoLagEnabled = not NoLagEnabled
	NoLagBtn.Text = "No-Lag Ability: " .. (NoLagEnabled and "ON" or "OFF")
	-- Client-only toggle placeholder (safe)
	RunService:Set3dRenderingEnabled(true)
end)

--------------------------------------------------
-- DESYNC (MINIMAL LAG BACK)
--------------------------------------------------
local DesyncConn

DesyncBtn.MouseButton1Click:Connect(function()
	DesyncEnabled = not DesyncEnabled
	DesyncBtn.Text = "Desync: " .. (DesyncEnabled and "ON" or "OFF")

	if DesyncEnabled then
		DesyncConn = RunService.Heartbeat:Connect(function()
			if not HRP then return end
			local original = HRP.CFrame
			local offset = Vector3.new(
				math.random(-1,1) * 0.05,
				0,
				math.random(-1,1) * 0.05
			)
			HRP.CFrame = original * CFrame.new(offset)
			RunService.RenderStepped:Wait()
			HRP.CFrame = original
		end)
	else
		if DesyncConn then
			DesyncConn:Disconnect()
			DesyncConn = nil
		end
	end
end)

--------------------------------------------------
-- LASER CAPE AUTO TRACK / SHOOT
--------------------------------------------------
local LaserConn

local function GetClosestPlayer()
	local closest, dist = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			local d = (plr.Character.HumanoidRootPart.Position - HRP.Position).Magnitude
			if d < dist then
				dist = d
				closest = plr
			end
		end
	end
	return closest
end

LaserBtn.MouseButton1Click:Connect(function()
	LaserEnabled = not LaserEnabled
	LaserBtn.Text = "Laser Cape: " .. (LaserEnabled and "ON" or "OFF")

	if LaserEnabled then
		LaserConn = RunService.RenderStepped:Connect(function()
			if not HRP or not Character then return end
			local tool = Character:FindFirstChildOfClass("Tool")
			if not tool then return end

			local target = GetClosestPlayer()
			if not target then return end

			local thrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
			if not thrp then return end

			Mouse.TargetFilter = Character
			Mouse.Hit = CFrame.new(thrp.Position)
			pcall(function()
				tool:Activate()
			end)
		end)
	else
		if LaserConn then
			LaserConn:Disconnect()
			LaserConn = nil
		end
	end
end)

--------------------------------------------------
-- KEYBIND TO TOGGLE HUB
--------------------------------------------------
UIS.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		Frame.Visible = not Frame.Visible
	end
end)
