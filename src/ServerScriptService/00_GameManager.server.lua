-- 00_GameManager.server.lua
-- Script principal del servidor. Se ejecuta PRIMERO (orden alfabético "00").
-- Inicializa RemoteEvents, construye el mundo, gestiona jugadores y bases.
-- Coloca en: ServerScriptService  →  renombrar a "00_GameManager" en Studio

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")

-- ── 1. INICIALIZAR REMOTES (siempre antes que cualquier otro script) ──
local RemoteSetup = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
RemoteSetup.Init()

-- ── 2. CARGAR CONFIGURACIÓN ──
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

print("[00_GameManager] ✅ Brainrot Island iniciando...")

-- ══════════════════════════════════════════
--  LIGHTING Y ATMÓSFERA
-- ══════════════════════════════════════════

Lighting.Ambient        = Color3.fromRGB(120, 160, 210)
Lighting.OutdoorAmbient = Color3.fromRGB(140, 180, 220)
Lighting.Brightness     = 2
Lighting.ClockTime      = 14
Lighting.FogStart       = 200
Lighting.FogEnd         = 600
Lighting.FogColor       = Color3.fromRGB(150, 200, 240)

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	or Instance.new("Atmosphere", Lighting)
atmosphere.Density  = 0.3
atmosphere.Offset   = 0.05
atmosphere.Color    = Color3.fromRGB(120, 180, 220)
atmosphere.Glare    = 0.1
atmosphere.Haze     = 0.2

-- ══════════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════════

local function makePart(parent, name, size, pos, color, material, shape, transparency, canCollide)
	local p = Instance.new("Part")
	p.Name         = name
	p.Size         = size
	p.CFrame       = CFrame.new(pos)
	p.Color        = color
	p.Material     = material or Enum.Material.SmoothPlastic
	p.Shape        = shape or Enum.PartType.Block
	p.Transparency = transparency or 0
	p.CanCollide   = canCollide == nil and true or canCollide
	p.Anchored     = true
	p.CastShadow   = true
	p.Parent       = parent
	return p
end

-- ══════════════════════════════════════════
--  CONSTRUCCIÓN DEL MUNDO
--
--  Sistema de coordenadas Y (WaterSurface = 0):
--    +10  tope del hill central   (spawn seguro)
--    + 6  tope de la isla media
--    + 3  tope de la isla base
--      0  WaterSurface
--    - 2  tope de la playa        (orilla / línea del agua)
--    -10  inicio zona submarina
--    -60  brainrots máx profundidad
--    -70  fondo del mar
-- ══════════════════════════════════════════

local worldFolder  -- se crea en buildWorld(), accesible globalmente

local function buildWorld()
	worldFolder = Instance.new("Folder")
	worldFolder.Name   = "World"
	worldFolder.Parent = Workspace

	local R   = GameConfig.World.IslandRadius   -- 120
	local OR  = GameConfig.World.OceanRadius    -- 500

	-- ── GEOMETRÍA DE LA ISLA ──────────────────────────────────────────

	-- 1. Hill central: tope a Y=10
	local hill = Instance.new("Part")
	hill.Name      = "IslandHill"
	hill.Size      = Vector3.new(90, 14, 90)   -- diámetro 90 → radio 45
	hill.CFrame    = CFrame.new(0, 3, 0)        -- centro Y=3 → tope Y=10
	hill.Color     = Color3.fromRGB(80, 150, 60)
	hill.Material  = Enum.Material.Grass
	hill.Shape     = Enum.PartType.Cylinder
	hill.Anchored  = true
	hill.Parent    = worldFolder

	-- 2. Isla media: tope a Y=6
	local midIsland = Instance.new("Part")
	midIsland.Name     = "IslandMid"
	midIsland.Size     = Vector3.new(170, 10, 170)  -- diámetro 170 → radio 85
	midIsland.CFrame   = CFrame.new(0, 1, 0)        -- centro Y=1 → tope Y=6
	midIsland.Color    = Color3.fromRGB(90, 160, 65)
	midIsland.Material = Enum.Material.Grass
	midIsland.Shape    = Enum.PartType.Cylinder
	midIsland.Anchored = true
	midIsland.Parent   = worldFolder

	-- 3. Isla base: tope a Y=3
	local baseIsland = Instance.new("Part")
	baseIsland.Name     = "IslandBase"
	baseIsland.Size     = Vector3.new(240, 8, 240)  -- diámetro 240 → radio 120
	baseIsland.CFrame   = CFrame.new(0, -1, 0)      -- centro Y=-1 → tope Y=3
	baseIsland.Color    = Color3.fromRGB(95, 165, 70)
	baseIsland.Material = Enum.Material.Grass
	baseIsland.Shape    = Enum.PartType.Cylinder
	baseIsland.Anchored = true
	baseIsland.Parent   = worldFolder

	-- 4. Playa: tope a Y=-1 (justo debajo del agua en los bordes)
	local beach = Instance.new("Part")
	beach.Name     = "Beach"
	beach.Size     = Vector3.new(290, 4, 290)   -- diámetro 290 → radio 145
	beach.CFrame   = CFrame.new(0, -3, 0)       -- centro Y=-3 → tope Y=-1
	beach.Color    = Color3.fromRGB(240, 215, 140)
	beach.Material = Enum.Material.Sand
	beach.Shape    = Enum.PartType.Cylinder
	beach.Anchored = true
	beach.Parent   = worldFolder

	-- 5. Fondo del mar
	local seaFloor = Instance.new("Part")
	seaFloor.Name     = "SeaFloor"
	seaFloor.Size     = Vector3.new(OR * 2, 10, OR * 2)
	seaFloor.CFrame   = CFrame.new(0, -75, 0)
	seaFloor.Color    = Color3.fromRGB(190, 165, 100)
	seaFloor.Material = Enum.Material.Sand
	seaFloor.Shape    = Enum.PartType.Cylinder
	seaFloor.Anchored = true
	seaFloor.Parent   = worldFolder

	-- 6. Agua visible (semi-transparente)
	local water = Instance.new("Part")
	water.Name         = "Water"
	water.Size         = Vector3.new(OR * 2, 2, OR * 2)
	water.CFrame       = CFrame.new(0, -1, 0)   -- de Y=-2 a Y=0 → superficie en Y=0
	water.Color        = Color3.fromRGB(40, 120, 200)
	water.Material     = Enum.Material.Water
	water.Transparency = 0.35
	water.Anchored     = true
	water.CanCollide   = false
	water.Shape        = Enum.PartType.Cylinder
	water.Parent       = worldFolder

	-- 7. Rocas costeras (20 rocas alrededor de la playa)
	local rng = Random.new()
	for i = 1, 20 do
		local angle  = (i / 20) * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
		local radius = 130 + rng:NextNumber(-8, 12)
		local px = math.cos(angle) * radius
		local pz = math.sin(angle) * radius
		local py = rng:NextNumber(-1, 2)
		local sz = rng:NextNumber(2, 6)

		local rock = Instance.new("Part")
		rock.Name     = "CoastalRock_" .. i
		rock.Size     = Vector3.new(sz, sz * 0.7, sz * 0.9)
		rock.CFrame   = CFrame.new(px, py, pz)
			* CFrame.Angles(rng:NextNumber(0, 0.4), rng:NextNumber(0, math.pi * 2), 0)
		rock.Color    = Color3.fromRGB(130, 120, 110)
		rock.Material = Enum.Material.Rock
		rock.Anchored = true
		rock.Parent   = worldFolder
	end

	-- 8. Arrecifes submarinos (de GameConfig)
	for i, reefPos in ipairs(GameConfig.World.ReefPositions) do
		local rng2 = Random.new(i * 17)
		local reefW = 18 + rng2:NextNumber(0, 14)
		local reefH = 10 + rng2:NextNumber(0, 8)

		local reef = Instance.new("Part")
		reef.Name     = "Reef_" .. i
		reef.Size     = Vector3.new(reefW, reefH, reefW * 0.9)
		reef.CFrame   = CFrame.new(reefPos)
			* CFrame.Angles(0, rng2:NextNumber(0, math.pi * 2), 0)
		reef.Color    = Color3.fromRGB(110, 100, 95)
		reef.Material = Enum.Material.Rock
		reef.Anchored = true
		reef.Parent   = worldFolder

		-- Capa de coral encima del arrecife
		local coral = Instance.new("Part")
		coral.Name     = "ReefCoral_" .. i
		coral.Size     = Vector3.new(reefW * 0.7, 3, reefW * 0.6)
		coral.CFrame   = CFrame.new(reefPos + Vector3.new(0, reefH / 2 + 1, 0))
		coral.Color    = Color3.fromRGB(230, 90, 60)
		coral.Material = Enum.Material.SmoothPlastic
		coral.Anchored = true
		coral.CanCollide = false
		coral.Parent   = worldFolder

		local coralLight = Instance.new("PointLight")
		coralLight.Color      = Color3.fromRGB(255, 140, 60)
		coralLight.Brightness = 2
		coralLight.Range      = 25
		coralLight.Parent     = coral
	end

	-- ── MUELLE / DOCK DE SPAWN ────────────────────────────────────────
	-- Plataforma principal del muelle (el jugador aparece aquí)
	local dockFolder = Instance.new("Folder")
	dockFolder.Name   = "Dock"
	dockFolder.Parent = worldFolder

	-- Tablones del muelle (saliendo en dirección +Z desde la isla)
	local dockSegments = {
		{pos = Vector3.new(0,  0, 125),  size = Vector3.new(12, 1, 10)},
		{pos = Vector3.new(0, -0.3, 135), size = Vector3.new(12, 0.8, 10)},
		{pos = Vector3.new(0, -0.7, 145), size = Vector3.new(12, 0.8, 10)},
		{pos = Vector3.new(0, -1,   155), size = Vector3.new(12, 0.8, 10)},
		{pos = Vector3.new(0, -1.2, 163), size = Vector3.new(12, 0.8, 8)},
	}
	for idx, seg in ipairs(dockSegments) do
		local plank = makePart(dockFolder, "DockPlank_"..idx,
			seg.size, seg.pos,
			Color3.fromRGB(140, 95, 50), Enum.Material.Wood)
	end

	-- Postes del muelle
	local polePositions = {
		Vector3.new(-5,  -3, 128), Vector3.new(5,  -3, 128),
		Vector3.new(-5,  -4, 140), Vector3.new(5,  -4, 140),
		Vector3.new(-5,  -4, 152), Vector3.new(5,  -4, 152),
		Vector3.new(-5,  -4, 162), Vector3.new(5,  -4, 162),
	}
	for _, ppos in ipairs(polePositions) do
		local pole = makePart(dockFolder, "DockPole",
			Vector3.new(0.8, 7, 0.8), ppos,
			Color3.fromRGB(110, 70, 30), Enum.Material.Wood)
	end

	-- Barandillas
	for side = -1, 1, 2 do
		local rail = makePart(dockFolder, "DockRail",
			Vector3.new(0.4, 0.6, 44), Vector3.new(side * 6, 0.5, 145),
			Color3.fromRGB(120, 80, 40), Enum.Material.Wood)
	end

	-- Señal del muelle (Billboard)
	local signPart = makePart(dockFolder, "DockSign",
		Vector3.new(0.3, 2, 2), Vector3.new(0, 1.5, 123),
		Color3.fromRGB(140, 95, 50), Enum.Material.Wood)
	local signGui = Instance.new("BillboardGui")
	signGui.Size        = UDim2.new(0, 200, 0, 60)
	signGui.StudsOffset = Vector3.new(0, 2, 0)
	signGui.Parent      = signPart
	local signLabel = Instance.new("TextLabel")
	signLabel.Size                = UDim2.new(1,0,1,0)
	signLabel.BackgroundColor3    = Color3.fromRGB(200, 160, 80)
	signLabel.BackgroundTransparency = 0.2
	signLabel.Text                = "🌊  BRAINROT ISLAND"
	signLabel.TextColor3          = Color3.fromRGB(50, 20, 5)
	signLabel.Font                = Enum.Font.GothamBold
	signLabel.TextScaled          = true
	signLabel.Parent              = signGui

	-- ── CARPETA DE BASES ─────────────────────────────────────────────
	local baseFolder = Instance.new("Folder")
	baseFolder.Name   = "BrainrotBases"
	baseFolder.Parent = worldFolder

	print("[00_GameManager] 🌍 Mundo construido")
	return worldFolder
end

-- ══════════════════════════════════════════
--  PEDESTAL DE DISPLAY — 2 NIVELES + 4 COLUMNAS
-- ══════════════════════════════════════════
--  Estructura (alturas relativas desde basePos.Y):
--    Nivel 1 base:   0   → +0.8  (plataforma de piedra)
--    Columnas:      +0.8 → +3.3  (4 columnas, una por esquina)
--    Nivel 2 top:   +3.3 → +3.7  (plataforma de display)
--  Total: ~3.7 studs de altura

local function buildDisplayPedestal(parent, centerPos, unlocked)
	local stoneColor   = Color3.fromRGB(160, 148, 128)
	local activeColor  = Color3.fromRGB(80, 160, 220)
	local lockedColor  = Color3.fromRGB(60, 58, 55)
	local topColor     = unlocked and activeColor or lockedColor

	local baseY = centerPos.Y

	-- Nivel 1: plataforma base
	local lvl1 = makePart(parent, "PedestalBase",
		Vector3.new(3.5, 0.8, 3.5),
		Vector3.new(centerPos.X, baseY + 0.4, centerPos.Z),
		stoneColor, Enum.Material.SmoothPlastic)

	-- 4 columnas (esquinas: ±1.2, ±1.2)
	local colOffsets = {
		Vector3.new( 1.2, 0,  1.2),
		Vector3.new(-1.2, 0,  1.2),
		Vector3.new( 1.2, 0, -1.2),
		Vector3.new(-1.2, 0, -1.2),
	}
	for _, offset in ipairs(colOffsets) do
		local col = makePart(parent, "PedestalCol",
			Vector3.new(0.45, 2.5, 0.45),
			Vector3.new(
				centerPos.X + offset.X,
				baseY + 0.8 + 1.25,    -- base 0.8 + media columna 1.25
				centerPos.Z + offset.Z
			),
			stoneColor, Enum.Material.SmoothPlastic)
		-- Capitel pequeño encima de cada columna
		local cap = makePart(parent, "PedestalCap",
			Vector3.new(0.65, 0.25, 0.65),
			Vector3.new(
				centerPos.X + offset.X,
				baseY + 0.8 + 2.5 + 0.125,
				centerPos.Z + offset.Z
			),
			stoneColor, Enum.Material.SmoothPlastic)
	end

	-- Nivel 2: plataforma de display (encima de las columnas)
	local lvl2 = makePart(parent, "PedestalTop",
		Vector3.new(3.0, 0.4, 3.0),
		Vector3.new(centerPos.X, baseY + 0.8 + 2.5 + 0.2, centerPos.Z),
		topColor, Enum.Material.SmoothPlastic)

	-- Borde Neon suave para slots activos
	if unlocked then
		local glow = makePart(parent, "PedestalGlow",
			Vector3.new(3.1, 0.08, 3.1),
			Vector3.new(centerPos.X, baseY + 0.8 + 2.5 + 0.44, centerPos.Z),
			activeColor, Enum.Material.Neon, nil, 0.5, false)
	end

	-- Billboard de candado para slots bloqueados
	if not unlocked then
		local lockGui = Instance.new("BillboardGui")
		lockGui.Size        = UDim2.new(0, 60, 0, 60)
		lockGui.StudsOffset = Vector3.new(0, 2.5, 0)
		lockGui.Parent      = lvl2
		local lockLabel = Instance.new("TextLabel")
		lockLabel.Size                    = UDim2.new(1,0,1,0)
		lockLabel.BackgroundTransparency  = 1
		lockLabel.Text                    = "🔒"
		lockLabel.TextScaled              = true
		lockLabel.Font                    = Enum.Font.GothamBold
		lockLabel.Parent                  = lockGui
	end

	-- Devolver la parte de display (nivel 2) como referencia del slot
	return lvl2
end

-- ══════════════════════════════════════════
--  BASE PERSONAL DEL JUGADOR
-- ══════════════════════════════════════════

local playerBases = {}

local function spawnPlayerBase(player)
	local char = player.Character or player.CharacterAdded:Wait()
	char:WaitForChild("HumanoidRootPart")

	-- Posición en la isla asignada por índice del jugador
	local playerIndex = 0
	for i, p in ipairs(Players:GetPlayers()) do
		if p == player then playerIndex = i; break end
	end

	local angle  = ((playerIndex - 1) / 20) * math.pi * 2
	local radius = GameConfig.World.IslandRadius * 0.5   -- 60 studs del centro
	local baseX  = math.cos(angle) * radius
	local baseZ  = math.sin(angle) * radius
	local baseY  = 3   -- sobre la isla base (tope Y=3)

	-- Carpeta de la base
	local basesFolder = worldFolder:FindFirstChild("BrainrotBases")
		or Workspace:WaitForChild("World"):WaitForChild("BrainrotBases")

	local folder = Instance.new("Folder")
	folder.Name   = "Base_" .. player.UserId
	folder.Parent = basesFolder

	-- Plataforma de la base (suelo del altar)
	local platform = makePart(folder, "Platform",
		Vector3.new(20, 0.5, 16),
		Vector3.new(baseX, baseY - 0.25, baseZ),
		Color3.fromRGB(170, 155, 130), Enum.Material.SmoothPlastic)

	-- Escalón de entrada
	makePart(folder, "PlatformStep",
		Vector3.new(6, 0.3, 3),
		Vector3.new(baseX, baseY - 0.05, baseZ + 9),
		Color3.fromRGB(150, 138, 115), Enum.Material.SmoothPlastic)

	-- Label con nombre del jugador
	local nameGui = Instance.new("BillboardGui")
	nameGui.Size        = UDim2.new(0, 220, 0, 55)
	nameGui.StudsOffset = Vector3.new(0, 4, 0)
	nameGui.Parent      = platform

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size                   = UDim2.new(1,0,1,0)
	nameLabel.BackgroundColor3       = Color3.fromRGB(30, 20, 5)
	nameLabel.BackgroundTransparency = 0.3
	nameLabel.Text                   = "🏝  Base de " .. player.DisplayName
	nameLabel.TextColor3             = Color3.fromRGB(255, 220, 80)
	nameLabel.Font                   = Enum.Font.GothamBold
	nameLabel.TextScaled             = true
	nameLabel.TextStrokeTransparency = 0
	nameLabel.Parent                 = nameGui

	-- 9 pedestales en 3×3 sobre la plataforma
	local slots = {}
	local slotGridX = {-6, 0, 6}
	local slotGridZ = {-4, 0, 4}
	local slotIndex = 0

	for _, gz in ipairs(slotGridZ) do
		for _, gx in ipairs(slotGridX) do
			slotIndex = slotIndex + 1
			local unlocked = slotIndex <= GameConfig.Base.StartUnlocked
			local centerPos = Vector3.new(baseX + gx, baseY, baseZ + gz)
			local topPart = buildDisplayPedestal(folder, centerPos, unlocked)
			slots[slotIndex] = topPart
		end
	end

	playerBases[player.UserId] = { folder = folder, slots = slots, platform = platform }
	print("[00_GameManager] 🏛 Base creada para " .. player.Name)
end

-- ══════════════════════════════════════════
--  EVENTOS DE JUGADORES
-- ══════════════════════════════════════════

Players.PlayerAdded:Connect(function(player)
	print("[00_GameManager] 👤 Jugador unido: " .. player.Name)

	player.CharacterAdded:Connect(function(char)
		-- Spawn en el muelle (Z≈125, bien sobre la isla)
		local root = char:WaitForChild("HumanoidRootPart")
		task.wait(0.1)
		root.CFrame = CFrame.new(0, 12, 125)

		if not playerBases[player.UserId] then
			task.spawn(spawnPlayerBase, player)
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	local base = playerBases[player.UserId]
	if base and base.folder then
		base.folder:Destroy()
	end
	playerBases[player.UserId] = nil
end)

-- ══════════════════════════════════════════
--  ARRANQUE
-- ══════════════════════════════════════════

buildWorld()
print("[00_GameManager] 🎮 Brainrot Island listo para jugar!")
