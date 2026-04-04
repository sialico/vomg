-- BrainrotSpawner.server.lua
-- Genera brainrots bajo el agua y gestiona su recogida.
-- Coloca en: ServerScriptService → renombrar a "BrainrotSpawner" en Studio

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")

local RemoteSetup  = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig   = require(ReplicatedStorage:WaitForChild("GameConfig"))
local BrainrotData = require(ReplicatedStorage:WaitForChild("BrainrotData"))

local BrCfg = GameConfig.Brainrots
local WCfg  = GameConfig.World

-- Carpeta donde viven los modelos de brainrot
local spawnFolder = Instance.new("Folder")
spawnFolder.Name   = "BrainrotSpawns"
spawnFolder.Parent = Workspace

-- Carga diferida (evita ciclo circular)
local PlayerDataService
task.defer(function()
	PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
end)

local activeSpawns   = {}   -- { [instanceName] = { data, position, model } }
local spawnCount     = 0
local spawnIdCounter = 0

-- ══════════════════════════════════════════
--  CONSTRUCCIÓN DEL MODELO PLACEHOLDER
--  Diseño: esfera/cilindro coloreado + glow + billboard de nombre
-- ══════════════════════════════════════════

local function buildPlaceholderModel(brainData, pos)
	local model   = Instance.new("Model")
	model.Name    = brainData.Id

	local rarity  = BrainrotData.Rarities[brainData.Rarity]
	local sz      = brainData.Size or Vector3.new(2, 2, 2)

	-- ── Cuerpo principal ──
	local mainPart = Instance.new("Part")
	mainPart.Name        = "Body"
	mainPart.Size        = sz
	mainPart.Color       = rarity.Color          -- FIX: Color3, no BrickColor.new
	mainPart.Material    = Enum.Material.Neon
	mainPart.Transparency = 0.15
	mainPart.Anchored    = true
	mainPart.CanCollide  = false
	mainPart.CastShadow  = false
	mainPart.Shape       = Enum.PartType.Ball
	mainPart.CFrame      = CFrame.new(pos)
	mainPart.Parent      = model
	model.PrimaryPart    = mainPart

	-- ── Núcleo brillante (esfera más pequeña interior) ──
	local core = Instance.new("Part")
	core.Name        = "Core"
	core.Size        = sz * 0.45
	core.Color       = Color3.new(1, 1, 1)
	core.Material    = Enum.Material.Neon
	core.Transparency = 0.3
	core.Anchored    = true
	core.CanCollide  = false
	core.CastShadow  = false
	core.Shape       = Enum.PartType.Ball
	core.CFrame      = CFrame.new(pos)
	core.Parent      = model

	-- ── PointLight ──
	if BrCfg.GlowEnabled then
		local light = Instance.new("PointLight")
		light.Color      = rarity.Glow
		light.Brightness = 4
		light.Range      = 22
		light.Parent     = mainPart
	end

	-- ── SelectionBox de rareza ──
	local selBox = Instance.new("SelectionBox")
	selBox.Adornee        = mainPart
	selBox.Color3         = rarity.Color
	selBox.LineThickness  = 0.06
	selBox.SurfaceTransparency = 1
	selBox.Parent         = mainPart

	-- ── Billboard con nombre y rareza ──
	local billboard = Instance.new("BillboardGui")
	billboard.Size        = UDim2.new(0, 150, 0, 54)
	billboard.StudsOffset = Vector3.new(0, sz.Y * 0.8, 0)
	billboard.AlwaysOnTop = false
	billboard.MaxDistance = 60
	billboard.Parent      = mainPart

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size                   = UDim2.new(1, 0, 0.6, 0)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text                   = brainData.Name
	nameLbl.TextColor3             = Color3.new(1, 1, 1)
	nameLbl.TextStrokeTransparency = 0
	nameLbl.Font                   = Enum.Font.GothamBold
	nameLbl.TextScaled             = true
	nameLbl.Parent                 = billboard

	local rarityName = rarity and rarity.Name or brainData.Rarity
	local rarLbl = Instance.new("TextLabel")
	rarLbl.Size                   = UDim2.new(1, 0, 0.4, 0)
	rarLbl.Position               = UDim2.new(0, 0, 0.6, 0)
	rarLbl.BackgroundTransparency = 1
	rarLbl.Text                   = "✦ " .. rarityName
	rarLbl.TextColor3             = rarity.Color
	rarLbl.TextStrokeTransparency = 0
	rarLbl.Font                   = Enum.Font.GothamBold
	rarLbl.TextScaled             = true
	rarLbl.Parent                 = billboard

	model.Parent = spawnFolder
	return model
end

-- ══════════════════════════════════════════
--  ANIMACIÓN DE FLOTACIÓN (server-side, ligera)
--  FIX: se reemplaza el LocalScript con Source inválida
-- ══════════════════════════════════════════

local function startFloatAnim(model, origin)
	task.spawn(function()
		local t = math.random() * math.pi * 2  -- offset inicial aleatorio
		while model and model.Parent do
			t = t + 0.05
			if model.PrimaryPart then
				model:SetPrimaryPartCFrame(
					CFrame.new(origin + Vector3.new(0, math.sin(t * 1.4) * 0.45, 0))
					* CFrame.Angles(0, t * 0.35, 0)
				)
				-- Sincronizar core con el body
				local core = model:FindFirstChild("Core")
				if core then
					core.CFrame = model.PrimaryPart.CFrame
				end
			end
			task.wait(0.05)
		end
	end)
end

-- ══════════════════════════════════════════
--  SPAWN DE UN BRAINROT
-- ══════════════════════════════════════════

local function spawnBrainrot()
	if spawnCount >= BrCfg.MaxSpawned then return end

	local angle  = math.random() * math.pi * 2
	local radius = WCfg.IslandRadius + 20
		+ math.random() * (WCfg.OceanRadius - WCfg.IslandRadius - 20)
	-- Profundidad: MinDepth=-10, MaxDepth=-60 (ambos negativos)
	local depth = BrCfg.MinDepth
		- math.random() * (math.abs(BrCfg.MaxDepth) - math.abs(BrCfg.MinDepth))
	local pos = Vector3.new(math.cos(angle) * radius, depth, math.sin(angle) * radius)

	local brainData = BrainrotData.GetRandom(depth)
	local model     = buildPlaceholderModel(brainData, pos)

	spawnIdCounter = spawnIdCounter + 1
	local instanceName = brainData.Id .. "_" .. spawnIdCounter
	model.Name = instanceName

	activeSpawns[instanceName] = {
		data     = brainData,
		position = pos,
		model    = model,
	}
	spawnCount = spawnCount + 1

	-- Iniciar animación de flotación
	startFloatAnim(model, pos)

	-- Notificar clientes
	RemoteSetup.GetEvent("BrainrotSpawned"):FireAllClients(pos, brainData.Id, instanceName)
end

-- ══════════════════════════════════════════
--  ELIMINAR UN BRAINROT
-- ══════════════════════════════════════════

local function removeBrainrot(instanceName, respawn)
	local entry = activeSpawns[instanceName]
	if not entry then return end

	entry.model:Destroy()
	activeSpawns[instanceName] = nil
	spawnCount = math.max(0, spawnCount - 1)

	RemoteSetup.GetEvent("BrainrotRemoved"):FireAllClients(instanceName)

	if respawn then
		task.delay(BrCfg.RespawnTime, spawnBrainrot)
	end
end

-- ══════════════════════════════════════════
--  RECOGIDA POR JUGADOR
-- ══════════════════════════════════════════

RemoteSetup.GetEvent("CollectBrainrot").OnServerEvent:Connect(function(player, instanceName)
	local entry = activeSpawns[instanceName]
	if not entry then return end

	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	-- Validar distancia (margen generoso por latencia)
	local dist = (root.Position - entry.position).Magnitude
	if dist > BrCfg.CollectRadius * 2.5 then return end

	local brainData = entry.data

	if PlayerDataService then
		PlayerDataService.AddBrainrot(player, brainData.Id)

		local coinKey = "PerBrainrot" .. brainData.Rarity
		local coins   = GameConfig.Coins[coinKey] or GameConfig.Coins.PerBrainrotCommon
		PlayerDataService.AddCoins(player, coins)
	end

	-- Notificar al recolector
	RemoteSetup.GetEvent("BrainrotCollected"):FireClient(player, brainData)

	local rarityInfo = BrainrotData.Rarities[brainData.Rarity]
	RemoteSetup.GetEvent("ShowNotification"):FireClient(
		player,
		"¡Conseguiste " .. brainData.Name .. "!",
		rarityInfo and rarityInfo.Color or Color3.new(1, 1, 1),
		3
	)

	removeBrainrot(instanceName, true)
end)

-- ══════════════════════════════════════════
--  RADAR (jugadores con power-up activo)
-- ══════════════════════════════════════════

task.spawn(function()
	while true do
		task.wait(2)
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			if not char then continue end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then continue end

			local pdata = PlayerDataService and PlayerDataService.Get(player)
			if not (pdata and pdata.radarUntil and os.time() < pdata.radarUntil) then
				continue
			end

			local nearby = {}
			for name, entry in pairs(activeSpawns) do
				if (root.Position - entry.position).Magnitude < 80 then
					table.insert(nearby, { pos = entry.position, id = entry.data.Id })
				end
			end
			RemoteSetup.GetEvent("RadarUpdate"):FireClient(player, nearby)
		end
	end
end)

-- ══════════════════════════════════════════
--  REMOTEFUNCTION: GetBrainrotSpawns
-- ══════════════════════════════════════════

RemoteSetup.GetFunction("GetBrainrotSpawns").OnServerInvoke = function(_player)
	local list = {}
	for name, entry in pairs(activeSpawns) do
		table.insert(list, {
			name     = name,
			id       = entry.data.Id,
			position = entry.position,
		})
	end
	return list
end

-- ══════════════════════════════════════════
--  SPAWN INICIAL + LOOP DE MANTENIMIENTO
-- ══════════════════════════════════════════

-- Spawn inicial escalonado
for i = 1, BrCfg.MaxSpawned do
	task.spawn(spawnBrainrot)
	task.wait(0.04)
end

-- Reponer brainrots si caen por debajo del máximo
task.spawn(function()
	while true do
		task.wait(5)
		while spawnCount < BrCfg.MaxSpawned do
			spawnBrainrot()
			task.wait(0.08)
		end
	end
end)
