-- WorldBuilder.server.lua
-- Generación procedural de detalles visuales del mundo submarino
-- (coral, algas, burbujas, particulas)
-- Coloca en: ServerScriptService/WorldBuilder

local Workspace     = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- Esperar a que el GameManager construya el mundo base
local worldFolder
for i = 1, 30 do
	worldFolder = Workspace:FindFirstChild("World")
	if worldFolder then break end
	task.wait(0.5)
end

if not worldFolder then
	worldFolder = Instance.new("Folder")
	worldFolder.Name   = "World"
	worldFolder.Parent = Workspace
end

local underwaterFolder = Instance.new("Folder")
underwaterFolder.Name   = "UnderwaterDetails"
underwaterFolder.Parent = worldFolder

-- ══════════════════════════════════════════
--  HELPER: POSICIÓN ALEATORIA EN EL OCÉANO
-- ══════════════════════════════════════════

local function randomOceanPos(minR, maxR, minY, maxY)
	local angle  = math.random() * math.pi * 2
	local radius = minR + math.random() * (maxR - minR)
	local y      = minY + math.random() * (maxY - minY)
	return Vector3.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
end

-- ══════════════════════════════════════════
--  CORAL COLORIDO
-- ══════════════════════════════════════════

local coralColors = {
	BrickColor.new("Coral"),
	BrickColor.new("Hot pink"),
	BrickColor.new("Bright orange"),
	BrickColor.new("Lime green"),
	BrickColor.new("Cyan"),
	BrickColor.new("Magenta"),
}

local function spawnCoral(pos)
	local base = Instance.new("Part")
	base.Size     = Vector3.new(0.8, 2 + math.random() * 3, 0.8)
	base.Position = pos
	base.BrickColor = coralColors[math.random(#coralColors)]
	base.Material = Enum.Material.SmoothPlastic
	base.Anchored  = true
	base.CanCollide = false
	base.Parent    = underwaterFolder

	-- Ramas
	for j = 1, math.random(2, 5) do
		local branch = Instance.new("Part")
		local angle2 = math.random() * math.pi * 2
		local len    = 0.5 + math.random() * 1.5
		branch.Size     = Vector3.new(0.4, len, 0.4)
		branch.Position = pos + Vector3.new(
			math.cos(angle2) * 0.8,
			base.Size.Y * 0.5 + len * 0.3,
			math.sin(angle2) * 0.8
		)
		branch.BrickColor = coralColors[math.random(#coralColors)]
		branch.Material = Enum.Material.SmoothPlastic
		branch.Anchored  = true
		branch.CanCollide = false
		branch.Parent    = underwaterFolder

		-- Luz de coral
		if math.random() < 0.3 then
			local light = Instance.new("PointLight")
			light.Color      = branch.BrickColor.Color
			light.Brightness = 1.5
			light.Range      = 10
			light.Parent     = branch
		end
	end
end

-- Generar corales
for i = 1, 80 do
	local pos = randomOceanPos(
		GameConfig.World.IslandRadius + 10,
		GameConfig.World.OceanRadius - 20,
		-68, -20
	)
	task.spawn(spawnCoral, pos)
	task.wait(0.02)
end

-- ══════════════════════════════════════════
--  ALGAS
-- ══════════════════════════════════════════

for i = 1, 60 do
	local pos = randomOceanPos(
		GameConfig.World.IslandRadius + 5,
		GameConfig.World.OceanRadius - 30,
		-68, -65
	)

	local algaeHeight = 3 + math.random() * 8
	local algae = Instance.new("Part")
	algae.Size     = Vector3.new(0.5, algaeHeight, 0.5)
	algae.Position = pos + Vector3.new(0, algaeHeight / 2, 0)
	algae.BrickColor = BrickColor.new("Bright green")
	algae.Material = Enum.Material.Grass
	algae.Anchored  = true
	algae.CanCollide = false
	algae.Parent    = underwaterFolder

	task.wait(0.02)
end

-- ══════════════════════════════════════════
--  ROCAS DECORATIVAS
-- ══════════════════════════════════════════

for i = 1, 40 do
	local pos = randomOceanPos(
		GameConfig.World.IslandRadius + 5,
		GameConfig.World.OceanRadius - 30,
		-70, -60
	)

	local rock = Instance.new("Part")
	rock.Size     = Vector3.new(
		2 + math.random() * 5,
		1 + math.random() * 3,
		2 + math.random() * 5
	)
	rock.Position = pos
	rock.BrickColor = BrickColor.new("Medium stone grey")
	rock.Material = Enum.Material.Rock
	rock.Anchored  = true
	rock.CFrame    = CFrame.new(pos) * CFrame.Angles(
		math.random() * 0.5,
		math.random() * math.pi * 2,
		math.random() * 0.5
	)
	rock.Parent    = underwaterFolder

	task.wait(0.01)
end

-- ══════════════════════════════════════════
--  BURBUJAS AMBIENTALES (ParticleEmitter en el fondo)
-- ══════════════════════════════════════════

for i = 1, 15 do
	local pos = randomOceanPos(
		GameConfig.World.IslandRadius + 20,
		GameConfig.World.OceanRadius - 50,
		-65, -60
	)

	local bubblePart = Instance.new("Part")
	bubblePart.Size     = Vector3.new(1, 1, 1)
	bubblePart.Position = pos
	bubblePart.Anchored  = true
	bubblePart.CanCollide = false
	bubblePart.Transparency = 1
	bubblePart.Parent    = underwaterFolder

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color        = ColorSequence.new(Color3.fromRGB(150, 220, 255))
	emitter.LightEmission = 0.5
	emitter.Size         = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 0.5),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Speed        = NumberRange.new(3, 8)
	emitter.SpreadAngle  = Vector2.new(20, 20)
	emitter.Lifetime     = NumberRange.new(4, 8)
	emitter.Rate         = 3
	emitter.RotSpeed     = NumberRange.new(-30, 30)
	emitter.VelocityInheritance = 0
	emitter.Parent       = bubblePart

	task.wait(0.05)
end

print("[WorldBuilder] ✅ Detalles submarinos generados")
