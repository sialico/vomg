-- GameManager.server.lua
-- Script principal del servidor. Inicializa todos los sistemas y gestiona el mundo.
-- DEBE ser el primero en ejecutarse. Coloca en: ServerScriptService/GameManager
-- (Roblox ejecuta Scripts en ServerScriptService en orden alfabético;
--  puedes renombrarlo a "00_GameManager" para asegurar que corra primero)

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")

-- ── 1. INICIALIZAR REMOTES (siempre primero) ──
local RemoteSetup = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
RemoteSetup.Init()

-- ── 2. CARGAR CONFIGURACIÓN ──
local GameConfig   = require(ReplicatedStorage:WaitForChild("GameConfig"))
local BrainrotData = require(ReplicatedStorage:WaitForChild("BrainrotData"))

print("[GameManager] ✅ Brainrot Island iniciando...")

-- ══════════════════════════════════════════
--  CONFIGURACIÓN DEL MUNDO (Lighting / Atmosphere)
-- ══════════════════════════════════════════

Lighting.Ambient         = Color3.fromRGB(80, 120, 180)
Lighting.OutdoorAmbient  = Color3.fromRGB(100, 150, 200)
Lighting.Brightness      = 1.5
Lighting.ClockTime       = 14   -- tarde, luz bonita
Lighting.FogStart        = 0
Lighting.FogEnd          = 300
Lighting.FogColor        = Color3.fromRGB(50, 100, 160)

-- Atmosphere bajo el agua (se controla desde el cliente por profundidad)
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
atmosphere.Density        = 0.4
atmosphere.Offset         = 0.1
atmosphere.Color          = Color3.fromRGB(80, 140, 200)
atmosphere.Glare          = 0.2
atmosphere.Haze           = 0.5

-- ══════════════════════════════════════════
--  CONSTRUCCIÓN DE LA ISLA Y EL OCÉANO
-- ══════════════════════════════════════════

local function buildWorld()
	local worldFolder = Instance.new("Folder")
	worldFolder.Name   = "World"
	worldFolder.Parent = Workspace

	-- ── ISLA PRINCIPAL ──
	local island = Instance.new("Part")
	island.Name      = "Island"
	island.Size      = Vector3.new(
		GameConfig.World.IslandRadius * 2,
		8,
		GameConfig.World.IslandRadius * 2
	)
	island.Position  = Vector3.new(0, -4, 0)
	island.BrickColor = BrickColor.new("Bright green")
	island.Material  = Enum.Material.Grass
	island.Anchored  = true
	island.Shape     = Enum.PartType.Cylinder  -- forma circular aproximada
	island.Parent    = worldFolder

	-- Playa (anillo de arena alrededor)
	local beach = Instance.new("Part")
	beach.Name   = "Beach"
	beach.Size   = Vector3.new(GameConfig.World.IslandRadius * 2 + 40, 3, GameConfig.World.IslandRadius * 2 + 40)
	beach.Position = Vector3.new(0, -5.5, 0)
	beach.BrickColor = BrickColor.new("Bright yellow")
	beach.Material = Enum.Material.Sand
	beach.Anchored  = true
	beach.Shape    = Enum.PartType.Cylinder
	beach.Parent   = worldFolder

	-- Fondo del océano
	local seaFloor = Instance.new("Part")
	seaFloor.Name   = "SeaFloor"
	seaFloor.Size   = Vector3.new(GameConfig.World.OceanRadius * 2, 10, GameConfig.World.OceanRadius * 2)
	seaFloor.Position = Vector3.new(0, -70, 0)
	seaFloor.BrickColor = BrickColor.new("Sand yellow")
	seaFloor.Material = Enum.Material.Sand
	seaFloor.Anchored  = true
	seaFloor.Parent    = worldFolder

	-- Agua (parte visible)
	local water = Instance.new("Part")
	water.Name        = "Water"
	water.Size        = Vector3.new(GameConfig.World.OceanRadius * 2, 2, GameConfig.World.OceanRadius * 2)
	water.Position    = Vector3.new(0, -1, 0)
	water.BrickColor  = BrickColor.new("Cyan")
	water.Material    = Enum.Material.Water
	water.Transparency = 0.4
	water.Anchored    = true
	water.CanCollide  = false
	water.Parent      = worldFolder

	-- ── ARRECIFES ──
	for i, reefPos in ipairs(GameConfig.World.ReefPositions) do
		local reef = Instance.new("Part")
		reef.Name     = "Reef_" .. i
		reef.Size     = Vector3.new(
			20 + math.random() * 15,
			10 + math.random() * 8,
			20 + math.random() * 15
		)
		reef.Position  = reefPos
		reef.BrickColor = BrickColor.new("Medium stone grey")
		reef.Material  = Enum.Material.Rock
		reef.Anchored  = true
		reef.Parent    = worldFolder

		-- Color coral del arrecife
		local coral = Instance.new("Part")
		coral.Size    = reef.Size * 0.6
		coral.Position = reefPos + Vector3.new(0, 3, 0)
		coral.BrickColor = BrickColor.new("Coral")
		coral.Material = Enum.Material.SmoothPlastic
		coral.Anchored  = true
		coral.Parent   = worldFolder

		-- Luz del arrecife
		local light = Instance.new("PointLight")
		light.Color      = Color3.fromRGB(255, 150, 50)
		light.Brightness = 2
		light.Range      = 30
		light.Parent     = coral
	end

	-- ── PEDESTALES DE DISPLAY (Brainrot Base) ──
	-- Se generan en la isla, en un semicírculo
	local baseFolder = Instance.new("Folder")
	baseFolder.Name   = "BrainrotBases"
	baseFolder.Parent = worldFolder

	-- Estos son pedestales GLOBALES de demostración
	-- Los pedestales personales se crean cuando el jugador se une
	-- (ver función spawnPlayerBase abajo)

	print("[GameManager] 🌍 Mundo construido")
	return worldFolder
end

-- ══════════════════════════════════════════
--  BASE PERSONAL DEL JUGADOR (Brainrot Display)
-- ══════════════════════════════════════════

local playerBases = {}  -- { [userId] = folder con pedestales }

local function spawnPlayerBase(player)
	-- Esperar a que el personaje esté listo
	local char = player.Character or player.CharacterAdded:Wait()
	local root = char:WaitForChild("HumanoidRootPart")

	-- Asignar posición única en la isla
	local playerIndex = #Players:GetPlayers()
	local angle = (playerIndex / 20) * math.pi * 2   -- máx 20 jugadores en isla
	local radius = GameConfig.World.IslandRadius * 0.6
	local baseX  = math.cos(angle) * radius
	local baseZ  = math.sin(angle) * radius

	local baseFolder = Instance.new("Folder")
	baseFolder.Name   = "Base_" .. player.UserId
	baseFolder.Parent = Workspace:WaitForChild("World"):WaitForChild("BrainrotBases")

	-- Plataforma de la base
	local platform = Instance.new("Part")
	platform.Name   = "Platform"
	platform.Size   = Vector3.new(18, 0.5, 12)
	platform.Position = Vector3.new(baseX, 1, baseZ)
	platform.BrickColor = BrickColor.new("Bright blue")
	platform.Material = Enum.Material.Neon
	platform.Anchored  = true
	platform.Parent   = baseFolder

	-- Label con nombre del jugador
	local nameGui = Instance.new("BillboardGui")
	nameGui.Size        = UDim2.new(0, 200, 0, 50)
	nameGui.StudsOffset = Vector3.new(0, 3, 0)
	nameGui.Parent      = platform

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1,0,1,0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = "🏝 Base de " .. player.DisplayName
	nameLabel.TextColor3 = Color3.new(1, 1, 0)
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextScaled = true
	nameLabel.TextStrokeTransparency = 0
	nameLabel.Parent = nameGui

	-- Crear 9 pedestales
	local slots = {}
	local slotPositions = {
		Vector3.new(-6, 1.5, -3), Vector3.new(0, 1.5, -3), Vector3.new(6, 1.5, -3),
		Vector3.new(-6, 1.5,  0), Vector3.new(0, 1.5,  0), Vector3.new(6, 1.5,  0),
		Vector3.new(-6, 1.5,  3), Vector3.new(0, 1.5,  3), Vector3.new(6, 1.5,  3),
	}

	for i, offset in ipairs(slotPositions) do
		local pedestal = Instance.new("Part")
		pedestal.Name   = "Slot_" .. i
		pedestal.Size   = Vector3.new(2, 1, 2)
		pedestal.Position = platform.Position + offset
		pedestal.Anchored = true

		if i <= GameConfig.Base.StartUnlocked then
			pedestal.BrickColor = BrickColor.new("Bright blue")
			pedestal.Material  = Enum.Material.SmoothPlastic
		else
			pedestal.BrickColor = BrickColor.new("Dark grey")
			pedestal.Material  = Enum.Material.SmoothPlastic
			-- Icono de candado
			local lockGui = Instance.new("BillboardGui")
			lockGui.Size = UDim2.new(0, 60, 0, 60)
			lockGui.StudsOffset = Vector3.new(0, 1.5, 0)
			lockGui.Parent = pedestal
			local lockLabel = Instance.new("TextLabel")
			lockLabel.Size = UDim2.new(1,0,1,0)
			lockLabel.BackgroundTransparency = 1
			lockLabel.Text = "🔒"
			lockLabel.TextScaled = true
			lockLabel.Font = Enum.Font.GothamBold
			lockLabel.Parent = lockGui
		end

		pedestal.Parent = baseFolder
		slots[i] = pedestal
	end

	playerBases[player.UserId] = { folder = baseFolder, slots = slots, platform = platform }
	print("[GameManager] 🏝 Base creada para " .. player.Name)
end

-- ══════════════════════════════════════════
--  EVENTOS DE JUGADORES
-- ══════════════════════════════════════════

Players.PlayerAdded:Connect(function(player)
	print("[GameManager] 👤 Jugador unido: " .. player.Name)

	player.CharacterAdded:Connect(function(char)
		-- Posicionar al jugador en la isla al reaparecer
		local root = char:WaitForChild("HumanoidRootPart")
		root.CFrame = CFrame.new(0, 5, 0)

		-- Crear base si no existe
		if not playerBases[player.UserId] then
			task.spawn(spawnPlayerBase, player)
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	-- Limpiar base al salir
	local base = playerBases[player.UserId]
	if base and base.folder then
		base.folder:Destroy()
	end
	playerBases[player.UserId] = nil
end)

-- ══════════════════════════════════════════
--  INICIAR MUNDO
-- ══════════════════════════════════════════

buildWorld()
print("[GameManager] 🎮 Brainrot Island listo para jugar!")
