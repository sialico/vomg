-- BrainrotSpawner.server.lua
-- Genera brainrots bajo el agua y gestiona su recogida
-- Coloca en: ServerScriptService/BrainrotSpawner

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")

local RemoteSetup       = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig        = require(ReplicatedStorage:WaitForChild("GameConfig"))
local BrainrotData      = require(ReplicatedStorage:WaitForChild("BrainrotData"))

local BrCfg = GameConfig.Brainrots
local WCfg  = GameConfig.World

-- Carpeta en el Workspace donde viven los modelos
local spawnFolder = Instance.new("Folder")
spawnFolder.Name  = "BrainrotSpawns"
spawnFolder.Parent = Workspace

-- Referencia a otros sistemas (carga diferida)
local PlayerDataService
local OxygenSystem
task.defer(function()
	PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
	OxygenSystem      = require(script.Parent:WaitForChild("OxygenSystem"))
end)

local activeSpawns = {}   -- { instanceName = { brainrotData, position, model } }
local spawnCount   = 0
local spawnIdCounter = 0

-- ══════════════════════════════════════════
--  CONSTRUCCIÓN DE MODELO PLACEHOLDER
--  (Mientras no tengas assets reales, crea formas coloridas)
-- ══════════════════════════════════════════

local function buildPlaceholderModel(brainData)
	local model = Instance.new("Model")
	model.Name  = brainData.Id

	local rarity  = BrainrotData.Rarities[brainData.Rarity]
	local mainPart = Instance.new("Part")
	mainPart.Name      = "Body"
	mainPart.Size      = brainData.Size or Vector3.new(2, 2, 2)
	mainPart.BrickColor = BrickColor.new(rarity.Color)
	mainPart.Material  = Enum.Material.SmoothPlastic
	mainPart.Anchored  = true
	mainPart.CanCollide = false
	mainPart.CastShadow = false
	mainPart.Parent    = model
	model.PrimaryPart  = mainPart

	-- Brillo (PointLight)
	if BrCfg.GlowEnabled then
		local light = Instance.new("PointLight")
		light.Color      = rarity.Glow
		light.Brightness = 3
		light.Range      = 20
		light.Parent     = mainPart
	end

	-- Billboard con nombre y rareza
	local billboard = Instance.new("BillboardGui")
	billboard.Size        = UDim2.new(0, 140, 0, 50)
	billboard.StudsOffset = Vector3.new(0, 2.5, 0)
	billboard.AlwaysOnTop = false
	billboard.Parent      = mainPart

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size            = UDim2.new(1, 0, 0.6, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text            = brainData.Name
	nameLabel.TextColor3      = Color3.new(1, 1, 1)
	nameLabel.TextStrokeTransparency = 0
	nameLabel.Font            = Enum.Font.GothamBold
	nameLabel.TextScaled      = true
	nameLabel.Parent          = billboard

	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Size               = UDim2.new(1, 0, 0.4, 0)
	rarityLabel.Position           = UDim2.new(0, 0, 0.6, 0)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text               = "✦ " .. (BrainrotData.Rarities[brainData.Rarity] and BrainrotData.Rarities[brainData.Rarity].Name or brainData.Rarity)
	rarityLabel.TextColor3         = rarity.Color
	rarityLabel.TextStrokeTransparency = 0
	rarityLabel.Font               = Enum.Font.GothamBold
	rarityLabel.TextScaled         = true
	rarityLabel.Parent             = billboard

	-- Animación de flotación (usando script local en el modelo)
	local floatScript = Instance.new("LocalScript")
	floatScript.Name   = "FloatAnim"
	floatScript.Source = [[
		local part = script.Parent
		local origin = part.Position
		local t = 0
		game:GetService("RunService").Heartbeat:Connect(function(dt)
			t = t + dt
			part.CFrame = CFrame.new(origin + Vector3.new(0, math.sin(t * 1.5) * 0.4, 0))
				* CFrame.Angles(0, t * 0.5, 0)
		end)
	]]
	floatScript.Parent = mainPart

	return model
end

-- ══════════════════════════════════════════
--  SPAWN DE UN BRAINROT
-- ══════════════════════════════════════════

local function spawnBrainrot()
	if spawnCount >= BrCfg.MaxSpawned then return end

	-- Generar posición aleatoria dentro del océano
	local angle  = math.random() * math.pi * 2
	local radius = WCfg.IslandRadius + 20 + math.random() * (WCfg.OceanRadius - WCfg.IslandRadius - 20)
	local depth  = BrCfg.MinDepth - math.random() * (math.abs(BrCfg.MaxDepth) - math.abs(BrCfg.MinDepth))
	local pos    = Vector3.new(math.cos(angle) * radius, depth, math.sin(angle) * radius)

	local brainData = BrainrotData.GetRandom(depth)
	local model     = buildPlaceholderModel(brainData)

	spawnIdCounter = spawnIdCounter + 1
	local instanceName = brainData.Id .. "_" .. spawnIdCounter
	model.Name   = instanceName
	model.PrimaryPart.CFrame = CFrame.new(pos)
	model.Parent = spawnFolder

	activeSpawns[instanceName] = {
		data     = brainData,
		position = pos,
		model    = model,
	}
	spawnCount = spawnCount + 1

	-- Notificar a todos los clientes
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

	-- Validar distancia
	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local dist = (root.Position - entry.position).Magnitude
	if dist > BrCfg.CollectRadius * 2 then  -- margen generoso para latencia
		return
	end

	-- Dar brainrot al jugador
	local brainData = entry.data
	if PlayerDataService then
		PlayerDataService.AddBrainrot(player, brainData.Id)

		-- Dar monedas según rareza
		local coinKey = "PerBrainrot" .. brainData.Rarity
		local coins   = GameConfig.Coins[coinKey] or GameConfig.Coins.PerBrainrotCommon
		PlayerDataService.AddCoins(player, coins)
	end

	-- Notificar al cliente que recogió
	RemoteSetup.GetEvent("BrainrotCollected"):FireClient(player, brainData)

	-- Notificación visual
	local rarityInfo = BrainrotData.Rarities[brainData.Rarity]
	RemoteSetup.GetEvent("ShowNotification"):FireClient(
		player,
		"¡Conseguiste " .. brainData.Name .. "!",
		rarityInfo and rarityInfo.Color or Color3.new(1,1,1),
		3
	)

	removeBrainrot(instanceName, true)
end)

-- ══════════════════════════════════════════
--  RADAR (enviar posiciones cercanas si el jugador tiene radar activo)
-- ══════════════════════════════════════════

task.spawn(function()
	while true do
		task.wait(2)
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			if not char then continue end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then continue end

			-- Solo si tiene radar activo (verificar via PlayerDataService)
			local pdata = PlayerDataService and PlayerDataService.Get(player)
			if not (pdata and pdata.radarUntil and os.time() < pdata.radarUntil) then continue end

			local nearby = {}
			for name, entry in pairs(activeSpawns) do
				local dist = (root.Position - entry.position).Magnitude
				if dist < 80 then
					table.insert(nearby, { pos = entry.position, id = entry.data.Id })
				end
			end
			RemoteSetup.GetEvent("RadarUpdate"):FireClient(player, nearby)
		end
	end
end)

-- RemoteFunction: GetBrainrotSpawns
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
--  SPAWN INICIAL Y LOOP DE MANTENIMIENTO
-- ══════════════════════════════════════════

-- Spawn inicial
for i = 1, BrCfg.MaxSpawned do
	task.spawn(spawnBrainrot)
	task.wait(0.05)
end

-- Mantener cantidad máxima
task.spawn(function()
	while true do
		task.wait(5)
		while spawnCount < BrCfg.MaxSpawned do
			spawnBrainrot()
			task.wait(0.1)
		end
	end
end)
