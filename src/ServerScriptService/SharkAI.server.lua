-- SharkAI.server.lua
-- IA de tiburones: patrullan el océano y persiguen jugadores bajo el agua.
-- Coloca en: ServerScriptService → renombrar a "SharkAI" en Studio

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")
local RunService        = game:GetService("RunService")

local RemoteSetup = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig  = require(ReplicatedStorage:WaitForChild("GameConfig"))

local SCfg = GameConfig.Sharks
local WCfg = GameConfig.World

local sharkFolder = Instance.new("Folder")
sharkFolder.Name   = "Sharks"
sharkFolder.Parent = Workspace

local sharks = {}

-- ══════════════════════════════════════════
--  CONSTRUCCIÓN DEL MODELO DE TIBURÓN
-- ══════════════════════════════════════════

local function buildShark(index)
	local model = Instance.new("Model")
	model.Name  = "Shark_" .. index

	-- Cuerpo principal (parte de referencia)
	local body = Instance.new("Part")
	body.Name      = "Body"
	body.Size      = Vector3.new(8, 2.5, 2.2)
	body.Color     = Color3.fromRGB(130, 130, 140)
	body.Material  = Enum.Material.SmoothPlastic
	body.Anchored  = true
	body.CanCollide = false
	body.Parent    = model
	model.PrimaryPart = body

	-- Aleta dorsal
	local fin = Instance.new("WedgePart")
	fin.Name      = "DorsalFin"
	fin.Size      = Vector3.new(0.5, 2.2, 1.6)
	fin.Color     = Color3.fromRGB(115, 115, 125)
	fin.Material  = Enum.Material.SmoothPlastic
	fin.Anchored  = true
	fin.CanCollide = false
	fin.Parent    = model

	-- Aleta caudal (cola)
	local tail = Instance.new("WedgePart")
	tail.Name     = "TailFin"
	tail.Size     = Vector3.new(0.4, 1.8, 2.5)
	tail.Color    = Color3.fromRGB(115, 115, 125)
	tail.Material = Enum.Material.SmoothPlastic
	tail.Anchored  = true
	tail.CanCollide = false
	tail.Parent   = model

	-- Ojos (neon rojo)
	local eyeL = Instance.new("Part")
	eyeL.Name     = "EyeL"
	eyeL.Size     = Vector3.new(0.35, 0.35, 0.1)
	eyeL.Color    = Color3.fromRGB(255, 0, 0)
	eyeL.Material = Enum.Material.Neon
	eyeL.Anchored  = true
	eyeL.CanCollide = false
	eyeL.Parent   = model

	local eyeR = eyeL:Clone()
	eyeR.Name   = "EyeR"
	eyeR.Parent = model

	-- Billboard de alerta (oculto por defecto)
	local alertGui = Instance.new("BillboardGui")
	alertGui.Name        = "AlertGui"
	alertGui.Size        = UDim2.new(0, 130, 0, 44)
	alertGui.StudsOffset = Vector3.new(0, 4.5, 0)
	alertGui.Enabled     = false
	alertGui.Parent      = body

	local alertLabel = Instance.new("TextLabel")
	alertLabel.Size                   = UDim2.new(1, 0, 1, 0)
	alertLabel.BackgroundTransparency = 1
	alertLabel.Text                   = "⚠ ¡TIBURÓN!"
	alertLabel.TextColor3             = Color3.new(1, 0, 0)
	alertLabel.Font                   = Enum.Font.GothamBold
	alertLabel.TextScaled             = true
	alertLabel.TextStrokeTransparency = 0
	alertLabel.Parent                 = alertGui

	model.Parent = sharkFolder

	-- ── FIX: Pre-calcular CFrames relativas al body ANTES de cualquier movimiento ──
	-- Se hace DESPUÉS de parental todas las piezas, con el body todavía en CFrame identidad.
	local partRelCFrames = {}
	local bodyInitCF = body.CFrame

	-- Posicionar las piezas relativas al body (offsets locales)
	fin.CFrame   = bodyInitCF * CFrame.new(0,    1.8,  0)
	tail.CFrame  = bodyInitCF * CFrame.new(4.2, -0.2,  0) * CFrame.Angles(0, 0, math.rad(40))
	eyeL.CFrame  = bodyInitCF * CFrame.new(-3.8, 0.5,  1.0)
	eyeR.CFrame  = bodyInitCF * CFrame.new(-3.8, 0.5, -1.0)

	-- Guardar offsets relativos
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part ~= body then
			partRelCFrames[part] = bodyInitCF:Inverse() * part.CFrame
		end
	end

	return model, partRelCFrames
end

-- ══════════════════════════════════════════
--  INICIALIZAR TIBURONES
-- ══════════════════════════════════════════

local rng = Random.new()

for i = 1, SCfg.Count do
	local angle    = (i / SCfg.Count) * math.pi * 2
	local radius   = WCfg.IslandRadius + 50 + rng:NextNumber() * 80
	local depth    = SCfg.SpawnDepth + rng:NextNumber() * 20
	local startPos = Vector3.new(math.cos(angle) * radius, depth, math.sin(angle) * radius)

	local model, relCFrames = buildShark(i)
	model.PrimaryPart.CFrame = CFrame.new(startPos)

	-- Actualizar posición absoluta de todas las sub-partes al spawn
	local body = model.PrimaryPart
	for part, rel in pairs(relCFrames) do
		part.CFrame = body.CFrame * rel
	end

	sharks[i] = {
		model          = model,
		body           = body,
		partRelCFrames = relCFrames,
		state          = "patrol",
		target         = nil,
		patrolCenter   = startPos,
		patrolRadius   = 60 + rng:NextNumber() * 40,
		patrolAngle    = rng:NextNumber() * math.pi * 2,
		damageCooldowns = {},
	}
end

-- ══════════════════════════════════════════
--  BÚSQUEDA DE JUGADOR BAJO EL AGUA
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

		-- Solo detectar bajo el agua
		if root.Position.Y >= WCfg.WaterSurface then continue end

		local dist = (root.Position - sharkPos).Magnitude
		if dist < nearestDist then
			nearest     = player
			nearestDist = dist
		end
	end
	return nearest, nearestDist
end

-- ══════════════════════════════════════════
--  LOOP DE IA (acumulador de dt → tick cada 0.1s)
-- ══════════════════════════════════════════

local dtAccum = 0

RunService.Heartbeat:Connect(function(dt)
	dtAccum = dtAccum + dt
	if dtAccum < 0.1 then return end
	dtAccum = 0

	for _, shark in ipairs(sharks) do
		local body = shark.body
		if not body or not body.Parent then continue end

		local sharkPos = body.Position
		local player, dist = findNearestUnderwaterPlayer(sharkPos)

		local newBodyCFrame

		if player then
			-- ── MODO PERSECUCIÓN ──
			if shark.state ~= "chase" then
				shark.state = "chase"
				local ag = body:FindFirstChild("AlertGui")
				if ag then ag.Enabled = true end
				RemoteSetup.GetEvent("SharkAlert"):FireClient(player, "chasing")
			end
			shark.target = player

			local char = player.Character
			local root  = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local targetPos = root.Position
				local dir       = (targetPos - sharkPos)
				if dir.Magnitude > 0.05 then
					local step    = dir.Unit * SCfg.ChaseSpeed * 0.1
					local nextPos = sharkPos + step
					newBodyCFrame = CFrame.lookAt(nextPos, targetPos)
				end

				-- Daño al contacto
				if dist < 5 then
					local humanoid = char:FindFirstChildOfClass("Humanoid")
					if humanoid then
						local now    = os.clock()
						local userId = player.UserId
						if not shark.damageCooldowns[userId]
						   or now - shark.damageCooldowns[userId] > SCfg.DamageCooldown then
							shark.damageCooldowns[userId] = now
							humanoid:TakeDamage(SCfg.DamageAmount)
							RemoteSetup.GetEvent("ShowNotification"):FireClient(
								player, "🦈 ¡Te mordió el tiburón!",
								Color3.fromRGB(255, 50, 50), 2
							)
						end
					end
				end

				-- Advertencia de cercanía (antes de la detección completa)
				if dist < SCfg.DetectRadius * 1.5 then
					RemoteSetup.GetEvent("SharkAlert"):FireClient(player, "nearby")
				end
			end

		else
			-- ── MODO PATRULLA ──
			if shark.state ~= "patrol" then
				shark.state = "patrol"
				shark.target = nil
				local ag = body:FindFirstChild("AlertGui")
				if ag then ag.Enabled = false end
			end

			shark.patrolAngle = shark.patrolAngle + 0.008
			local tx = shark.patrolCenter.X + math.cos(shark.patrolAngle) * shark.patrolRadius
			local tz = shark.patrolCenter.Z + math.sin(shark.patrolAngle) * shark.patrolRadius
			local ty = shark.patrolCenter.Y + math.sin(shark.patrolAngle * 0.3) * 5
			local targetPos = Vector3.new(tx, ty, tz)

			local dir = targetPos - sharkPos
			if dir.Magnitude > 0.1 then
				local step    = dir.Unit * SCfg.PatrolSpeed * 0.1
				local nextPos = sharkPos + step
				newBodyCFrame = CFrame.lookAt(nextPos, targetPos)
			end
		end

		-- ── FIX: Aplicar CFrame del body y actualizar sub-partes con offsets pre-calculados ──
		if newBodyCFrame then
			body.CFrame = newBodyCFrame
			for part, rel in pairs(shark.partRelCFrames) do
				if part and part.Parent then
					part.CFrame = newBodyCFrame * rel
				end
			end
		end
	end
end)

-- ══════════════════════════════════════════
--  ALERTA "SAFE" AL SALIR DEL AGUA
-- ══════════════════════════════════════════

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(char)
		local root = char:WaitForChild("HumanoidRootPart")
		local wasUnderwater = false

		RunService.Heartbeat:Connect(function()
			if not root.Parent then return end
			local uw = root.Position.Y < WCfg.WaterSurface
			if wasUnderwater and not uw then
				RemoteSetup.GetEvent("SharkAlert"):FireClient(player, "safe")
			end
			wasUnderwater = uw
		end)
	end)
end)
