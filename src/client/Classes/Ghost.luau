--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlaceablesData = require(ReplicatedStorage.Data.PlaceablesData)

local Modules = ReplicatedStorage:WaitForChild("Modules")
local Utils = Modules:WaitForChild("Utils")
local ModelUtil = require(Utils:WaitForChild("ModelUtils"))
-- PlacementValidator no es necesario aquí, lo usa el Controller

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Placeables = Assets:WaitForChild("Placeables")

local Ghost = {}
Ghost.__index = Ghost

-- // Types
type self = {
	Instance: Model | BasePart,
	Hitbox: BasePart,
	RotationY: number,
	PlaceableName: string,
	IsVisible: boolean,
}
export type Ghost = typeof(setmetatable({} :: self, Ghost))

local ROTATION_STEP = 90
local TWEEN_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- // Constructor
function Ghost.new(placeableName: string): Ghost?
	local data = PlaceablesData[placeableName]
	if not data then
		return nil
	end

	local self = setmetatable({} :: self, Ghost)

	self.PlaceableName = placeableName
	self.RotationY = 0
	self.IsVisible = true

	self.Instance = self:_createVisualModel(data.ModelName)
	-- Asegúrate de que ModelUtil.GetOrCreateHitbox devuelva una BasePart válida
	self.Hitbox = ModelUtil.GetOrCreateHitbox(self.Instance)

	return self
end

-- // Public Methods

-- CAMBIO IMPORTANTE AQUÍ: Aceptamos CFrame o Vector3
function Ghost.PivotTo(self: Ghost, target: CFrame | Vector3)
	if typeof(target) == "CFrame" then
		-- MODO PARED/SNAP: El Controller ya calculó todo (posición + rotación exacta)
		-- Confiamos en el CFrame y lo aplicamos directo.
		self.Instance:PivotTo(target)
	else
		-- MODO SUELO: Recibimos solo posición (Vector3)
		-- Nosotros calculamos la altura y aplicamos la rotación guardada (RotationY)
		local halfHeight = self.Hitbox.Size.Y / 2
		local heightOffset = Vector3.new(0, halfHeight, 0)

		local rotationCFrame = CFrame.Angles(0, math.rad(self.RotationY), 0)
		local finalCFrame = CFrame.new(target + heightOffset) * rotationCFrame

		self.Instance:PivotTo(finalCFrame)
	end
end

function Ghost.Rotate(self: Ghost)
	self.RotationY += ROTATION_STEP
	if self.RotationY >= 360 then
		self.RotationY = 0
	end
end

function Ghost.SetState(self: Ghost, isValid: boolean)
	local color = isValid and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)

	local function applyColor(obj: Instance)
		if obj:IsA("BasePart") and obj ~= self.Hitbox then
			obj.Color = color
		end
	end

	applyColor(self.Instance)
	for _, obj in self.Instance:GetDescendants() do
		applyColor(obj)
	end
end

function Ghost.Destroy(self: Ghost)
	if self.Instance then
		self.Instance:Destroy()
	end
	table.clear(self)
end

-- // Private Methods
function Ghost._createVisualModel(self: Ghost, modelName: string): Model | BasePart
	local original = Placeables:FindFirstChild(modelName)
	if not original then
		error("Model not found in Shared/Assets/Placeables: " .. modelName)
	end

	local clone = original:Clone()

	-- Recomendación: Parentar DESPUÉS de configurar propiedades es mejor para rendimiento,
	-- pero dejarlo aquí está bien.
	clone.Parent = workspace

	local function applyStyle(obj: Instance)
		if obj:IsA("BasePart") then
			-- Propiedades visuales del fantasma
			obj.Transparency = 0.5
			obj.CanCollide = false
			obj.CastShadow = false
			obj.Anchored = true
			obj.Material = Enum.Material.Neon

			-- ESTO ES CLAVE PARA QUE SE PONGAN ROJOS LOS MUROS
			if obj:IsA("UnionOperation") or obj:IsA("MeshPart") then
				obj.UsePartColor = true
			end

			obj.Color = Color3.fromRGB(0, 255, 0)
		end
	end

	applyStyle(clone)
	for _, obj in clone:GetDescendants() do
		applyStyle(obj)
	end

	return clone
end

return Ghost
