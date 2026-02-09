--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Ghost = require(script.Parent.Parent.Classes.Ghost)
local PlacementGui = require(script.Parent.Parent.Classes.UI.PlacementGui)

-- Ajusta las rutas según tu proyecto real
local GridUtil = require(ReplicatedStorage.Modules.Utils.GridUtils)
local PlacementValidator = require(ReplicatedStorage.Modules.Utils.PlacementValidator)
local Network = ReplicatedStorage:WaitForChild("Network")
local RequestPlacement = Network:FindFirstChild("RequestPlacement")
	or Network:WaitForChild("Functions"):WaitForChild("RequestPlacement")

local PlacementController = {}

-- // Types
type Self = {
	Player: Player,
	CurrentGhost: Ghost.Ghost?,
	IsPlacing: boolean,
	UiInstance: PlacementGui.PlacementGui?,
	RaycastParams: RaycastParams,
}

export type PlacementController = Self & typeof(PlacementController)

-- // Attributes
PlacementController.Player = Players.LocalPlayer
PlacementController.CurrentGhost = nil :: Ghost.Ghost?
PlacementController.IsPlacing = false
PlacementController.UiInstance = nil :: PlacementGui.PlacementGui?
PlacementController.RaycastParams = RaycastParams.new()

-- // Helper: Calcular tamaño Bounding Box en el mundo
local function getRotatedSize(part: BasePart): Vector3
	local cf = part.CFrame
	local size = part.Size
	local x = math.abs(cf.RightVector:Dot(Vector3.xAxis)) * size.X
		+ math.abs(cf.UpVector:Dot(Vector3.xAxis)) * size.Y
		+ math.abs(cf.LookVector:Dot(Vector3.xAxis)) * size.Z
	local z = math.abs(cf.RightVector:Dot(Vector3.zAxis)) * size.X
		+ math.abs(cf.UpVector:Dot(Vector3.zAxis)) * size.Y
		+ math.abs(cf.LookVector:Dot(Vector3.zAxis)) * size.Z
	return Vector3.new(x, size.Y, z)
end

-- // Public Methods
function PlacementController.Init(self: PlacementController)
	self.RaycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local playerGui = self.Player:WaitForChild("PlayerGui")
	local screenGui = playerGui:WaitForChild("PlacementGui")
	self.UiInstance = PlacementGui.new(screenGui)

	if self.UiInstance then
		(self.UiInstance :: PlacementGui.PlacementGui).OnItemSelected = function(itemId: string)
			self:EnablePlacement(itemId)
		end
		(self.UiInstance :: PlacementGui.PlacementGui):PopulateList()
	end
	self:_setupInputConnections()
end

function PlacementController.EnablePlacement(self: PlacementController, itemId: string)
	if self.CurrentGhost then
		(self.CurrentGhost :: Ghost.Ghost):Destroy()
		self.CurrentGhost = nil
	end
	local newGhost = Ghost.new(itemId)
	if newGhost then
		self.CurrentGhost = newGhost
		self.IsPlacing = true

		-- Filtro inicial
		local filter = { newGhost.Instance }
		if self.Player.Character then
			table.insert(filter, self.Player.Character)
		end
		self.RaycastParams.FilterDescendantsInstances = filter
	end
end

function PlacementController.DisablePlacement(self: PlacementController)
	if self.CurrentGhost then
		(self.CurrentGhost :: Ghost.Ghost):Destroy()
		self.CurrentGhost = nil
	end
	self.IsPlacing = false
end

-- // Private Methods
function PlacementController._setupInputConnections(self: PlacementController)
	RunService.RenderStepped:Connect(function()
		local currentGhost = self.CurrentGhost
		if self.IsPlacing and currentGhost then
			local mousePos = UserInputService:GetMouseLocation()
			local camera = workspace.CurrentCamera
			if not camera then
				return
			end

			local unitRay = camera:ScreenPointToRay(mousePos.X, mousePos.Y)

			-- Actualizar filtro (IMPORTANTE: para ignorar el fantasma mismo)
			local filter = { currentGhost.Instance }
			if self.Player.Character then
				table.insert(filter, self.Player.Character)
			end
			self.RaycastParams.FilterDescendantsInstances = filter

			local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, self.RaycastParams)

			if result then
				local finalPosition
				local targetPart = result.Instance

				-- 1. Tamaño del Fantasma (Rotado)
				local originalSize = currentGhost.Hitbox.Size
				local isRotated90 = math.abs(currentGhost.RotationY % 180) == 90
				local ghostSize = isRotated90 and Vector3.new(originalSize.Z, originalSize.Y, originalSize.X)
					or originalSize

				-- 2. ¿Es una superficie pegable? (Cualquier Parte válida que no sea el suelo)
				local isPlaceable = targetPart
					and targetPart:IsA("BasePart")
					and targetPart.Name ~= "Baseplate"
					and targetPart ~= workspace.Terrain

				-- 3. LÓGICA HÍBRIDA (GRID + SNAP)
				-- Si chocamos contra una pared (Normal.Y ~ 0), activamos el modo "Pegar"
				if isPlaceable and math.abs(result.Normal.Y) < 0.1 then
					-- A. EJE NORMAL (El de colisión): Calculamos para que se toquen "piel con piel"
					local targetSize = getRotatedSize(targetPart)

					-- Máscara para saber cual es el eje de choque (X=1,0,0 o Z=0,0,1)
					local normalMask = Vector3.new(math.abs(result.Normal.X), 0, math.abs(result.Normal.Z))

					-- Distancia del centro del objetivo al borde + mitad del fantasma
					local touchDist = (targetSize * normalMask) / 2 + (ghostSize * normalMask) / 2
					local touchingPos = targetPart.Position + (result.Normal * (touchDist.X + touchDist.Z))

					-- B. EJE PARALELO (El de deslizamiento): Usamos el Grid basado en donde clickeaste
					-- Esto permite mover el muro a lo largo del otro para hacer esquinas
					local slidingPos = GridUtil.SnapPosition(result.Position, ghostSize)

					-- C. COMBINAR: Usamos la coord de choque en el eje normal, y la del grid en el otro
					finalPosition = (touchingPos * normalMask) + (slidingPos * (Vector3.new(1, 1, 1) - normalMask))

					-- D. ALTURA: Bloqueamos a la altura del objetivo para alinear
					finalPosition = Vector3.new(finalPosition.X, targetPart.Position.Y, finalPosition.Z)
				else
					-- 4. LÓGICA SUELO (GRID PURO)
					local hitPos = result.Position

					-- Pequeño empujón anti-clip
					local targetPos = hitPos + (result.Normal * 0.1)
					if math.abs(result.Normal.Y) >= 0.9 then
						targetPos = Vector3.new(targetPos.X, hitPos.Y, targetPos.Z)
					end

					finalPosition = GridUtil.SnapPosition(targetPos, ghostSize)
				end

				currentGhost:PivotTo(finalPosition)

				-- VALIDACIÓN DE COLISIÓN (ROJO/VERDE)
				local ignoreList = { currentGhost.Instance }
				if self.Player.Character then
					table.insert(ignoreList, self.Player.Character)
				end

				-- Validamos
				local isValid =
					PlacementValidator.IsValid(currentGhost.Instance, currentGhost.Hitbox.CFrame, ignoreList)
				currentGhost:SetState(isValid)
			else
				currentGhost:SetState(false)
			end
		end
	end)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		local currentGhost = self.CurrentGhost
		if not self.IsPlacing or not currentGhost then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if
				(RequestPlacement :: RemoteFunction):InvokeServer(
					currentGhost.PlaceableName,
					currentGhost.Hitbox.CFrame
				)
			then
				-- Éxito (Opcional: Sonido)
			else
				warn("Placement Failed")
			end
		elseif input.KeyCode == Enum.KeyCode.R then
			currentGhost:Rotate()
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.X then
			self:DisablePlacement()
		end
	end)
end

return PlacementController
