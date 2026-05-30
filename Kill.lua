local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local targetName = "reflexincs"

local isTeleporting = false
local isOptimized = false
local isRenderDisabled = false

local originalMaterials = {}
local originalLighting = {
	GlobalShadows = Lighting.GlobalShadows,
	OutdoorAmbient = Lighting.OutdoorAmbient
}

local stringLower = string.lower
local tableClear = table.clear

local function findTargetPlayer()
	local playersArray = Players:GetPlayers()
	for i = 1, #playersArray do
		local p = playersArray[i]
		if stringLower(p.Name) == targetName or stringLower(p.DisplayName) == targetName then
			return p
		end
	end
	return nil
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TeleportGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = localPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 220, 0, 140)
mainFrame.Position = UDim2.new(0.05, 0, 0.1, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = mainFrame

local function createButton(name, text, yPos, defaultColor)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(0, 200, 0, 32)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = defaultColor
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 14
	btn.Parent = mainFrame
	
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn
	return btn
end

local tpButton = createButton("TPButton", "TP to Reflexincs: OFF", 10, Color3.fromRGB(180, 50, 50))
local optButton = createButton("OptButton", "Optimize Game: OFF", 52, Color3.fromRGB(180, 50, 50))
local renderButton = createButton("RenderButton", "3D Rendering: ENABLED", 94, Color3.fromRGB(50, 150, 50))

RunService.Heartbeat:Connect(function()
	if not isTeleporting then return end
	
	local targetPlayer = findTargetPlayer()
	if not targetPlayer then 
		tpButton.Text = "Target Not Found!"
		return 
	end
	
	local targetChar = targetPlayer.Character
	if not targetChar then return end
	
	if not targetChar:FindFirstChild("HumanoidRootPart") then
		localPlayer:RequestStreamAroundAsync(targetChar:GetPivot().Position)
		return 
	end
	
	local myChar = localPlayer.Character
	if myChar and myChar:FindFirstChild("HumanoidRootPart") then
		tpButton.Text = "TPing to " .. targetPlayer.Name .. "..."
		myChar:PivotTo(targetChar:GetPivot() * CFrame.new(0, 2, 0))
	end
end)

tpButton.MouseButton1Click:Connect(function()
	isTeleporting = not isTeleporting
	if isTeleporting then
		tpButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
	else
		tpButton.Text = "TP to Reflexincs: OFF"
		tpButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
	end
end)

optButton.MouseButton1Click:Connect(function()
	isOptimized = not isOptimized
	local descendants = Workspace:GetDescendants()
	
	if isOptimized then
		optButton.Text = "Optimize Game: ON"
		optButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
		Lighting.GlobalShadows = false
		Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
		
		for i = 1, #descendants do
			local obj = descendants[i]
			if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
				obj.Enabled = false
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = 1
			elseif obj:IsA("BasePart") and not obj:IsA("MeshPart") then
				originalMaterials[obj] = obj.Material
				obj.Material = Enum.Material.SmoothPlastic
			end
		end
		
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
		end
	else
		optButton.Text = "Optimize Game: OFF"
		optButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
		Lighting.GlobalShadows = originalLighting.GlobalShadows
		Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
		
		for i = 1, #descendants do
			local obj = descendants[i]
			if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
				obj.Enabled = true
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = 0
			elseif obj:IsA("BasePart") and originalMaterials[obj] then
				obj.Material = originalMaterials[obj]
			end
		end
		tableClear(originalMaterials)
	end
end)

renderButton.MouseButton1Click:Connect(function()
	isRenderDisabled = not isRenderDisabled
	if isRenderDisabled then
		renderButton.Text = "3D Rendering: DISABLED"
		renderButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
		RunService:Set3dRenderingEnabled(false)
	else
		renderButton.Text = "3D Rendering: ENABLED"
		renderButton.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
		RunService:Set3dRenderingEnabled(true)
	end
end)
