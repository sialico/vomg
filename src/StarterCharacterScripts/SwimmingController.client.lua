-- SwimmingController.client.lua
-- Mejora el movimiento bajo el agua: nado fluido, física de buceo
-- Coloca en: StarterCharacterScripts/SwimmingController

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local player    = Players.LocalPlayer
local character = script.Parent
local humanoid  = character:WaitForChild("Humanoid")
local rootPart  = character:WaitForChild("HumanoidRootPart")
local camera    = workspace.CurrentCamera

local WATER_Y   = GameConfig.World.WaterSurface
local SWIM_SPEED = 18
local NORMAL_SPEED = 16
local DIVE_FORCE  = -30
local RISE_FORCE  = 25

-- ══════════════════════════════════════════
--  CONFIGURACIÓN DEL HUMANOID
-- ══════════════════════════════════════════

humanoid.WalkSpeed     = NORMAL_SPEED
humanoid.JumpPower     = 50
humanoid.AutoRotate    = true

-- ══════════════════════════════════════════
--  ESTADO
-- ══════════════════════════════════════════

local isUnderwater = false
local isSwimming   = false
local swimVelocity = Instance.new("LinearVelocity")
swimVelocity.MaxForce    = 0
swimVelocity.Attachment0 = rootPart:WaitForChild("RootAttachment") or (function()
	local att = Instance.new("Attachment")
	att.Parent = rootPart
	return att
end)()
swimVelocity.Parent = rootPart

-- Fuerza para flotar/hundirse
local bodyForce = Instance.new("VectorForce")
bodyForce.Force       = Vector3.new(0, 0, 0)
bodyForce.RelativeTo  = Enum.ActuatorRelativeTo.World
bodyForce.Attachment0 = swimVelocity.Attachment0
bodyForce.Parent      = rootPart

-- ══════════════════════════════════════════
--  DETECCIÓN AGUA / SUPERFICIE
-- ══════════════════════════════════════════

local lastUnderwater = false

RunService.Heartbeat:Connect(function(dt)
	local pos = rootPart.Position
	isUnderwater = pos.Y < WATER_Y

	-- Transición al agua
	if isUnderwater ~= lastUnderwater then
		if isUnderwater then
			-- Entrar al agua
			humanoid.WalkSpeed = SWIM_SPEED
			humanoid.JumpPower = 0  -- no saltar bajo el agua
			isSwimming = true
		else
			-- Salir del agua
			humanoid.WalkSpeed = NORMAL_SPEED
			humanoid.JumpPower = 50
			isSwimming = false
			bodyForce.Force = Vector3.new(0, 0, 0)
		end
		lastUnderwater = isUnderwater
	end

	if not isUnderwater then return end

	-- ── NATACIÓN 3D ──
	-- El jugador puede nadar hacia donde apunta la cámara
	local camDir = camera.CFrame.LookVector

	-- Teclas de buceo
	local goDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
		or UserInputService:IsKeyDown(Enum.KeyCode.S) and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
	local goUp   = UserInputService:IsKeyDown(Enum.KeyCode.Space)
		or UserInputService:IsKeyDown(Enum.KeyCode.W) and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)

	local verticalForce = 0
	if goDown then
		verticalForce = DIVE_FORCE * humanoid.MassWeight
	elseif goUp then
		verticalForce = RISE_FORCE * humanoid.MassWeight
	else
		-- Flotabilidad neutra (compensar gravedad a medias)
		verticalForce = workspace.Gravity * 0.3 * humanoid.MassWeight
	end

	bodyForce.Force = Vector3.new(0, verticalForce, 0)

	-- Orientar personaje en dirección de la cámara cuando se mueve
	local moveDir = humanoid.MoveDirection
	if moveDir.Magnitude > 0.1 then
		local targetCFrame = CFrame.lookAt(pos, pos + Vector3.new(moveDir.X, 0, moveDir.Z))
		rootPart.CFrame = rootPart.CFrame:Lerp(targetCFrame, 0.1)
	end

	-- Límite de profundidad (el fondo)
	if pos.Y < GameConfig.Brainrots.MaxDepth - 5 then
		bodyForce.Force = Vector3.new(0, workspace.Gravity * 2 * humanoid.MassWeight, 0)
	end
end)

-- ══════════════════════════════════════════
--  ANIMACIÓN DE BUCEO
-- (usa la animación de natación por defecto de Roblox si existe)
-- ══════════════════════════════════════════

-- Aplicar estado de natación al humanoid
humanoid.StateChanged:Connect(function(old, new)
	if isUnderwater then
		if new == Enum.HumanoidStateType.Jumping then
			humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
		end
	end
end)

-- Buceo con rueda del ratón o pulsando teclas
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if not isUnderwater then return end
end)
