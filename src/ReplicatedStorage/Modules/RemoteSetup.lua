-- RemoteSetup.lua
-- Crea y centraliza todos los RemoteEvents y RemoteFunctions
-- Coloca en: ReplicatedStorage/Modules/RemoteSetup
-- Este módulo se llama PRIMERO desde el servidor para inicializar los remotes

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteSetup = {}

-- Nombres de todos los RemoteEvents
local EVENT_NAMES = {
	-- Oxígeno
	"UpdateOxygen",          -- Server → Client: (amount: number, max: number)
	"OxygenWarning",         -- Server → Client: (level: string "warn"|"critical"|"drowning")
	"OxygenRefilled",        -- Server → Client: confirmar recarga

	-- Brainrots
	"CollectBrainrot",       -- Client → Server: (brainrotModelId: string)
	"BrainrotCollected",     -- Server → Client: (brainrotData: table)
	"BrainrotSpawned",       -- Server → Client: (position, brainrotId, modelInstanceName)
	"BrainrotRemoved",       -- Server → Client: (modelInstanceName)
	"UpdateCollection",      -- Server → Client: (collection: table)
	"RadarUpdate",           -- Server → Client: (nearby: {{pos, id}})

	-- Tiburones
	"SharkAlert",            -- Server → Client: ("nearby"|"chasing"|"safe")

	-- Tienda y monedas
	"PurchaseCoinItem",      -- Client → Server: (itemIndex: number)
	"PurchaseResult",        -- Server → Client: (success: bool, msg: string)
	"UpdateCoins",           -- Server → Client: (amount: number)
	"OpenShop",              -- Client → Server: ()

	-- UI
	"ShowNotification",      -- Server → Client: (text, color, duration)
	"PlayerDied",            -- Server → Client: ()
}

-- Nombres de RemoteFunctions
local FUNCTION_NAMES = {
	"GetPlayerData",         -- Client → Server: () → table con todos los datos
	"GetBrainrotSpawns",     -- Client → Server: () → lista de brainrots activos
}

local function getOrCreate(parent, class, name)
	local existing = parent:FindFirstChild(name)
	if existing then return existing end
	local obj = Instance.new(class)
	obj.Name = name
	obj.Parent = parent
	return obj
end

function RemoteSetup.Init()
	local eventsFolder = getOrCreate(ReplicatedStorage, "Folder", "RemoteEvents")
	local funcsFolder  = getOrCreate(ReplicatedStorage, "Folder", "RemoteFunctions")

	for _, name in ipairs(EVENT_NAMES) do
		getOrCreate(eventsFolder, "RemoteEvent", name)
	end
	for _, name in ipairs(FUNCTION_NAMES) do
		getOrCreate(funcsFolder, "RemoteFunction", name)
	end

	return eventsFolder, funcsFolder
end

function RemoteSetup.GetEvent(name)
	return ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild(name)
end

function RemoteSetup.GetFunction(name)
	return ReplicatedStorage:WaitForChild("RemoteFunctions"):WaitForChild(name)
end

return RemoteSetup
