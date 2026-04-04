-- SwimmingController.client.lua
-- Movimiento bajo el agua: flotabilidad neutra, buceo, límites de profundidad.
-- Coloca en: StarterPlayer → StarterCharacterScripts → renombrar a "SwimmingController"

local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local player    = Players.LocalPlayer
local character = script.Parent
local humanoid  = character:WaitForChild("Humanoid")
local rootPart  = character:WaitForChild("HumanoidRootPart")
local camera    = workspace.CurrentCamera

local WATER_Y       = GameConfig.World.WaterSurface   -- 0
local SWIM_SPEED    = 18
local NORMAL_SPEED  = 16
local DIVE_FORCE    = -50   -- N, hacia abajo
local RISE_FORCE    = 65    -- N, hacia arriba
local NEUTRAL_BUOY  = 0.35  -- fracción de la gravedad que se compensa

-- ══════════════════════════════════════════
--  CONFIGURACIÓN INICIAL DEL HUMANOID
-- ══════════════════════════════════════════

humanoid.WalkSpeed  = NORMAL_SPEED
humanoid.JumpPower  = 50
humanoid.AutoRotate = true

-- ══════════════════════════════════════════
--  ATTACHMENT Y VECTORFORCE
--  FIX: usar FindFirstChild + fallback; eliminar LinearVelocity inútil
-- ══════════════════════════════════════════

local rootAttachment = rootPart:FindFirstChild("RootAttachment")
if not rootAttachment then
	rootAttachment = Instance.new("Attachment")
	rootAttachment.Name   = "RootAttachment"
	rootAttachment.Parent = rootPart
end

local bodyForce = Instance.new("VectorForce")
bodyForce.Force       = Vector3.new(0, 0, 0)
bodyForce.RelativeTo  = Enum.ActuatorRelativeTo.World
bodyForce.Attachment0 = rootAttachment
bodyForce.Parent      = rootPart

-- ══════════════════════════════════════════
--  ESTADO
-- ══════════════════════════════════════════

local isUnderwater   = false
local lastUnderwater = false

-- ══════════════════════════════════════════
--  LOOP PRINCIPAL
-- ══════════════════════════════════════════

RunService.Heartbeat:Connect(function()
	if not rootPart.Parent then return end

	local pos = rootPart.Position
	isUnderwater = pos.Y < WATER_Y

	-- ── Transición agua ↔ superficie ──
	if isUnderwater ~= lastUnderwater then
		if isUnderwater then
			humanoid.WalkSpeed = SWIM_SPEED
			humanoid.JumpPower = 0
		else
			humanoid.WalkSpeed = NORMAL_SPEED
			humanoid.JumpPower = 50
			bodyForce.Force    = Vector3.new(0, 0, 0)
		end
		lastUnderwater = isUnderwater
	end

	if not isUnderwater then return end

	-- ── FIX: obtener masa real del personaje ──
	local mass = character:GetMass()
	if mass == 0 then mass = 15 end   -- fallback seguro

	-- ── Teclas de buceo ──
	local goDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
		or (UserInputService:IsKeyDown(Enum.KeyCode.S)
		    and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift))

	local goUp = UserInputService:IsKeyDown(Enum.KeyCode.Space)
		or (UserInputService:IsKeyDown(Enum.KeyCode.W)
		    and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift))

	local vertForce
	if goDown then
		vertForce = DIVE_FORCE * mass
	elseif goUp then
		vertForce = RISE_FORCE * mass
	else
		-- Flotabilidad neutra: compensa parcialmente la gravedad
		vertForce = workspace.Gravity * NEUTRAL_BUOY * mass
	end

	-- Límite inferior (fondo del mar)
	if pos.Y < GameConfig.Brainrots.MaxDepth - 5 then
		vertForce = workspace.Gravity * 2 * mass   -- empuja hacia arriba
	end

	bodyForce.Force = Vector3.new(0, vertForce, 0)

	-- ── Orientar personaje en dirección de movimiento horizontal ──
	local moveDir = humanoid.MoveDirection
	if moveDir.Magnitude > 0.1 then
		local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
		if flatDir.Magnitude > 0.05 then
			local targetCF = CFrame.lookAt(pos, pos + flatDir)
			rootPart.CFrame = rootPart.CFrame:Lerp(targetCF, 0.12)
		end
	end
end)

-- ══════════════════════════════════════════
--  ESTADO DE HUMANOID BAJO EL AGUA
-- ══════════════════════════════════════════

humanoid.StateChanged:Connect(function(_, new)
	if isUnderwater then
		if new == Enum.HumanoidStateType.Jumping then
			humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
		end
	end
end)
