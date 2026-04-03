-- BrainrotData.lua
-- Datos de todos los brainrots coleccionables
-- Coloca en: ReplicatedStorage/BrainrotData

local BrainrotData = {}

-- Raridades y sus colores de borde en el display
BrainrotData.Rarities = {
	Common    = { Name = "Común",     Color = Color3.fromRGB(180, 180, 180), Weight = 45, Glow = Color3.fromRGB(200,200,200) },
	Uncommon  = { Name = "Poco Común",Color = Color3.fromRGB(50, 200, 50),  Weight = 25, Glow = Color3.fromRGB(0,255,0)     },
	Rare      = { Name = "Raro",      Color = Color3.fromRGB(50, 100, 255), Weight = 15, Glow = Color3.fromRGB(0,100,255)   },
	Epic      = { Name = "Épico",     Color = Color3.fromRGB(180, 50, 255), Weight = 8,  Glow = Color3.fromRGB(150,0,255)   },
	Legendary = { Name = "Legendario",Color = Color3.fromRGB(255, 200, 0),  Weight = 4,  Glow = Color3.fromRGB(255,220,0)   },
	Mythic    = { Name = "Mítico",    Color = Color3.fromRGB(255, 50, 50),  Weight = 2,  Glow = Color3.fromRGB(255,0,0)     },
	Secret    = { Name = "Secreto",   Color = Color3.fromRGB(0, 255, 255),  Weight = 1,  Glow = Color3.fromRGB(0,255,200)   },
}

-- Lista de todos los brainrots
-- ModelId: asset ID del modelo en Roblox (usa placeholder 0, reemplaza con tus assets)
BrainrotData.List = {
	-- ──── COMUNES ────
	{
		Id       = "skibidi_toilet",
		Name     = "Skibidi Toilet",
		Rarity   = "Common",
		Desc     = "¡Una cabeza saliendo de un inodoro! El OG de los brainrots.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(2, 3, 2),
		BgColor  = Color3.fromRGB(200, 220, 255),
		Sounds   = {"skibidi", "toilet flush"},
		SpawnWeight = 45,
	},
	{
		Id       = "sigma_cat",
		Name     = "Sigma Cat",
		Rarity   = "Common",
		Desc     = "El gato más sigma de todo el océano.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(2, 2, 2),
		BgColor  = Color3.fromRGB(220, 200, 255),
		SpawnWeight = 40,
	},
	{
		Id       = "npc_brain",
		Name     = "NPC Brain",
		Rarity   = "Common",
		Desc     = "Solo sigue el script. No tiene pensamientos propios.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(2, 2.5, 2),
		BgColor  = Color3.fromRGB(200, 255, 200),
		SpawnWeight = 38,
	},
	{
		Id       = "ohio_rat",
		Name     = "Ohio Rat",
		Rarity   = "Common",
		Desc     = "Solo en Ohio encontrarías algo así bajo el mar.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(1.5, 1.5, 1.5),
		BgColor  = Color3.fromRGB(255, 240, 200),
		SpawnWeight = 35,
	},

	-- ──── POCO COMUNES ────
	{
		Id       = "rizz_lord",
		Name     = "Rizz Lord",
		Rarity   = "Uncommon",
		Desc     = "Tiene tanto rizz que los tiburones lo evitan.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(2, 3.5, 2),
		BgColor  = Color3.fromRGB(200, 255, 220),
		SpawnWeight = 25,
	},
	{
		Id       = "fanum_tax",
		Name     = "Fanum Tax",
		Rarity   = "Uncommon",
		Desc     = "Ya te cobró el 20% de tus monedas. Ni cuenta te diste.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(2, 3, 2),
		BgColor  = Color3.fromRGB(255, 220, 180),
		SpawnWeight = 22,
	},
	{
		Id       = "brainrot_fish",
		Name     = "Brainrot Fish",
		Rarity   = "Uncommon",
		Desc     = "Un pez que absorbió demasiado internet.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(3, 1.5, 2),
		BgColor  = Color3.fromRGB(180, 240, 255),
		SpawnWeight = 20,
	},

	-- ──── RAROS ────
	{
		Id       = "gyatt_crab",
		Name     = "Gyatt Crab",
		Rarity   = "Rare",
		Desc     = "Un cangrejo con actitud. GYAATTTT.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(3, 2, 3),
		BgColor  = Color3.fromRGB(255, 180, 180),
		SpawnWeight = 15,
	},
	{
		Id       = "sus_octopus",
		Name     = "Sussy Octopus",
		Rarity   = "Rare",
		Desc     = "Muy sospechoso. ¿Por qué tiene 8 brazos? IMPOSTHOR.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(3, 2.5, 3),
		BgColor  = Color3.fromRGB(200, 150, 255),
		SpawnWeight = 12,
	},
	{
		Id       = "mewing_shark",
		Name     = "Mewing Shark",
		Rarity   = "Rare",
		Desc     = "Un tiburón que meawea constantemente. Ni se mueve.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(4, 2, 2),
		BgColor  = Color3.fromRGB(150, 220, 255),
		SpawnWeight = 10,
	},

	-- ──── ÉPICOS ────
	{
		Id       = "delulu_dolphin",
		Name     = "Delulu Dolphin",
		Rarity   = "Epic",
		Desc     = "Convencido de que puede volar. Mucho delulu, poco solulu.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(4, 3, 2.5),
		BgColor  = Color3.fromRGB(220, 180, 255),
		SpawnWeight = 8,
	},
	{
		Id       = "ohio_boss",
		Name     = "Ohio Final Boss",
		Rarity   = "Epic",
		Desc     = "El jefe final de Ohio. Solo existe en las profundidades.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(4, 4, 4),
		BgColor  = Color3.fromRGB(255, 200, 100),
		SpawnWeight = 6,
	},

	-- ──── LEGENDARIOS ────
	{
		Id       = "ultra_rizz",
		Name     = "Ultra Rizz God",
		Rarity   = "Legendary",
		Desc     = "Máximo rizz desbloqueado. Los tiburones le piden autógrafo.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(4, 5, 4),
		BgColor  = Color3.fromRGB(255, 240, 100),
		SpawnWeight = 4,
	},
	{
		Id       = "sigma_king",
		Name     = "Sigma King",
		Rarity   = "Legendary",
		Desc     = "El rey del fondo del mar. No sigue a nadie.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(5, 5, 5),
		BgColor  = Color3.fromRGB(200, 255, 200),
		SpawnWeight = 3,
	},

	-- ──── MÍTICOS ────
	{
		Id       = "brainrot_god",
		Name     = "Brainrot God",
		Rarity   = "Mythic",
		Desc     = "La forma máxima del brainrot. Surgió del fondo del océano.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(6, 7, 6),
		BgColor  = Color3.fromRGB(255, 100, 100),
		SpawnWeight = 2,
	},

	-- ──── SECRETO ────
	{
		Id       = "skibidi_prime",
		Name     = "Skibidi Prime",
		Rarity   = "Secret",
		Desc     = "Nadie sabe cómo llegó aquí. Solo aparece en las noches de Roblox.",
		ModelId  = "rbxassetid://0",
		Size     = Vector3.new(7, 8, 7),
		BgColor  = Color3.fromRGB(0, 255, 255),
		SpawnWeight = 1,
		SecretDepth = -80,  -- solo aparece muy profundo
	},
}

-- Función auxiliar: obtener datos de un brainrot por ID
function BrainrotData.GetById(id)
	for _, data in ipairs(BrainrotData.List) do
		if data.Id == id then
			return data
		end
	end
	return nil
end

-- Función auxiliar: seleccionar brainrot aleatorio por peso
function BrainrotData.GetRandom(depth)
	depth = depth or -20
	local pool = {}
	local totalWeight = 0

	for _, data in ipairs(BrainrotData.List) do
		-- El secreto solo aparece muy profundo
		if data.SecretDepth and depth > data.SecretDepth then
			continue
		end
		local weight = data.SpawnWeight
		-- Más profundidad = más rareza
		if depth < -50 then
			local rarity = BrainrotData.Rarities[data.Rarity]
			if rarity and (data.Rarity == "Epic" or data.Rarity == "Legendary" or data.Rarity == "Mythic") then
				weight = weight * 2
			end
		end
		table.insert(pool, { data = data, weight = weight })
		totalWeight = totalWeight + weight
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, entry in ipairs(pool) do
		cumulative = cumulative + entry.weight
		if roll <= cumulative then
			return entry.data
		end
	end
	return pool[1].data
end

return BrainrotData
