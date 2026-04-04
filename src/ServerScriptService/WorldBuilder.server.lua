-- WorldBuilder.server.lua
-- Genera detalles visuales del mundo: props de superficie y decoración submarina.
-- Se ejecuta DESPUÉS de 00_GameManager (orden alfabético "W" > "0").
-- Coloca en: ServerScriptService → renombrar a "WorldBuilder" en Studio

local Workspace         = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- Esperar a que GameManager construya la carpeta World
local worldFolder
for _ = 1, 60 do
	worldFolder = Workspace:FindFirstChild("World")
	if worldFolder then break end
	task.wait(0.5)
end
if not worldFolder then
	worldFolder = Instance.new("Folder")
	worldFolder.Name   = "World"
	worldFolder.Parent = Workspace
end

local surfaceFolder   = Instance.new("Folder")
surfaceFolder.Name    = "SurfaceDetails"
surfaceFolder.Parent  = worldFolder

local underwaterFolder = Instance.new("Folder")
underwaterFolder.Name   = "UnderwaterDetails"
underwaterFolder.Parent = worldFolder

-- ══════════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════════

local rng = Random.new()

local function rndOceanPos(minR, maxR, minY, maxY)
	local a = rng:NextNumber() * math.pi * 2
	local r = minR + rng:NextNumber() * (maxR - minR)
	local y = minY + rng:NextNumber() * (maxY - minY)
	return Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
end

-- Generar Y en la superficie de la isla según distancia al centro
-- (interpolación burda que sigue el relieve: hill→mid→base→beach)
local function islandSurfaceY(radius)
	if radius < 45 then
		-- Zona central (hill): Y de 5 a 10
		return 10 - (radius / 45) * 5
	elseif radius < 85 then
		-- Zona media: Y de 4 a 6
		return 6 - ((radius - 45) / 40) * 2
	elseif radius < 120 then
		-- Zona base: Y de 1 to 3
		return 3 - ((radius - 85) / 35) * 2
	else
		-- Playa: Y de -1 to 0
		return -0.5
	end
end

local function makePart(parent, name, size, pos, color, material, canCollide, transparency)
	local p = Instance.new("Part")
	p.Name         = name
	p.Size         = size
	p.CFrame       = CFrame.new(pos)
	p.Color        = color
	p.Material     = material or Enum.Material.SmoothPlastic
	p.Anchored     = true
	p.CanCollide   = canCollide == nil and true or canCollide
	p.Transparency = transparency or 0
	p.CastShadow   = true
	p.Parent       = parent
	return p
end

-- ══════════════════════════════════════════
--  SUPERFICIE: PALMERAS
-- ══════════════════════════════════════════

local function spawnPalm(pos)
	local folder = Instance.new("Folder")
	folder.Name   = "Palm"
	folder.Parent = surfaceFolder

	local trunkH = 6 + rng:NextNumber() * 4
	local tilt   = CFrame.Angles(
		rng:NextNumber(-0.12, 0.12),
		rng:NextNumber(0, math.pi * 2),
		rng:NextNumber(-0.10, 0.10)
	)

	-- Tronco (Cylinder)
	local trunk = Instance.new("Part")
	trunk.Name     = "Trunk"
	trunk.Size     = Vector3.new(0.9, trunkH, 0.9)
	trunk.CFrame   = CFrame.new(pos + Vector3.new(0, trunkH / 2, 0)) * tilt
	trunk.Color    = Color3.fromRGB(130, 88, 40)
	trunk.Material = Enum.Material.Wood
	trunk.Shape    = Enum.PartType.Cylinder
	trunk.Anchored = true
	trunk.Parent   = folder

	-- Copa (Sphere verde oscuro)
	local canopy = Instance.new("Part")
	canopy.Name     = "Canopy"
	canopy.Size     = Vector3.new(5.5, 3.5, 5.5)
	canopy.CFrame   = CFrame.new(pos + Vector3.new(0, trunkH + 1.2, 0))
	canopy.Color    = Color3.fromRGB(40, 130, 50)
	canopy.Material = Enum.Material.Grass
	canopy.Shape    = Enum.PartType.Ball
	canopy.Anchored = true
	canopy.CanCollide = false
	canopy.Parent   = folder

	-- Cocos (2-3 esferas pequeñas debajo de la copa)
	for c = 1, math.random(2, 3) do
		local ca = rng:NextNumber() * math.pi * 2
		local coco = Instance.new("Part")
		coco.Name     = "Coco"
		coco.Size     = Vector3.new(0.7, 0.7, 0.7)
		coco.CFrame   = CFrame.new(
			pos + Vector3.new(
				math.cos(ca) * 1.2,
				trunkH - 0.5,
				math.sin(ca) * 1.2
			)
		)
		coco.Color    = Color3.fromRGB(110, 70, 25)
		coco.Material = Enum.Material.SmoothPlastic
		coco.Shape    = Enum.PartType.Ball
		coco.Anchored = true
		coco.CanCollide = false
		coco.Parent   = folder
	end
end

-- 25 palmeras distribuidas en la isla
for i = 1, 25 do
	local angle  = rng:NextNumber() * math.pi * 2
	local radius = 35 + rng:NextNumber() * 80   -- r=35..115 (dentro de la isla)
	local px = math.cos(angle) * radius
	local pz = math.sin(angle) * radius
	local py = islandSurfaceY(radius)
	task.spawn(spawnPalm, Vector3.new(px, py, pz))
	task.wait(0.02)
end

-- ══════════════════════════════════════════
--  SUPERFICIE: SOMBRILLAS DE PLAYA
-- ══════════════════════════════════════════

local umbrellaColors = {
	Color3.fromRGB(230, 60, 60),
	Color3.fromRGB(255, 180, 0),
	Color3.fromRGB(50, 180, 230),
	Color3.fromRGB(80, 200, 80),
	Color3.fromRGB(220, 80, 200),
	Color3.fromRGB(255, 130, 30),
}

local function spawnUmbrella(pos)
	local folder = Instance.new("Folder")
	folder.Name   = "Umbrella"
	folder.Parent = surfaceFolder

	local clr = umbrellaColors[math.random(#umbrellaColors)]

	-- Palo
	local pole = makePart(folder, "Pole",
		Vector3.new(0.22, 5, 0.22), pos + Vector3.new(0, 2.5, 0),
		Color3.fromRGB(220, 200, 160), Enum.Material.Wood)

	-- Canopy (disco plano inclinado)
	local canopy = Instance.new("Part")
	canopy.Name     = "Canopy"
	canopy.Size     = Vector3.new(6, 0.4, 6)
	canopy.CFrame   = CFrame.new(pos + Vector3.new(0, 5.2, 0))
		* CFrame.Angles(rng:NextNumber(-0.15, 0.15), rng:NextNumber(0, math.pi * 2), 0)
	canopy.Color    = clr
	canopy.Material = Enum.Material.Fabric
	canopy.Shape    = Enum.PartType.Cylinder
	canopy.Anchored = true
	canopy.CanCollide = false
	canopy.Parent   = folder

	-- Franja blanca (cilindro ligeramente más pequeño y blanco, ligero offset)
	local stripe = Instance.new("Part")
	stripe.Name   = "Stripe"
	stripe.Size   = Vector3.new(5.5, 0.45, 5.5)
	stripe.CFrame = canopy.CFrame * CFrame.new(0, 0.05, 0)
		* CFrame.Angles(0, math.pi / 6, 0)
	stripe.Color   = Color3.fromRGB(255, 255, 255)
	stripe.Material = Enum.Material.Fabric
	stripe.Shape   = Enum.PartType.Cylinder
	stripe.Transparency = 0.5
	stripe.Anchored = true
	stripe.CanCollide = false
	stripe.Parent   = folder
end

-- 8 sombrillas en la playa (r=115..140)
for i = 1, 8 do
	local angle  = (i / 8) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
	local radius = 115 + rng:NextNumber() * 20
	local px = math.cos(angle) * radius
	local pz = math.sin(angle) * radius
	task.spawn(spawnUmbrella, Vector3.new(px, -0.5, pz))
	task.wait(0.02)
end

-- ══════════════════════════════════════════
--  SUPERFICIE: TOALLAS
-- ══════════════════════════════════════════

local towelColors = {
	Color3.fromRGB(200, 50, 50),
	Color3.fromRGB(50, 130, 220),
	Color3.fromRGB(220, 200, 50),
	Color3.fromRGB(150, 50, 200),
	Color3.fromRGB(50, 180, 130),
}

for i = 1, 12 do
	local angle  = rng:NextNumber() * math.pi * 2
	local radius = 110 + rng:NextNumber() * 28
	local px     = math.cos(angle) * radius
	local pz     = math.sin(angle) * radius
	local towel  = makePart(surfaceFolder, "Towel_" .. i,
		Vector3.new(3, 0.15, 5),
		Vector3.new(px, -0.85, pz),
		towelColors[math.random(#towelColors)],
		Enum.Material.Fabric, false)
	towel.CFrame = CFrame.new(px, -0.85, pz)
		* CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	task.wait(0.01)
end

-- ══════════════════════════════════════════
--  SUPERFICIE: MESAS
-- ══════════════════════════════════════════

local function spawnTable(pos)
	local folder = Instance.new("Folder")
	folder.Name   = "BeachTable"
	folder.Parent = surfaceFolder

	-- Tablero
	makePart(folder, "Top", Vector3.new(3, 0.25, 2),
		pos + Vector3.new(0, 2, 0),
		Color3.fromRGB(200, 160, 90), Enum.Material.Wood)
	-- 4 patas
	for _, off in ipairs({
		Vector3.new( 1.1, 0,  0.7),
		Vector3.new(-1.1, 0,  0.7),
		Vector3.new( 1.1, 0, -0.7),
		Vector3.new(-1.1, 0, -0.7),
	}) do
		makePart(folder, "Leg",
			Vector3.new(0.2, 2, 0.2),
			pos + off + Vector3.new(0, 1, 0),
			Color3.fromRGB(160, 120, 60), Enum.Material.Wood)
	end

	-- Coco o vaso encima
	if math.random() > 0.5 then
		makePart(folder, "Cup",
			Vector3.new(0.5, 0.7, 0.5),
			pos + Vector3.new(rng:NextNumber(-0.5, 0.5), 2.45, rng:NextNumber(-0.3, 0.3)),
			Color3.fromRGB(255, 220, 80), Enum.Material.SmoothPlastic)
	end
end

for i = 1, 4 do
	local angle  = (i / 4) * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
	local radius = 108 + rng:NextNumber() * 18
	local px = math.cos(angle) * radius
	local pz = math.sin(angle) * radius
	task.spawn(spawnTable, Vector3.new(px, -1, pz))
	task.wait(0.02)
end

-- ══════════════════════════════════════════
--  SUPERFICIE: PELOTAS DE PLAYA
-- ══════════════════════════════════════════

local ballColors = {
	Color3.fromRGB(255, 60, 60),
	Color3.fromRGB(255, 200, 0),
	Color3.fromRGB(50, 200, 255),
	Color3.fromRGB(80, 230, 80),
	Color3.fromRGB(200, 50, 220),
}
for i = 1, 8 do
	local angle  = rng:NextNumber() * math.pi * 2
	local radius = 105 + rng:NextNumber() * 35
	local px     = math.cos(angle) * radius
	local pz     = math.sin(angle) * radius
	local ball   = makePart(surfaceFolder, "BeachBall_" .. i,
		Vector3.new(1.3, 1.3, 1.3),
		Vector3.new(px, -0.5, pz),
		ballColors[math.random(#ballColors)],
		Enum.Material.SmoothPlastic, false)
	ball.Shape = Enum.PartType.Ball
	task.wait(0.01)
end

-- ══════════════════════════════════════════
--  SUPERFICIE: ARCOS DE PIEDRA COSTEROS
-- ══════════════════════════════════════════

local function buildStoneArch(pos, rotY, parent)
	local folder = Instance.new("Folder")
	folder.Name   = "StoneArch"
	folder.Parent = parent or surfaceFolder

	local rot = CFrame.Angles(0, rotY, 0)

	local function archPart(size, offset, color)
		local p = Instance.new("Part")
		p.Size     = size
		p.CFrame   = CFrame.new(pos) * rot * CFrame.new(offset)
		p.Color    = color or Color3.fromRGB(140, 130, 115)
		p.Material = Enum.Material.Rock
		p.Anchored = true
		p.Parent   = folder
		return p
	end

	archPart(Vector3.new(2, 8, 2),  Vector3.new(-3, 4, 0))   -- pilar izq
	archPart(Vector3.new(2, 8, 2),  Vector3.new( 3, 4, 0))   -- pilar der
	archPart(Vector3.new(8, 2, 2),  Vector3.new( 0, 9, 0))   -- dintel
end

-- 2 arcos costeros en la orilla de la isla
buildStoneArch(Vector3.new(100, 0, 60),  math.rad(30))
buildStoneArch(Vector3.new(-90, 0, -80), math.rad(130))

-- ══════════════════════════════════════════
--  SUBMARINO: CORAL COLORIDO
-- ══════════════════════════════════════════

local coralColors = {
	Color3.fromRGB(230, 80, 60),
	Color3.fromRGB(255, 120, 180),
	Color3.fromRGB(255, 160, 40),
	Color3.fromRGB(60, 220, 130),
	Color3.fromRGB(60, 200, 240),
	Color3.fromRGB(200, 60, 220),
}

local function spawnCoral(pos)
	local folder = Instance.new("Folder")
	folder.Name   = "Coral"
	folder.Parent = underwaterFolder

	local baseH = 1.5 + rng:NextNumber() * 3.5
	local clr   = coralColors[math.random(#coralColors)]

	local base = makePart(folder, "CoralBase",
		Vector3.new(0.8, baseH, 0.8), pos + Vector3.new(0, baseH / 2, 0),
		clr, Enum.Material.SmoothPlastic, false)

	-- Ramas
	for _ = 1, math.random(2, 5) do
		local a2 = rng:NextNumber() * math.pi * 2
		local len = 0.5 + rng:NextNumber() * 1.5
		local branchPos = pos + Vector3.new(
			math.cos(a2) * 0.9,
			baseH * 0.5 + len * 0.3,
			math.sin(a2) * 0.9
		)
		local branch = makePart(folder, "Branch",
			Vector3.new(0.4, len, 0.4), branchPos,
			coralColors[math.random(#coralColors)], Enum.Material.SmoothPlastic, false)

		if rng:NextNumber() < 0.35 then
			local light = Instance.new("PointLight")
			light.Color      = branch.Color
			light.Brightness = 1.5
			light.Range      = 10
			light.Parent     = branch
		end
	end
end

for i = 1, 90 do
	local pos = rndOceanPos(
		GameConfig.World.IslandRadius + 8,
		GameConfig.World.OceanRadius - 30,
		-68, -18
	)
	task.spawn(spawnCoral, pos)
	task.wait(0.018)
end

-- ══════════════════════════════════════════
--  SUBMARINO: ALGAS
-- ══════════════════════════════════════════

for i = 1, 65 do
	local pos = rndOceanPos(
		GameConfig.World.IslandRadius + 5,
		GameConfig.World.OceanRadius - 40,
		-68, -65
	)
	local h = 3 + rng:NextNumber() * 9
	local algae = makePart(underwaterFolder, "Algae_" .. i,
		Vector3.new(0.5, h, 0.5),
		pos + Vector3.new(0, h / 2, 0),
		Color3.fromRGB(30, 160, 60), Enum.Material.Grass, false)
	task.wait(0.018)
end

-- ══════════════════════════════════════════
--  SUBMARINO: ROCAS
-- ══════════════════════════════════════════

for i = 1, 45 do
	local pos = rndOceanPos(
		GameConfig.World.IslandRadius + 5,
		GameConfig.World.OceanRadius - 30,
		-70, -58
	)
	local sz = 2 + rng:NextNumber() * 6
	local rock = Instance.new("Part")
	rock.Name     = "UWRock_" .. i
	rock.Size     = Vector3.new(sz, sz * 0.65, sz * 0.9)
	rock.CFrame   = CFrame.new(pos)
		* CFrame.Angles(rng:NextNumber(0, 0.5), rng:NextNumber(0, math.pi * 2), 0)
	rock.Color    = Color3.fromRGB(100, 92, 85)
	rock.Material = Enum.Material.Rock
	rock.Anchored = true
	rock.Parent   = underwaterFolder
	task.wait(0.01)
end

-- ══════════════════════════════════════════
--  SUBMARINO: RUINAS (ARCOS Y COLUMNAS)
-- ══════════════════════════════════════════

-- Función reutilizada para arcos (igual que superficie pero con colores piedra hundida)
local function buildUnderwaterArch(center, rotY)
	local folder = Instance.new("Folder")
	folder.Name   = "UWArch"
	folder.Parent = underwaterFolder

	local rot     = CFrame.Angles(0, rotY, 0)
	local stoneC  = Color3.fromRGB(100, 92, 80)

	local function ap(size, offset)
		local p = Instance.new("Part")
		p.Size     = size
		p.CFrame   = CFrame.new(center) * rot * CFrame.new(offset)
		p.Color    = stoneC
		p.Material = Enum.Material.Rock
		p.Anchored = true
		p.CanCollide = true
		p.Parent   = folder
		return p
	end

	-- Pilares
	ap(Vector3.new(2.5, 10, 2.5), Vector3.new(-4, 5, 0))
	ap(Vector3.new(2.5, 10, 2.5), Vector3.new( 4, 5, 0))
	-- Dintel
	ap(Vector3.new(11,  2.5, 2.5), Vector3.new( 0, 11, 0))
	-- Bloque caído al lado
	ap(Vector3.new(3, 3, 3), Vector3.new(7, 1.5, 2))

	-- Luz tenue azul en el arco
	local glow = Instance.new("Part")
	glow.Size        = Vector3.new(0.5, 0.5, 0.5)
	glow.CFrame      = CFrame.new(center) * CFrame.new(0, 11.5, 0)
	glow.Transparency = 1
	glow.Anchored    = true
	glow.CanCollide  = false
	glow.Parent      = folder
	local gwLight = Instance.new("PointLight")
	gwLight.Color      = Color3.fromRGB(80, 140, 255)
	gwLight.Brightness = 2
	gwLight.Range      = 30
	gwLight.Parent     = glow
end

-- Arco 1: profundidad media-baja
buildUnderwaterArch(Vector3.new( 90, -15,  70), math.rad(45))
-- Arco 2: profundidad media
buildUnderwaterArch(Vector3.new(-80, -30, -60), math.rad(200))
-- Arco 3: profundidad alta (rareza alta de brainrots)
buildUnderwaterArch(Vector3.new( 60, -50, -90), math.rad(110))

-- Columnas rotas sueltas
local brokenColData = {
	{Vector3.new( 110, -20,  30), 6},
	{Vector3.new(-100, -25, -40), 5},
	{Vector3.new(  70, -35, -70), 7},
	{Vector3.new( -60, -42,  80), 8},
}
for _, d in ipairs(brokenColData) do
	local pos, h = d[1], d[2]
	local col = makePart(underwaterFolder, "BrokenCol",
		Vector3.new(2, h, 2), pos + Vector3.new(0, h/2, 0),
		Color3.fromRGB(110, 100, 88), Enum.Material.Rock)
	-- Trozo caído
	local fallen = makePart(underwaterFolder, "FallenCol",
		Vector3.new(2, h * 0.6, 2),
		pos + Vector3.new(3, h * 0.3 / 2, 2),
		Color3.fromRGB(105, 95, 82), Enum.Material.Rock)
	fallen.CFrame = CFrame.new(pos + Vector3.new(3, h * 0.15, 2))
		* CFrame.Angles(0, 0, math.rad(70))
end

-- Muro parcial con algas
local function buildRuinWall(center, rotY)
	local folder = Instance.new("Folder")
	folder.Name   = "RuinWall"
	folder.Parent = underwaterFolder

	local rot = CFrame.Angles(0, rotY, 0)
	local c   = Color3.fromRGB(108, 98, 85)

	for seg = 0, 3 do
		local intact = seg < 3
		local h = intact and 5 or (2 + rng:NextNumber() * 2)
		local block = Instance.new("Part")
		block.Size     = Vector3.new(3.5, h, 1.5)
		block.CFrame   = CFrame.new(center) * rot
			* CFrame.new(seg * 3.5 - 5, h / 2, 0)
		block.Color    = c
		block.Material = Enum.Material.Rock
		block.Anchored = true
		block.Parent   = folder
	end
end

buildRuinWall(Vector3.new(-70, -22, 90),  math.rad(15))
buildRuinWall(Vector3.new( 80, -38, -80), math.rad(260))

-- ══════════════════════════════════════════
--  SUBMARINO: BURBUJAS AMBIENTALES
-- ══════════════════════════════════════════

for i = 1, 18 do
	local pos = rndOceanPos(
		GameConfig.World.IslandRadius + 20,
		GameConfig.World.OceanRadius - 50,
		-65, -60
	)
	local part = makePart(underwaterFolder, "BubbleEmitter_" .. i,
		Vector3.new(1,1,1), pos,
		Color3.fromRGB(100,180,255), Enum.Material.SmoothPlastic, false, 1)

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color        = ColorSequence.new(Color3.fromRGB(160, 225, 255))
	emitter.LightEmission = 0.5
	emitter.LightInfluence = 0.5
	emitter.Size         = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(1, 0.50),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Speed        = NumberRange.new(3, 9)
	emitter.SpreadAngle  = Vector2.new(15, 15)
	emitter.Lifetime     = NumberRange.new(4, 9)
	emitter.Rate         = 3
	emitter.RotSpeed     = NumberRange.new(-20, 20)
	emitter.Parent       = part
	task.wait(0.04)
end

print("[WorldBuilder] ✅ Mundo decorado (superficie + fondo marino)")
