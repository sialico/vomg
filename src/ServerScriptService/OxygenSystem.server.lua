-- OxygenSystem.server.lua
-- Gestiona el oxígeno de cada jugador bajo el agua
-- Coloca en: ServerScriptService/OxygenSystem

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")

local RemoteSetup        = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig         = require(ReplicatedStorage:WaitForChild("GameConfig"))
local PlayerDataService  -- se asignará después (evita ciclo)

-- Carga diferida para evitar dependencias circulares
task.defer(function()
	PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
end)

local WATER_Y     = GameConfig.World.WaterSurface
local OxyCfg      = GameConfig.Oxygen
local playerOxygen = {}   -- { [userId] = { amount, max, underwater, infiniteUntil } }

local UpdateOxygen  = RemoteSetup.GetEvent("UpdateOxygen")
local OxygenWarning = RemoteSetup.GetEvent("OxygenWarning")

-- ══════════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════════

local function isUnderwater(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	return root.Position.Y < WATER_Y
end

local function fireUpdate(player, state)
	UpdateOxygen:FireClient(player, state.amount, state.max)
end

-- ══════════════════════════════════════════
--  INICIALIZAR JUGADOR
-- ══════════════════════════════════════════

local function initPlayer(player)
	local data = PlayerDataService and PlayerDataService.Get(player)
	playerOxygen[player.UserId] = {
		amount        = data and data.oxygen or OxyCfg.StartAmount,
		max           = data and data.oxygenMax or OxyCfg.MaxAmount,
		underwater    = false,
		infiniteUntil = data and data.oxygenInfiniteUntil or 0,
		warningFired  = false,
		criticalFired = false,
	}
end

-- ══════════════════════════════════════════
--  LOOP PRINCIPAL (tick cada 0.5s)
-- ══════════════════════════════════════════

task.spawn(function()
	while true do
		task.wait(0.5)

		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			if not char then continue end
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then continue end

			local state = playerOxygen[player.UserId]
			if not state then continue end

			local underwater = isUnderwater(char)
			state.underwater = underwater

			-- ¿Tiene oxígeno infinito activo?
			local isInfinite = os.time() < (state.infiniteUntil or 0)

			if underwater and not isInfinite then
				-- Drenar oxígeno
				state.amount = math.max(0, state.amount - OxyCfg.DrainRate * 0.5)

				-- Alertas
				if state.amount <= OxyCfg.CriticalThreshold and not state.criticalFired then
					state.criticalFired = true
					state.warningFired  = true
					OxygenWarning:FireClient(player, "critical")
				elseif state.amount <= OxyCfg.WarningThreshold and not state.warningFired then
					state.warningFired = true
					OxygenWarning:FireClient(player, "warn")
				end

				-- Ahogamiento
				if state.amount <= 0 then
					OxygenWarning:FireClient(player, "drowning")
					humanoid:TakeDamage(OxyCfg.DrowningDamage * 0.5)
				end

			elseif not underwater then
				-- Recuperar oxígeno en la superficie
				if state.amount < state.max then
					state.amount = math.min(state.max, state.amount + OxyCfg.SurfaceRefillRate * 0.5)
					-- Resetear advertencias al recargarse
					if state.amount > OxyCfg.WarningThreshold then
						state.warningFired  = false
						state.criticalFired = false
					end
				end
			end

			fireUpdate(player, state)

			-- Persistir en data del jugador
			if PlayerDataService then
				local pdata = PlayerDataService.Get(player)
				if pdata then
					pdata.oxygen = state.amount
				end
			end
		end
	end
end)

-- ══════════════════════════════════════════
--  API PÚBLICA
-- ══════════════════════════════════════════

local OxygenSystem = {}

function OxygenSystem.GetState(player)
	return playerOxygen[player.UserId]
end

function OxygenSystem.Refill(player, amount)
	local state = playerOxygen[player.UserId]
	if not state then return end

	if amount == -1 then
		-- Oxígeno infinito por 1 hora
		state.infiniteUntil = os.time() + 3600
		state.amount = state.max
	else
		state.amount = math.min(state.max, state.amount + amount)
	end

	state.warningFired  = false
	state.criticalFired = false
	fireUpdate(player, state)
	RemoteSetup.GetEvent("OxygenRefilled"):FireClient(player)
end

function OxygenSystem.IsUnderwater(player)
	local state = playerOxygen[player.UserId]
	return state and state.underwater or false
end

-- ══════════════════════════════════════════
--  EVENTOS DE JUGADORES
-- ══════════════════════════════════════════

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		initPlayer(player)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	playerOxygen[player.UserId] = nil
end)

return OxygenSystem
