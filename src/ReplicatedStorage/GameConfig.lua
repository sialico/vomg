-- GameConfig.lua
-- Configuración central del juego Brainrot Island
-- Coloca en: ReplicatedStorage/GameConfig

local GameConfig = {}

-- ══════════════════════════════════════════
--  OXÍGENO
-- ══════════════════════════════════════════
GameConfig.Oxygen = {
	StartAmount        = 120,   -- segundos de oxígeno al inicio (2 minutos)
	MaxAmount          = 120,   -- máximo base sin mejoras
	DrainRate          = 1,     -- oxígeno perdido por segundo bajo el agua
	DrowningDamage     = 5,     -- daño por segundo al quedarse sin oxígeno
	WarningThreshold   = 30,    -- segundos restantes para advertir al jugador
	CriticalThreshold  = 10,    -- segundos para alerta crítica (pantalla roja)
	SurfaceRefillRate  = 20,    -- oxígeno recuperado por segundo en la superficie
}

-- ══════════════════════════════════════════
--  TIBURONES
-- ══════════════════════════════════════════
GameConfig.Sharks = {
	Count              = 5,     -- número de tiburones en el mundo
	DetectRadius       = 30,    -- radio de detección del jugador (studs)
	ChaseSpeed         = 18,    -- velocidad de persecución
	PatrolSpeed        = 8,     -- velocidad de patrulla
	DamageAmount       = 25,    -- daño por mordida
	DamageCooldown     = 2,     -- segundos entre mordidas
	SpawnDepth         = -40,   -- profundidad mínima de aparición
}

-- ══════════════════════════════════════════
--  BRAINROTS
-- ══════════════════════════════════════════
GameConfig.Brainrots = {
	MaxSpawned         = 40,    -- máximo de brainrots en el mundo al mismo tiempo
	RespawnTime        = 30,    -- segundos para que reaparezca uno recogido
	CollectRadius      = 5,     -- radio para poder recoger (studs)
	CollectTime        = 2,     -- segundos de animación de recogida
	MinDepth           = -10,   -- profundidad mínima de spawn
	MaxDepth           = -60,   -- profundidad máxima de spawn
	GlowEnabled        = true,  -- brillan bajo el agua
}

-- ══════════════════════════════════════════
--  MONEDAS
-- ══════════════════════════════════════════
GameConfig.Coins = {
	StartAmount        = 50,
	PerBrainrotCommon  = 5,
	PerBrainrotUncommon = 15,
	PerBrainrotRare    = 40,
	PerBrainrotEpic    = 100,
	PerBrainrotLegendary = 300,
	PerBrainrotMythic  = 1000,
}

-- ══════════════════════════════════════════
--  TIENDA (DevProduct IDs de Roblox)
--  ⚠ REEMPLAZA estos IDs con los reales de tu juego en Roblox
-- ══════════════════════════════════════════
GameConfig.Shop = {
	Products = {
		{
			Id          = 1234560001,   -- ← reemplaza con tu DevProduct ID real
			Name        = "Tanque Pequeño",
			Description = "+5 minutos de oxígeno",
			OxygenBonus = 300,
			Price       = "Robux",
			Icon        = "rbxassetid://0",
		},
		{
			Id          = 1234560002,
			Name        = "Tanque Mediano",
			Description = "+15 minutos de oxígeno",
			OxygenBonus = 900,
			Price       = "Robux",
			Icon        = "rbxassetid://0",
		},
		{
			Id          = 1234560003,
			Name        = "Tanque Mega",
			Description = "¡Oxígeno infinito por 1 hora!",
			OxygenBonus = -1,   -- -1 = infinito temporal
			Duration    = 3600,
			Price       = "Robux",
			Icon        = "rbxassetid://0",
		},
		{
			Id          = 1234560004,
			Name        = "Pack de Monedas (500)",
			Description = "500 monedas del fondo",
			CoinBonus   = 500,
			Price       = "Robux",
			Icon        = "rbxassetid://0",
		},
	},
	CoinProducts = {
		{
			Name        = "Recarga Rápida",
			Description = "+2 minutos de oxígeno",
			OxygenBonus = 120,
			Cost        = 30,  -- monedas
		},
		{
			Name        = "Señuelo Anti-Tiburón",
			Description = "Los tiburones te ignoran 60 segundos",
			SharkImmune = 60,
			Cost        = 50,
		},
		{
			Name        = "Radar de Brainrots",
			Description = "Muestra brainrots cercanos 30 segundos",
			RadarTime   = 30,
			Cost        = 40,
		},
	},
}

-- ══════════════════════════════════════════
--  DISPLAY BASES (pedestales en la isla)
-- ══════════════════════════════════════════
GameConfig.Base = {
	SlotCount          = 9,     -- 9 pedestales por jugador
	UnlockableSlots    = 6,     -- los últimos 6 se desbloquean
	StartUnlocked      = 3,     -- slots desbloqueados desde el inicio
}

-- ══════════════════════════════════════════
--  MUNDO
-- ══════════════════════════════════════════
GameConfig.World = {
	IslandRadius       = 120,   -- radio de la isla (studs)
	OceanRadius        = 500,   -- radio total del océano
	WaterSurface       = 0,     -- Y del nivel del agua
	ReefPositions      = {      -- posiciones de los arrecifes
		Vector3.new(80, -20, 80),
		Vector3.new(-80, -25, 60),
		Vector3.new(60, -30, -90),
		Vector3.new(-70, -20, -70),
		Vector3.new(100, -35, 0),
	},
}

return GameConfig
