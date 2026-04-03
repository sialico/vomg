-- SharkAI.server.lua
-- IA de los tiburones: patrullan el océano y persiguen jugadores bajo el agua
-- Coloca en: ServerScriptService/SharkAI

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")
local RunService        = game:GetService("RunService")

local RemoteSetup   = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig    = require(ReplicatedStorage:WaitForChild("GameConfig"))

local SCfg  = GameConfig.Sharks
local WCfg  = GameConfig.World

local sharkFolder = Instance.new("Folder")
sharkFolder.Name   = "Sharks"
sharkFolder.Parent = Workspace

local sharks = {}   -- lista de estados de tiburón

-- ══════════════════════════════════════════
--  CONSTRUCCIÓN DEL MODELO DE TIBURÓN
-- ══════════════════════════════════════════

local function buildShark(index)
	local model = Instance.new("Model")
	model.Name  = "Shark_" .. index

	-- Cuerpo principal
	local body = Instance.new("Part")
	body.Name     = "Body"
	body.Size     = Vector3.new(8, 2.5, 2)
	body.BrickColor = BrickColor.new("Medium stone grey")
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored  = true
	body.CanCollide = false
	body.Parent    = model
	model.PrimaryPart = body

	-- Aleta dorsal
	local fin = Instance.new("WedgePart")
	fin.Size     = Vector3.new(0.5, 2, 1.5)
	fin.BrickColor = BrickColor.new("Medium stone grey")
	fin.Material = Enum.Material.SmoothPlastic
	fin.Anchored  = true
	fin.CanCollide = false
	fin.CFrame   = body.CFrame * CFrame.new(0, 2, 0)
	fin.Parent   = model

	-- Ojos rojos
	local eyeL = Instance.new("Part")
	eyeL.Size     = Vector3.new(0.4, 0.4, 0.1)
	eyeL.BrickColor = BrickColor.new("Really red")
	eyeL.Material = Enum.Material.Neon
	eyeL.Anchored  = true
	eyeL.CanCollide = false
	eyeL.CFrame   = body.CFrame * CFrame.new(-3.8, 0.5, 0.9)
	eyeL.Parent   = model

	local eyeR = eyeL:Clone()
	eyeR.CFrame   = body.CFrame * CFrame.new(-3.8, 0.5, -0.9)
	eyeR.Parent   = model

	-- Billboard "¡PELIGRO!" solo cuando persigue
	local billboard = Instance.new("BillboardGui")
	billboard.Name        = "AlertGui"
	billboard.Size        = UDim2.new(0, 120, 0, 40)
	billboard.StudsOffset = Vector3.new(0, 4, 0)
	billboard.Enabled     = false
	billboard.Parent      = body

	local alertLabel = Instance.new("TextLabel")
	alertLabel.Size = UDim2.new(1,0,1,0)
	alertLabel.BackgroundTransparency = 1
	alertLabel.Text = "⚠ ¡TIBURÓN!"
	alertLabel.TextColor3 = Color3.new(1,0,0)
	alertLabel.Font = Enum.Font.GothamBold
	alertLabel.TextScaled = true
	alertLabel.TextStrokeTransparency = 0
	alertLabel.Parent = billboard

	model.Parent = sharkFolder
	return model
end

-- ══════════════════════════════════════════
--  INICIALIZAR TIBURONES
-- ══════════════════════════════════════════

for i = 1, SCfg.Count do
	local angle  = (i / SCfg.Count) * math.pi * 2
	local radius = WCfg.IslandRadius + 50 + math.random() * 80
	local depth  = SCfg.SpawnDepth + math.random() * 20
	local startPos = Vector3.new(math.cos(angle) * radius, depth, math.sin(angle) * radius)

	local model = buildShark(i)
	model.PrimaryPart.CFrame = CFrame.new(startPos)

	local patrolCenter = startPos
	local patrolRadius = 60 + math.random() * 40
	local patrolAngle  = math.random() * math.pi * 2

	sharks[i] = {
		model        = model,
		body         = model.PrimaryPart,
		state        = "patrol",   -- "patrol" | "chase"
		target       = nil,
		patrolCenter = patrolCenter,
		patrolRadius = patrolRadius,
		patrolAngle  = patrolAngle,
		damageCooldowns = {},   -- { [userId] = lastDamageTime }
	}
end

-- ══════════════════════════════════════════
--  LÓGICA DE IA (cada 0.1s)
-- ══════════════════════════════════════════

local function findNearestUnderwaterPlayer(sharkPos)
	local nearest, nearestDist = nil, SCfg.DetectRadius

	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if not char then continue end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then continue end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then continue end

		-- Solo detectar jugadores bajo el agua
		if root.Position.Y >= GameConfig.World.WaterSurface then continue end

		-- Verificar inmunidad a tiburón
		local pdata_ok = true  -- optimista; si tuviéramos PlayerDataService aquí lo chequearíamos

		local dist = (root.Position - sharkPos).Magnitude
		if dist < nearestDist then
			nearest     = player
			nearestDist = dist
		end
	end
	return nearest, nearestDist
end

local dt_accum = 0

RunService.Heartbeat:Connect(function(dt)
	dt_accum = dt_accum + dt
	if dt_accum < 0.1 then return end
	dt_accum = 0

	for _, shark in ipairs(sharks) do
		local body = shark.body
		if not body or not body.Parent then continue end

		local sharkPos = body.Position
		local player, dist = findNearestUnderwaterPlayer(sharkPos)

		if player then
			-- MODO PERSECUCIÓN
			if shark.state ~= "chase" then
				shark.state = "chase"
				local alertGui = body:FindFirstChild("AlertGui")
				if alertGui then alertGui.Enabled = true end
				RemoteSetup.GetEvent("SharkAlert"):FireClient(player, "chasing")
			end
			shark.target = player

			local char = player.Character
			local root  = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local dir = (root.Position - sharkPos).Unit
				local newPos = sharkPos + dir * SCfg.ChaseSpeed * 0.1
				body.CFrame = CFrame.lookAt(newPos, root.Position)

				-- Actualizar partes del modelo
				for _, part in ipairs(shark.model:GetDescendants()) do
					if part:IsA("BasePart") and part ~= body then
						part.CFrame = body.CFrame * (body.CFrame:Inverse() * part.CFrame)
					end
				end

				-- Daño al contacto
				if dist < 5 then
					local humanoid = char:FindFirstChildOfClass("Humanoid")
					if humanoid then
						local now = os.clock()
						local userId = player.UserId
						if not shark.damageCooldowns[userId] or
						   now - shark.damageCooldowns[userId] > SCfg.DamageCooldown then
							shark.damageCooldowns[userId] = now
							humanoid:TakeDamage(SCfg.DamageAmount)
							RemoteSetup.GetEvent("ShowNotification"):FireClient(
								player, "🦈 ¡Te mordió el tiburón!", Color3.fromRGB(255, 50, 50), 2
							)
						end
					end
				end

				-- Advertencia de cercanía
				if dist < SCfg.DetectRadius * 1.5 then
					RemoteSetup.GetEvent("SharkAlert"):FireClient(player, "nearby")
				end
			end
		else
			-- MODO PATRULLA
			if shark.state ~= "patrol" then
				shark.state = "patrol"
				shark.target = nil
				local alertGui = body:FindFirstChild("AlertGui")
				if alertGui then alertGui.Enabled = false end
			end

			-- Movimiento circular de patrulla
			shark.patrolAngle = shark.patrolAngle + 0.008
			local targetX = shark.patrolCenter.X + math.cos(shark.patrolAngle) * shark.patrolRadius
			local targetZ = shark.patrolCenter.Z + math.sin(shark.patrolAngle) * shark.patrolRadius
			local targetY = shark.patrolCenter.Y + math.sin(shark.patrolAngle * 0.3) * 5
			local targetPos = Vector3.new(targetX, targetY, targetZ)

			local dir = (targetPos - sharkPos)
			if dir.Magnitude > 0.1 then
				local newPos = sharkPos + dir.Unit * SCfg.PatrolSpeed * 0.1
				body.CFrame = CFrame.lookAt(newPos, targetPos)
			end
		end
	end
end)

-- Advertencia de tiburón seguro cuando el jugador sale del agua
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(char)
		local root = char:WaitForChild("HumanoidRootPart")
		local wasUnderwater = false

		RunService.Heartbeat:Connect(function()
			local underwater = root.Position.Y < GameConfig.World.WaterSurface
			if wasUnderwater and not underwater then
				RemoteSetup.GetEvent("SharkAlert"):FireClient(player, "safe")
			end
			wasUnderwater = underwater
		end)
	end)
end)
