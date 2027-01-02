if _G.ToolVoidLoaded then
	print("[ToolKit] Already loaded.")
	return
end
_G.ToolVoidLoaded = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local lp = Players.LocalPlayer

local VERSION = "v5.1.0"
local LOGO_IMAGE = "rbxassetid://109455364682204"
local AUTHOR = "R_scripters"
local TESTERS = { "@rbx_le_go89", "@aa_4444", "@flute_player" }
local IS_OWNER = (lp.Name == "R_Scripters" or lp.DisplayName == "R_Scripters")

local EXTREME_VOID_CFRAME = CFrame.new(9e9, 9999999, 9e9)
local OrgDestroyHeight = workspace.FallenPartsDestroyHeight or -500

local currentMode = "BRING"
local isProcessing = false
local originalPos = nil

local _G_fireworkPhase = 0
local _G_fireworkTime = 0
local _G_meteorPhase = 0
local _G_meteorTime = 0
local _G_nukePhase = 0
local _G_nukeTime = 0

local PAGES = {
	[1] = {
		bring = "BRING", extreme = "EXTREME", void = "VOID", spin = "SPIN",
		firework = "FIREWORK", eject = "EJECT", magnet = "MAGNET", helicopter = "HELICOPTER",
		earthquake = "EARTHQUAKE", flip = "FLIP", orbit = "ORBIT", launch = "LAUNCH",
		panic = "PANIC", dance = "DANCE", drown = "DROWN", updraft = "UPDRAFT",
		downburst = "DOWNBURST", tornado = "TORNADO", blender = "BLENDER",
		slingshot = "SLINGSHOT", trampoline = "TRAMPOLINE", test = "TEST",
		kill = "KILL"
	},
	[2] = {
		push = "PUSH", pull = "PULL", throw = "THROW", slam = "SLAM",
		fling = "FLING", meteor = "METEOR", shrink = "SHRINK", spiral = "SPIRAL"
	},
	[3] = {
		blackhole = "BLACKHOLE", nuke = "NUKE", timefreeze = "TIMEFREEZE",
		massvoid = "MASSVOID", vortex = "VORTEX", singularity = "SINGULARITY",
		disco = "DISCO", hyperspin = "HYPERSPIN"
	},
	[4] = {
		purge = "PURGE", ruin = "RUIN", obliterate = "OBLITERATE",
		decimate = "DECIMATE", shatter = "SHATTER", eradicate = "ERADICATE"
	}
}

local function FireServerCmd(...)
	return ReplicatedStorage:WaitForChild("01_server"):FireServer(...)
end
local function ForceServerReset() FireServerCmd("cmd", "-re") end
local function FastRespawn() FireServerCmd("cmd", "-rs") end
local function RemoveHats() FireServerCmd("cmd", "-ch") end

local function GetPlr(name)
	if not name or name == "" then return end
	name = name:lower():gsub("([%.%+%-%*%?%[%]%^%$%(%)%%])", "%%%1")
	for _, a in Players:GetPlayers() do
		if a ~= lp then
			local char = a.Character
			if char then
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then
					local n, d = a.Name:lower(), a.DisplayName:lower()
					if n:find("^" .. name) or d:find("^" .. name) then
						return a
					end
				end
			end
		end
	end
end

local function WaitForCharacter(p, timeout)
	local character = p.Character
	local added = false
	local connection
	connection = p.CharacterAdded:Connect(function(char)
		character = char
		added = true
	end)
	local start = os.clock()
	while not added and os.clock() - start < (timeout or 1) do
		task.wait()
	end
	connection:Disconnect()
	return character
end

local function Kill(name)
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")
	local Tool
	local Target
	local Tchar
	local Thrp
	local Thum

	for _, v in pairs(Players:GetPlayers()) do
		if v ~= lp and (v.Name:lower():find(name:lower()) or v.DisplayName:lower():find(name:lower())) then
			Target = v
			Tchar = v.Character
			Thrp = Tchar and Tchar:FindFirstChild("HumanoidRootPart")
			Thum = Tchar and Tchar:FindFirstChildWhichIsA("Humanoid")
			if Thrp and Thum and Thum.Health > 0 and (Tchar:FindFirstChild("RightHand") or Tchar:FindFirstChild("Right Arm")) then
				break
			end
		end
	end

	if not Thrp or not Thum or Thum.Health <= 0 or not (Tchar:FindFirstChild("RightHand") or Tchar:FindFirstChild("Right Arm")) then return end
	if not hrp or not hum or hum.Health <= 0 or not (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")) then return end

	local IsEquip = false
	for _, v in pairs(char:GetChildren()) do
		if v:IsA("Tool") then
			v.Parent = lp.Backpack
			IsEquip = true
		end
	end
	if IsEquip then task.wait(0.2) end

	for _, v in pairs(lp.Backpack:GetChildren()) do
		if v:IsA("Tool") and v:FindFirstChild("Handle") then
			Tool = v
			break
		end
	end
	if not Tool then return end
	local Handle = Tool:FindFirstChild("Handle")

	local SavedCFrame = {
		CFrame = hrp.CFrame,
		AssemblyAngularVelocity = hrp.AssemblyAngularVelocity,
		AssemblyLinearVelocity = hrp.AssemblyLinearVelocity
	}
	local originalDestroyHeight = workspace.FallenPartsDestroyHeight

	local humClone = hum:Clone()
	humClone.Parent = char
	hum:Destroy()
	task.wait(0.1)
	Tool.Parent = char

	repeat
		if Handle then
			firetouchinterest(Handle, Thrp, 0)
			task.wait()
			firetouchinterest(Handle, Thrp, 1)
			Thum:ChangeState(Enum.HumanoidStateType.Dead)
			sethiddenproperty(lp, "SimulationRadius", math.huge)
		end
	until Tool.Parent == Thrp.Parent and lp.Character == char or not Handle

	task.wait(0.2)
	game.ReplicatedStorage["01_server"]:FireServer("cmd", "-re")
	Thum:ChangeState(Enum.HumanoidStateType.Dead)

	WaitForCharacter(lp, 1.5)
	local hrp2 = lp.Character and lp.Character:WaitForChild("HumanoidRootPart", 1.5)
	if hrp2 then
		hrp2.CFrame = SavedCFrame.CFrame
		hrp2.AssemblyAngularVelocity = SavedCFrame.AssemblyAngularVelocity
		hrp2.AssemblyLinearVelocity = SavedCFrame.AssemblyLinearVelocity
	end

	workspace.FallenPartsDestroyHeight = originalDestroyHeight
	WaitForCharacter(lp, 6.5)

	local hrp3 = lp.Character and lp.Character:WaitForChild("HumanoidRootPart", 1.5)
	if hrp3 and hrp2 then
		hrp3.CFrame = hrp2.CFrame
		hrp3.AssemblyAngularVelocity = hrp2.AssemblyAngularVelocity
		hrp3.AssemblyLinearVelocity = hrp2.AssemblyLinearVelocity
	end
end

local function mainRun(targetName)
	local target = GetPlr(targetName)
	if not target then return false end

	local targetchar = target.Character
	local targethrp = targetchar and targetchar:WaitForChild("HumanoidRootPart", 5)
	if not targethrp then return false end

	local thum = targetchar:FindFirstChildOfClass("Humanoid")
	if not thum or thum.Health <= 0 then return false end

	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local backpack = lp.Backpack
	if not char then return false end

	local tools = {}
	for _, t in ipairs(char:GetChildren()) do
		if t:IsA("Tool") and t:FindFirstChild("Handle") then table.insert(tools, t) end
	end
	if backpack then
		for _, t in ipairs(backpack:GetChildren()) do
			if t:IsA("Tool") and t:FindFirstChild("Handle") then table.insert(tools, t) end
		end
	end
	if #tools == 0 then return "NO TOOL" end
	local Tool = tools[1]

	RemoveHats()
	local originalDestroyHeight = workspace.FallenPartsDestroyHeight

	char.Archivable = true
	local Clone = char:Clone()
	task.wait(0.05)
	lp.Character = Clone
	task.wait(0.1)
	lp.Character = char
	task.wait(0.1)

	if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
	local oldHum = char:FindFirstChildOfClass("Humanoid")
	if oldHum then oldHum:Destroy() end
	task.wait(0.05)
	local Humanoid = Instance.new("Humanoid")
	Humanoid.Parent = char
	task.wait(0.05)

	Tool.Grip = CFrame.new(0, 0, 0)
	Tool.Parent = char
	local handle = Tool:FindFirstChild("Handle")

	local noclipConn = RunService.Stepped:Connect(function()
		if char then
			for _, v in pairs(char:GetDescendants()) do
				if v:IsA("BasePart") then v.CanCollide = false end
			end
		end
	end)

	local hasInteracted = false
	local interactTime = 0
	local startTime = os.clock()

	repeat
		RunService.Stepped:Wait()
		if not Tool or not Tool:IsDescendantOf(game) then break end
		if Tool.Parent ~= char and Tool.Parent ~= targetchar and Tool.Parent ~= workspace then break end
		if not hasInteracted and (os.clock() - startTime > 5.0) then break end

		if targetchar and targethrp and hrp then
			if not thum or thum.Health <= 0 then break end

			if Tool.Parent == targetchar and not hasInteracted then
				hasInteracted = true
				interactTime = os.clock()
				if currentMode == "BRING" then
					task.wait(0.08)
					break
				else
					task.wait(0.02)
				end
			end
			if hasInteracted then
				pcall(function()
					if currentMode == "VOID" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local targetVoidCFrame = CFrame.new(hrp.Position.X, (OrgDestroyHeight or originalDestroyHeight or -500) - 25, hrp.Position.Z)
						hrp.CFrame = targetVoidCFrame
						targethrp.CFrame = targetVoidCFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "EXTREME" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						hrp.CFrame = EXTREME_VOID_CFRAME
						targethrp.CFrame = EXTREME_VOID_CFRAME
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "BRING" then
						if originalPos then
							hrp.CFrame = originalPos
							targethrp.CFrame = originalPos
							targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						end
					elseif currentMode == "SPIN" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						hrp.CFrame = targethrp.CFrame
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 300, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "FIREWORK" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						hrp.CFrame = targethrp.CFrame
						if _G_fireworkPhase == 0 then
							_G_fireworkPhase = 1
							_G_fireworkTime = os.clock()
							targethrp.AssemblyLinearVelocity = Vector3.new(0, 500, 0)
						elseif _G_fireworkPhase == 1 and (os.clock() - _G_fireworkTime > 0.5) then
							_G_fireworkPhase = 2
							targethrp.AssemblyLinearVelocity = Vector3.new(math.random(-500,500), math.random(-500,500), math.random(-500,500))
						end
					elseif currentMode == "EJECT" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						hrp.CFrame = targethrp.CFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(math.random(-1000,1000), 0, math.random(-1000,1000))
					elseif currentMode == "MAGNET" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -5)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "HELICOPTER" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						hrp.CFrame = targethrp.CFrame
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 500, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 50, 0)
					elseif currentMode == "EARTHQUAKE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.CFrame = targethrp.CFrame * CFrame.new(math.random(-1,1), math.random(-1,1), math.random(-1,1))
					elseif currentMode == "FLIP" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.CFrame = targethrp.CFrame * CFrame.Angles(math.pi, 0, 0)
					elseif currentMode == "ORBIT" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local angle = (os.clock() - interactTime) * 10
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(angle) * 10, 0, math.sin(angle) * 10)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "LAUNCH" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 2000, 0)
					elseif currentMode == "PANIC" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(math.random(-500,500), math.random(-500,500), math.random(-500,500))
					elseif currentMode == "DANCE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 600, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 10, 0)
					elseif currentMode == "DROWN" then
						workspace.FallenPartsDestroyHeight = -10000
						targethrp.CFrame = CFrame.new(targethrp.Position.X, -9500, targethrp.Position.Z)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, -200, 0)
					elseif currentMode == "UPDRAFT" then
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 1000, 0)
					elseif currentMode == "DOWNBURST" then
						targethrp.AssemblyLinearVelocity = Vector3.new(0, -1000, 0)
					elseif currentMode == "TORNADO" then
						local angle = (os.clock() - interactTime) * 20
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 1000, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(math.cos(angle) * 300, 50, math.sin(angle) * 300)
					elseif currentMode == "BLENDER" then
						local a = (os.clock() - interactTime) * 30
						targethrp.AssemblyAngularVelocity = Vector3.new(math.cos(a) * 800, math.sin(a) * 800, math.cos(a) * 800)
						targethrp.AssemblyLinearVelocity = Vector3.new(math.sin(a) * 100, 50, math.cos(a) * 100)
					elseif currentMode == "SLINGSHOT" then
						local dir = (hrp.Position - targethrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 1500 + Vector3.new(0, 500, 0)
					elseif currentMode == "TRAMPOLINE" then
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 800, 0)
					elseif currentMode == "TEST" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local nan = 0/0
						targethrp.CFrame = CFrame.new(nan, nan, nan)
						targethrp.AssemblyLinearVelocity = Vector3.new(nan, nan, nan)
					elseif currentMode == "PUSH" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local dir = (targethrp.Position - hrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 800
					elseif currentMode == "PULL" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local dir = (hrp.Position - targethrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 800
					elseif currentMode == "THROW" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local dir = (targethrp.Position - hrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 1200 + Vector3.new(0, 600, 0)
					elseif currentMode == "SLAM" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 600, 0)
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 400, 0)
						task.wait(0.15)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, -2000, 0)
					elseif currentMode == "METEOR" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						if _G_meteorPhase == 0 then
							_G_meteorPhase = 1
							_G_meteorTime = os.clock()
							targethrp.AssemblyLinearVelocity = Vector3.new(0, 3000, 0)
						elseif _G_meteorPhase == 1 and (os.clock() - _G_meteorTime > 0.5) then
							_G_meteorPhase = 2
							targethrp.AssemblyLinearVelocity = Vector3.new(0, -2000, 0)
						end
					elseif currentMode == "SPIRAL" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local angle = (os.clock() - interactTime) * 15
						local radius = 5 + ((os.clock() - interactTime) * 20) % 30
						local height = ((os.clock() - interactTime) * 100) % 40 - 20
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "FLING" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(math.random(-2000,2000), math.random(500,2000), math.random(-2000,2000))
					elseif currentMode == "SHRINK" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(0, -5000, 0)
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "BLACKHOLE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart")
								if h then
									local dir = (hrp.Position - h.Position)
									if dir.Magnitude > 0.1 then
										h.AssemblyLinearVelocity = dir.Unit * 1000
									end
								end
							end
						end
					elseif currentMode == "NUKE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						if _G_nukePhase == 0 then
							_G_nukePhase = 1
							_G_nukeTime = os.clock()
							for _, plr in ipairs(Players:GetPlayers()) do
								if plr ~= lp and plr.Character then
									local h = plr.Character:FindFirstChild("HumanoidRootPart")
									if h then
										h.AssemblyLinearVelocity = Vector3.new(math.random(-1500,1500), 2500, math.random(-1500,1500))
									end
								end
							end
						elseif _G_nukePhase == 1 and (os.clock() - _G_nukeTime > 0.4) then
							_G_nukePhase = 2
							for _, plr in ipairs(Players:GetPlayers()) do
								if plr ~= lp and plr.Character then
									local h = plr.Character:FindFirstChild("HumanoidRootPart")
									if h then
										h.AssemblyLinearVelocity = Vector3.new(math.random(-1000,1000), -3000, math.random(-1000,1000))
									end
								end
							end
						end
					elseif currentMode == "TIMEFREEZE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart")
								if h then
									h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
									h.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
								end
							end
						end
					elseif currentMode == "MASSVOID" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart")
								if h then
									h.CFrame = EXTREME_VOID_CFRAME
									h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
								end
							end
						end
					elseif currentMode == "VORTEX" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local angle = (os.clock() - interactTime) * 20
						local radius = math.max(1, 10 - ((os.clock() - interactTime) * 5) % 10)
						local y = -((os.clock() - interactTime) * 30)
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 1500, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "SINGULARITY" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
						targethrp.AssemblyAngularVelocity = Vector3.new(3000, 3000, 3000)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "DISCO" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local ang = math.random() * math.pi * 2
						local r = math.random(5, 20)
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(ang) * r, math.random(-5,5), math.sin(ang) * r)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "HYPERSPIN" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyAngularVelocity = Vector3.new(5000, 5000, 5000)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 1000, 0)
					elseif currentMode == "PURGE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart")
								if h then h.AssemblyLinearVelocity = Vector3.new(0, -5000, 0) end
							end
						end
					elseif currentMode == "RUIN" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.CFrame = CFrame.new(targethrp.Position.X, -10000, targethrp.Position.Z)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, -5000, 0)
					elseif currentMode == "OBLITERATE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(math.random(-2000,2000), math.random(500,2000), math.random(-2000,2000))
					elseif currentMode == "DECIMATE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(math.random(-3000,3000), 3000, math.random(-3000,3000))
						targethrp.AssemblyAngularVelocity = Vector3.new(3000, 3000, 3000)
					elseif currentMode == "SHATTER" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.AssemblyLinearVelocity = Vector3.new(math.random(-5000,5000), math.random(-5000,5000), math.random(-5000,5000))
						targethrp.AssemblyAngularVelocity = Vector3.new(math.random(-5000,5000), math.random(-5000,5000), math.random(-5000,5000))
					elseif currentMode == "ERADICATE" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						targethrp.CFrame = EXTREME_VOID_CFRAME
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					end
				end)
				if os.clock() - interactTime > 2.0 then break end
			else
				pcall(function()
					if currentMode == "EXTREME" then
						hrp.CFrame = targethrp.CFrame
						hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "VOID" then
						workspace.FallenPartsDestroyHeight = 0/1/0
						local preVoidCFrame = CFrame.new(originalPos.Position.X, (OrgDestroyHeight or originalDestroyHeight or -500) - 25, originalPos.Position.Z)
						hrp.CFrame = preVoidCFrame
						hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						targethrp.CFrame = handle.CFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					else
						targethrp.CFrame = handle.CFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						hrp.CFrame = originalPos
						hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					end
				end)
			end
		else
			break
		end
	until Tool.Parent == workspace

	workspace.FallenPartsDestroyHeight = originalDestroyHeight
	if noclipConn then noclipConn:Disconnect() end

	if currentMode == "BRING" then
		if hrp and originalPos then
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				hrp.CFrame = originalPos
				targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				targethrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				targethrp.CFrame = originalPos
			end)
			task.wait(0.15)
		end
	else
		if hrp and originalPos then
			hrp.CFrame = originalPos
			RunService.Heartbeat:Wait()
		end
	end

	_G_fireworkPhase = 0
	_G_fireworkTime = 0
	_G_meteorPhase = 0
	_G_meteorTime = 0
	_G_nukePhase = 0
	_G_nukeTime = 0

	lp.Character = nil
	return true
end

local function ExecuteSequence(targetName)
	if isProcessing then return end
	local char = lp.Character
	if not char or not char:FindFirstChildOfClass("Humanoid") then return "NO CHAR" end
	isProcessing = true
	local hrp = char:FindFirstChild("HumanoidRootPart")
	originalPos = hrp and hrp.CFrame or nil

	local successStatus = mainRun(targetName)
	if not successStatus or successStatus == "NO TOOL" then
		isProcessing = false
		originalPos = nil
		return (successStatus == "NO TOOL") and "NO TOOL" or "NOT FOUND"
	end

	lp.Character = nil
	if currentMode == "BRING" then
		FastRespawn()
	else
		ForceServerReset()
	end
	task.wait(0.05)
	local deadline = os.clock() + 0.2
	while not lp.Character and os.clock() < deadline do task.wait(0.02) end

	if originalPos and lp.Character then
		local h = lp.Character:FindFirstChild("HumanoidRootPart")
		if h then
			h.CFrame = originalPos
			h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			h.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	end
	originalPos = nil
	isProcessing = false
	return "SUCCESS"
end

local function ResolveTargets(arg)
	local targets = {}
	if arg == "all" then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp and p.Character then
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then table.insert(targets, p.Name) end
			end
		end
	elseif arg == "random" then
		local all = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp and p.Character then
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then table.insert(all, p.Name) end
			end
		end
		if #all > 0 then table.insert(targets, all[math.random(1, #all)]) end
	elseif arg == "nearest" then
		local nearest, minDist = nil, math.huge
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= lp and p.Character then
					local thrp = p.Character:FindFirstChild("HumanoidRootPart")
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					if thrp and hum and hum.Health > 0 then
						local dist = (hrp.Position - thrp.Position).Magnitude
						if dist < minDist then minDist = dist; nearest = p end
					end
				end
			end
		end
		if nearest then table.insert(targets, nearest.Name) end
	else
		table.insert(targets, arg)
	end
	return targets
end

local function RunCommand(mode, arg)
	if not arg or arg == "" then return end
	if mode == "KILL" then
		local targets = ResolveTargets(arg)
		for _, name in ipairs(targets) do
			Kill(name)
			task.wait(0.05)
		end
		return
	end
	currentMode = mode
	local targets = ResolveTargets(arg)
	for _, name in ipairs(targets) do
		ExecuteSequence(name)
		task.wait(0.03)
	end
end

--=====================================================================
-- GUI v2
--=====================================================================
local COL = {
	bg      = Color3.fromRGB(12, 12, 16),
	panel   = Color3.fromRGB(20, 20, 26),
	side    = Color3.fromRGB(9, 9, 13),
	row     = Color3.fromRGB(26, 26, 34),
	hover   = Color3.fromRGB(34, 34, 44),
	active  = Color3.fromRGB(20, 34, 28),
	accent  = Color3.fromRGB(72, 232, 140),
	accent2 = Color3.fromRGB(140, 110, 255),
	text    = Color3.fromRGB(242, 242, 246),
	muted   = Color3.fromRGB(124, 124, 140),
	dim     = Color3.fromRGB(80, 80, 96),
	line    = Color3.fromRGB(36, 36, 48),
}

local function New(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		if k ~= "Parent" then o[k] = v end
	end
	if parent then o.Parent = parent end
	return o
end

local function Corner(parent, r)
	New("UICorner", { CornerRadius = UDim.new(0, r or 8) }, parent)
end

local function Stroke(parent, color, thickness, trans)
	New("UIStroke", {
		Color = color or COL.line,
		Thickness = thickness or 1,
		Transparency = trans or 0,
	}, parent)
end

local function Gradient(parent, c1, c2, rot)
	local g = New("UIGradient", {
		Color = ColorSequence.new(c1, c2),
		Rotation = rot or 90,
	}, parent)
	return g
end

local function Shadow(parent)
	local s = New("ImageLabel", {
		Name = "Shadow",
		BackgroundTransparency = 1,
		Image = "rbxassetid://6014261993",
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = 0.55,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, 30, 1, 30),
		ZIndex = parent.ZIndex - 1,
	}, parent)
	return s
end

local oldGui = CoreGui:FindFirstChild("RToolKit")
if oldGui then oldGui:Destroy() end

local gui = New("ScreenGui", {
	Name = "RToolKit",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local okParent = pcall(function() gui.Parent = CoreGui end)
if not okParent or not gui.Parent then
	gui.Parent = lp:WaitForChild("PlayerGui")
end

local main = New("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 600, 0, 380),
	BackgroundColor3 = COL.bg,
	BorderSizePixel = 0,
}, gui)
Corner(main, 14)
Stroke(main, COL.line, 1, 0)
Shadow(main)

local scale = New("UIScale", {}, main)
local function Fit()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	scale.Scale = math.clamp(math.min(vp.X / 700, vp.Y / 480), 0.5, 1)
end
Fit()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(Fit)
end

local topBar = New("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 42),
	BackgroundTransparency = 1,
}, main)

local topGrad = New("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = COL.bg,
	BorderSizePixel = 0,
	ZIndex = 0,
}, topBar)
Corner(topGrad, 14)
Gradient(topGrad, Color3.fromRGB(22, 22, 30), COL.bg, 90)

local logo = New("ImageLabel", {
	Name = "Logo",
	Image = LOGO_IMAGE,
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Position = UDim2.new(0, 12, 0, 7),
	Size = UDim2.new(0, 28, 0, 28),
	ZIndex = 2,
}, topBar)
New("UIStroke", {
	Color = COL.accent,
	Thickness = 1.2,
	Transparency = 0.8,
}, logo)

New("TextLabel", {
	Text = "TOOLKIT",
	Font = Enum.Font.GothamBlack,
	TextSize = 16,
	TextColor3 = COL.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 48, 0, 0),
	Size = UDim2.new(0, 100, 1, 0),
	ZIndex = 2,
}, topBar)

New("TextLabel", {
	Text = VERSION,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = COL.muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 148, 0, 0),
	Size = UDim2.new(0, 100, 1, 0),
	ZIndex = 2,
}, topBar)

local hideBtn = New("TextButton", {
	Text = "–",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = COL.muted,
	BackgroundTransparency = 1,
	Position = UDim2.new(1, - 64, 0, 0),
	Size = UDim2.new(0, 28, 1, 0),
	ZIndex = 2,
}, topBar)

local closeBtn = New("TextButton", {
	Text = "×",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = COL.muted,
	BackgroundTransparency = 1,
	Position = UDim2.new(1, - 34, 0, 0),
	Size = UDim2.new(0, 28, 1, 0),
	ZIndex = 2,
}, topBar)

New("Frame", {
	Size = UDim2.new(1, - 24, 0, 1),
	Position = UDim2.new(0, 12, 1, - 1),
	BackgroundColor3 = COL.line,
	BorderSizePixel = 0,
	ZIndex = 2,
}, topBar)

local accentLine = New("Frame", {
	Size = UDim2.new(0, 46, 0, 2),
	Position = UDim2.new(0, 48, 1, - 1),
	BackgroundColor3 = COL.accent,
	BorderSizePixel = 0,
	ZIndex = 3,
}, topBar)
Gradient(accentLine, COL.accent, COL.accent2, 0)

local dragging, dragStart, startPos
topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

local body = New("Frame", {
	Size = UDim2.new(1, 0, 1, - 42),
	Position = UDim2.new(0, 0, 0, 42),
	BackgroundTransparency = 1,
}, main)

local sidebar = New("Frame", {
	Size = UDim2.new(0, 186, 1, 0),
	BackgroundColor3 = COL.side,
	BorderSizePixel = 0,
}, body)
Corner(sidebar, 12)

local navList = New("Frame", {
	Size = UDim2.new(1, 0, 1, - 40),
	Position = UDim2.new(0, 0, 0, 10),
	BackgroundTransparency = 1,
}, sidebar)
New("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 3),
}, navList)
New("UIPadding", {
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
}, navList)

New("TextLabel", {
	Text = "RightShift toggles",
	Font = Enum.Font.Gotham,
	TextSize = 9,
	TextColor3 = COL.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 18, 1, - 26),
	Size = UDim2.new(1, - 26, 0, 16),
}, sidebar)

local navRows = {}
local selectedCat = "Target"

local function NavRow(name, order, onClick)
	local row = New("TextButton", {
		Text = "",
		BackgroundColor3 = COL.side,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = order,
		AutoButtonColor = false,
	}, navList)
	Corner(row, 7)

	local bar = New("Frame", {
		Size = UDim2.new(0, 3, 0, 18),
		Position = UDim2.new(0, 0, 0.5, - 9),
		BackgroundColor3 = COL.accent,
		BorderSizePixel = 0,
		Visible = false,
	}, row)

	local label = New("TextLabel", {
		Text = name,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = COL.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, - 24, 1, 0),
	}, row)

	row.MouseEnter:Connect(function()
		local parts = navRows[selectedCat]
		if not parts or parts.row ~= row then
			TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = COL.hover }):Play()
		end
	end)
	row.MouseLeave:Connect(function()
		local parts = navRows[selectedCat]
		if not parts or parts.row ~= row then
			TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = COL.side }):Play()
		end
	end)
	row.MouseButton1Click:Connect(onClick)
	navRows[name] = { row = row, bar = bar, label = label }
	return navRows[name]
end

local content = New("Frame", {
	Size = UDim2.new(1, - 196, 1, 0),
	Position = UDim2.new(0, 196, 0, 0),
	BackgroundColor3 = COL.panel,
	BorderSizePixel = 0,
}, body)
Corner(content, 12)
Stroke(content, COL.line, 1, 0.4)

local header = New("Frame", {
	Size = UDim2.new(1, 0, 0, 46),
	BackgroundTransparency = 1,
}, content)
local headerTitle = New("TextLabel", {
	Text = "",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = COL.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 18, 0, 0),
	Size = UDim2.new(1, - 36, 1, 0),
}, header)
local headerSub = New("TextLabel", {
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 9,
	TextColor3 = COL.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 18, 0, 26),
	Size = UDim2.new(1, - 36, 0, 14),
}, header)
New("Frame", {
	Size = UDim2.new(1, - 28, 0, 1),
	Position = UDim2.new(0, 14, 1, - 1),
	BackgroundColor3 = COL.line,
	BorderSizePixel = 0,
}, header)

local list = New("ScrollingFrame", {
	Size = UDim2.new(1, - 28, 1, - 58),
	Position = UDim2.new(0, 14, 0, 52),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = COL.line,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, content)
New("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 4),
}, list)

local order = 0
local function NextOrder()
	order = order + 1
	return order
end

local function ClearList()
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
end

local function Section(text)
	local l = New("TextLabel", {
		Text = string.upper(text),
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = COL.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = NextOrder(),
	}, list)
	New("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4) }, l)
end

local function Line(text, size, color, font)
	local l = New("TextLabel", {
		Text = text,
		Font = font or Enum.Font.Gotham,
		TextSize = size or 11,
		TextColor3 = color or COL.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = NextOrder(),
	}, list)
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, l)
	return l
end

local function Row(text, onClick, rightText)
	local row = New("TextButton", {
		Text = "",
		BackgroundColor3 = COL.row,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = NextOrder(),
		AutoButtonColor = false,
	}, list)
	Corner(row, 7)
	Stroke(row, COL.line, 1, 0.6)

	New("TextLabel", {
		Text = text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = COL.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, - 66, 1, 0),
	}, row)

	if rightText then
		local badge = New("Frame", {
			Size = UDim2.new(0, 44, 0, 18),
			Position = UDim2.new(1, - 54, 0.5, - 9),
			BackgroundColor3 = COL.active,
			BorderSizePixel = 0,
		}, row)
		Corner(badge, 5)
		New("TextLabel", {
			Text = rightText,
			Font = Enum.Font.GothamBold,
			TextSize = 8,
			TextColor3 = COL.accent,
			TextXAlignment = Enum.TextXAlignment.Center,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
		}, badge)
	end

	row.MouseEnter:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = COL.hover }):Play()
	end)
	row.MouseLeave:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = COL.row }):Play()
	end)
	row.MouseButton1Click:Connect(onClick)
	return row
end

local selectedTarget = nil
local typedTarget = ""

local function CurrentTarget()
	if typedTarget ~= "" then return typedTarget end
	if selectedTarget then return selectedTarget end
	return nil
end

local function DoMode(mode)
	local arg = CurrentTarget()
	if not arg or arg == "" then
		print("[ToolKit] no target")
		return
	end
	RunCommand(mode, arg)
end

local function SelectCategory(name)
	selectedCat = name
	for label, parts in pairs(navRows) do
		local on = (label == name)
		parts.row.BackgroundColor3 = on and COL.active or COL.side
		parts.label.TextColor3 = on and COL.accent or COL.text
		parts.bar.Visible = on
	end
	headerTitle.Text = name
	headerSub.Text = name == "Target" and "Select or type a player"
		or name == "Page 1" and "Core commands"
		or name == "Page 2" and "Control commands"
		or name == "Page 3" and "Mass commands"
		or name == "Page 4" and "Ultimate commands"
		or name == "Credits" and "Build, team, collabs"
	ClearList()
	order = 0

	if name == "Target" then
		Section("Target")
		local box = New("TextBox", {
			Text = typedTarget,
			PlaceholderText = "username or all / random / nearest...",
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextColor3 = COL.text,
			PlaceholderColor3 = COL.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = COL.row,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			Size = UDim2.new(1, 0, 0, 32),
			LayoutOrder = NextOrder(),
		}, list)
		Corner(box, 7)
		Stroke(box, COL.line, 1, 0.5)
		New("UIPadding", { PaddingLeft = UDim.new(0, 12) }, box)
		box.FocusLost:Connect(function()
			typedTarget = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
		end)
		Section("Players")
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp then
				local active = (selectedTarget == p.Name)
				Row(p.DisplayName .. "  @" .. p.Name, function()
					selectedTarget = p.Name
					typedTarget = ""
					SelectCategory("Target")
				end, active and "SET" or nil)
			end
		end
	elseif name == "Page 1" then
		for k, v in pairs(PAGES[1]) do
			Row(k, function() DoMode(v) end, "RUN")
		end
	elseif name == "Page 2" then
		for k, v in pairs(PAGES[2]) do
			Row(k, function() DoMode(v) end, "RUN")
		end
	elseif name == "Page 3" then
		for k, v in pairs(PAGES[3]) do
			Row(k, function() DoMode(v) end, "RUN")
		end
	elseif name == "Page 4" then
		for k, v in pairs(PAGES[4]) do
			Row(k, function() DoMode(v) end, "RUN")
		end
	elseif name == "Credits" then
		Section("Build")
		Line(VERSION .. "  —  " .. AUTHOR, 13, COL.text, Enum.Font.GothamBold)
		Line("STATUS  RELEASE", 11, COL.muted)
		Line("CHANNEL  STABLE", 11, COL.muted)
		Line("ENGINE  LuaU / Delta", 11, COL.muted)
		Section("Team")
		Line("IDEA MAKER", 9, COL.dim, Enum.Font.GothamBold)
		Line("R_scripters", 12, COL.text)
		Line("UI MAKER", 9, COL.dim, Enum.Font.GothamBold)
		Line("@aa_4444", 12, COL.text)
		Line("LOGO", 9, COL.dim, Enum.Font.GothamBold)
		Line("Copyright", 12, COL.text)
		Line("TESTERS", 9, COL.dim, Enum.Font.GothamBold)
		Line("@rbx_le_go89", 12, COL.text)
		Line("@flute_player", 12, COL.text)
		Section("Collaborations")
		Line("$wagCMD", 12, COL.accent, Enum.Font.GothamBold)
		Line("author — cfv", 11, COL.text)
		Line("loadstring.net/raw/vaehz/swagcmd", 10, COL.muted)
		Section("Community")
		Line("Discord — ToolKit Ups", 11, COL.accent)
		Line("Tag — TLKT", 11, COL.muted)
	end
end

NavRow("Target", 1, function() SelectCategory("Target") end)
NavRow("Page 1", 2, function() SelectCategory("Page 1") end)
NavRow("Page 2", 3, function() SelectCategory("Page 2") end)
NavRow("Page 3", 4, function() SelectCategory("Page 3") end)
NavRow("Page 4", 5, function() SelectCategory("Page 4") end)
NavRow("Credits", 6, function() SelectCategory("Credits") end)

local hidden = false
local function SetHidden(state)
	hidden = state
	main.Visible = not state
end

hideBtn.MouseButton1Click:Connect(function() SetHidden(true) end)
closeBtn.MouseButton1Click:Connect(function() SetHidden(true) end)

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		SetHidden(not hidden)
	end
end)

local floatBtn = New("ImageButton", {
	Name = "LogoButton",
	Image = LOGO_IMAGE,
	ScaleType = Enum.ScaleType.Fit,
	BackgroundColor3 = COL.panel,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 16, 0, 90),
	Size = UDim2.new(0, 38, 0, 38),
	Visible = false,
	AutoButtonColor = true,
}, gui)
Corner(floatBtn, 10)
Stroke(floatBtn, COL.line, 1, 0)
floatBtn.MouseButton1Click:Connect(function() SetHidden(false) end)

task.spawn(function()
	while gui.Parent do
		floatBtn.Visible = hidden
		task.wait(0.15)
	end
end)

local function showIntro()
	gui.Enabled = false

	local intro = New("ScreenGui", {
		Name = "RToolKitIntro",
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local ok = pcall(function() intro.Parent = CoreGui end)
	if not ok or not intro.Parent then
		intro.Parent = lp:WaitForChild("PlayerGui")
	end

	local bg = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(8, 8, 10),
		BorderSizePixel = 0,
	}, intro)

	local easter = New("TextLabel", {
		Text = "SwagKit?!?!",
		Font = Enum.Font.SciFi,
		TextSize = 30,
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.34, 0),
		Size = UDim2.new(0, 500, 0, 50),
		TextTransparency = 1,
	}, bg)
	New("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, COL.accent),
			ColorSequenceKeypoint.new(1, COL.accent2),
		}),
		Rotation = 0,
	}, easter)

	local label = New("TextLabel", {
		Text = "ToolKit",
		Font = Enum.Font.GothamBlack,
		TextSize = 42,
		TextColor3 = COL.accent,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 300, 0, 80),
		TextTransparency = 1,
	}, bg)

	local sub = New("TextLabel", {
		Text = "x  $wagCMD",
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = COL.muted,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 58),
		Size = UDim2.new(0, 300, 0, 20),
		TextTransparency = 1,
	}, bg)

	TweenService:Create(easter, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
		Position = UDim2.new(0.5, 0, 0.3, 0),
	}):Play()

	task.wait(0.2)
	TweenService:Create(label, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
	task.wait(0.2)
	TweenService:Create(sub, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
	task.wait(1.3)

	TweenService:Create(bg, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(easter, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 1 }):Play()
	TweenService:Create(label, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 1 }):Play()
	TweenService:Create(sub, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 1 }):Play()
	task.wait(0.45)

	intro:Destroy()
	gui.Enabled = true
end

SelectCategory("Target")
showIntro()

lp.Chatted:Connect(function(message)
	local msg = message:lower()
	local command, rest = msg:match("^;(%w+)%s+(.+)$")
	if not command or not rest then return end
	command = command:lower()
	local arg = rest:gsub("^%s+", ""):gsub("%s+$", "")
	for page, tbl in pairs(PAGES) do
		if tbl[command] then
			RunCommand(tbl[command], arg)
			return
		end
	end
	print("[ToolKit] unknown mode: " .. command)
end)

print("╔══════════════════════════════════════════════════════════╗")
print("║                     R - T O O L K I T                    ║")
print("║                       " .. VERSION .. "                          ║")
print("╠══════════════════════════════════════════════════════════╣")
print("║  STATUS       RELEASE                                    ║")
print("║  AUTHOR       " .. AUTHOR .. "                                ║")
print("║  CHANNEL      STABLE                                     ║")
print("║  GUI          R-TOOLKIT v2 by @aa_4444                   ║")
print("╠══════════════════════════════════════════════════════════╣")
print("║  COMMANDS                                                ║")
print("║   ;bring ;extreme ;void ;spin ;firework ... ;kill        ║")
print("║   pages 1-4 / targets: all / random / nearest / name     ║")
print("╚══════════════════════════════════════════════════════════╝")
