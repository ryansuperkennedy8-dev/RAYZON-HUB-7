-- RYZON HUB
-- By 🇧🇷Ryan
-- Rayfield | Mobile + PC

---------------------------------------------------
-- SERVICES
---------------------------------------------------
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

---------------------------------------------------
-- RAYFIELD
---------------------------------------------------
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "RYZON HUB",
	LoadingTitle = "RYZON HUB",
	LoadingSubtitle = "By 🇧🇷Ryan",
	ConfigurationSaving = { Enabled = false }
})

---------------------------------------------------
-- VARIÁVEIS
---------------------------------------------------
local Aimbot = false
local TeamCheck = false
local KillCheck = false
local WallCheck = false

local ESPWhite = false
local SpeedHack = false
local Noclip = false
local InfinityJump = false
local Fly = false

local FlyBV, FlyBG
local LockedTarget = nil
local FOVSize = 150
local AimPart = "Head"

---------------------------------------------------
-- FOV RGB
---------------------------------------------------
local FOVGui = Instance.new("ScreenGui", game.CoreGui)
local FOVCircle = Instance.new("Frame", FOVGui)
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.fromScale(0.5, 0.5)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false

local Stroke = Instance.new("UIStroke", FOVCircle)
Stroke.Thickness = 2
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1,0)

---------------------------------------------------
-- FUNÇÕES
---------------------------------------------------
local function IsAlive(plr)
	return plr and plr.Character
	and plr.Character:FindFirstChild("Humanoid")
	and plr.Character.Humanoid.Health > 0
end

local function GetAimPart(char)
	if AimPart == "Head" then
		return char:FindFirstChild("Head")
	elseif AimPart == "Torso" then
		return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	elseif AimPart == "Legs" then
		return char:FindFirstChild("LeftLeg") or char:FindFirstChild("RightLeg")
	end
end

local function CanSeeTarget(part)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Blacklist
	params.FilterDescendantsInstances = {LocalPlayer.Character}

	local ray = workspace:Raycast(
		Camera.CFrame.Position,
		part.Position - Camera.CFrame.Position,
		params
	)

	if not ray then return true end
	return ray.Instance:IsDescendantOf(part.Parent)
end

local function GetTarget()
	local center = Camera.ViewportSize / 2
	local list = {}

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			if TeamCheck and plr.Team == LocalPlayer.Team then continue end
			if KillCheck and not IsAlive(plr) then continue end

			local char = plr.Character
			local part = char and GetAimPart(char)
			if part then
				if WallCheck and not CanSeeTarget(part) then continue end

				local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local dist = (Vector2.new(pos.X,pos.Y) - center).Magnitude
					if dist <= FOVSize then
						table.insert(list, part)
					end
				end
			end
		end
	end

	if #list > 0 then
		return list[math.random(#list)]
	end
end

---------------------------------------------------
-- TABS
---------------------------------------------------
local HacksTab = Window:CreateTab("Hacks", 4483362458)
local AjustesTab = Window:CreateTab("Ajustes", 4483362458)
local CorpoTab = Window:CreateTab("CORPO", 4483362458)
local ExtraTab = Window:CreateTab("ADCIONAIS", 4483362458)

---------------------------------------------------
-- HACKS
---------------------------------------------------
HacksTab:CreateToggle({
	Name="Aimbot",
	Callback=function(v) Aimbot=v LockedTarget=nil end
})

HacksTab:CreateSlider({
	Name="FOV RGB",
	Range={0,300},
	Increment=5,
	CurrentValue=150,
	Callback=function(v)
		FOVSize=v
		FOVCircle.Size = UDim2.fromOffset(v*2,v*2)
	end
})

HacksTab:CreateToggle({
	Name="ESP Branco",
	Callback=function(v) ESPWhite=v end
})

---------------------------------------------------
-- AJUSTES
---------------------------------------------------
AjustesTab:CreateToggle({Name="Team Check", Callback=function(v) TeamCheck=v end})
AjustesTab:CreateToggle({Name="Kill Check", Callback=function(v) KillCheck=v end})
AjustesTab:CreateToggle({
	Name="Wall Check",
	Callback=function(v) WallCheck=v LockedTarget=nil end
})

---------------------------------------------------
-- CORPO (SELEÇÃO ÚNICA)
---------------------------------------------------
CorpoTab:CreateDropdown({
	Name = "Mira do Aimbot",
	Options = {"Cabeça","Tronco","Pernas"},
	CurrentOption = "Cabeça",
	Callback = function(opt)
		if opt=="Cabeça" then AimPart="Head"
		elseif opt=="Tronco" then AimPart="Torso"
		elseif opt=="Pernas" then AimPart="Legs" end
		LockedTarget=nil
	end
})

---------------------------------------------------
-- ADCIONAIS
---------------------------------------------------
ExtraTab:CreateToggle({Name="Speed Hack", Callback=function(v) SpeedHack=v end})
ExtraTab:CreateToggle({Name="Noclip", Callback=function(v) Noclip=v end})
ExtraTab:CreateToggle({Name="Infinity Jump", Callback=function(v) InfinityJump=v end})
ExtraTab:CreateToggle({
	Name="Fly",
	Callback=function(v)
		Fly=v
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		if v then
			FlyBV = Instance.new("BodyVelocity", hrp)
			FlyBV.MaxForce = Vector3.new(1e5,1e5,1e5)
			FlyBG = Instance.new("BodyGyro", hrp)
			FlyBG.MaxTorque = Vector3.new(1e5,1e5,1e5)
		else
			if FlyBV then FlyBV:Destroy() end
			if FlyBG then FlyBG:Destroy() end
		end
	end
})

---------------------------------------------------
-- LOOP
---------------------------------------------------
UIS.JumpRequest:Connect(function()
	if InfinityJump and LocalPlayer.Character then
		local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

RunService.RenderStepped:Connect(function()
	FOVCircle.Visible = Aimbot and FOVSize>0
	Stroke.Color = Color3.fromHSV((tick()%5)/5,1,1)

	-- AIMBOT
	if Aimbot then
		if LockedTarget then
			local hum = LockedTarget.Parent:FindFirstChild("Humanoid")
			if not hum or hum.Health<=0 then LockedTarget=nil end
		end
		if not LockedTarget then LockedTarget=GetTarget() end
		if LockedTarget then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, LockedTarget.Position)
		end
	end

	-- ESP
	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer and plr.Character then
			local esp = plr.Character:FindFirstChild("WhiteESP")
			if ESPWhite then
				if not esp then
					esp = Instance.new("Highlight")
					esp.Name="WhiteESP"
					esp.FillColor=Color3.new(1,1,1)
					esp.OutlineColor=Color3.new(1,1,1)
					esp.Parent=plr.Character
				end
			elseif esp then esp:Destroy() end
		end
	end

	-- SPEED
	if LocalPlayer.Character then
		local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
		if hum then hum.WalkSpeed = SpeedHack and 25 or 16 end
	end

	-- NOCLIP
	if Noclip and LocalPlayer.Character then
		for _,p in ipairs(LocalPlayer.Character:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide=false end
		end
	end

	-- FLY
	if Fly and FlyBV and FlyBG then
		FlyBG.CFrame = Camera.CFrame
		FlyBV.Velocity = Camera.CFrame.LookVector * 60
	end
end)
