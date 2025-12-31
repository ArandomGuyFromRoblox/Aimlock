-- AIMLOCK BUTTON (Black + White + Minimal Brightness)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

local aimlockOn = false
local rightHeld = false
local dragging = false
local AIM_PARTS = {"UpperTorso","Torso"}
local MAX_DISTANCE = 350
local SMOOTHNESS = 0.25

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AimlockGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.new(0,250,0,80)
button.Position = UDim2.new(0.5,-125,0.4,0)
button.BackgroundColor3 = Color3.fromRGB(20,20,20) -- blackish background
button.TextColor3 = Color3.fromRGB(255,255,255) -- white text
button.Text = "AIMLOCK : OFF"
button.Font = Enum.Font.GothamBlack
button.TextSize = 24
button.AutoButtonColor = false
button.Parent = gui

local corner = Instance.new("UICorner", button)
corner.CornerRadius = UDim.new(0,20)
local stroke = Instance.new("UIStroke", button)
stroke.Color = Color3.fromRGB(255,255,255)
stroke.Thickness = 3

-- Drag logic
local dragStart, startPos
local dragThreshold = 6

button.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
		dragStart = input.Position
		startPos = button.Position
	end
end)

UIS.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement and dragStart then
		if (input.Position - dragStart).Magnitude > dragThreshold then
			dragging = true
		end
		if dragging then
			local delta = input.Position - dragStart
			button.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end
end)

button.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not dragging then
			aimlockOn = not aimlockOn
			button.Text = aimlockOn and "AIMLOCK : ON" or "AIMLOCK : OFF"
			button.BackgroundColor3 = aimlockOn and Color3.fromRGB(0,80,0) or Color3.fromRGB(80,0,0) -- dark green / dark red
		end
		dragStart = nil
	end
end)

-- Right mouse hold
UIS.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		rightHeld = true
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		rightHeld = false
	end
end)

-- Closest target
local function getClosestTarget()
	local closestPart
	local shortest = MAX_DISTANCE

	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			for _, partName in ipairs(AIM_PARTS) do
				local part = plr.Character:FindFirstChild(partName)
				if part then
					local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
					if onScreen then
						local dist = (Vector2.new(screenPos.X,screenPos.Y)-Vector2.new(mouse.X,mouse.Y)).Magnitude
						if dist < shortest then
							shortest = dist
							closestPart = part
						end
					end
				end
			end
		end
	end
	return closestPart
end

-- Aimlock loop
RunService.RenderStepped:Connect(function()
	if aimlockOn and rightHeld then
		local target = getClosestTarget()
		if target then
			local camPos = camera.CFrame.Position
			local goal = CFrame.new(camPos,target.Position)
			camera.CFrame = camera.CFrame:Lerp(goal,SMOOTHNESS)
		end
	end
end)
