--!strict
local ModelUtil = {}

-- Obtiene el Hitbox existente O crea uno nuevo calculado matemáticamente
function ModelUtil.GetOrCreateHitbox(instance: Model | BasePart): BasePart
	-- 1. Buscar Hitbox manual
	local existing = instance:FindFirstChild("Hitbox")
	if existing and existing:IsA("BasePart") then
		return existing
	end

	-- 2. Usar PrimaryPart si es Modelo
	if instance:IsA("Model") and instance.PrimaryPart then
		return instance.PrimaryPart
	end

	-- 3. Si es una sola parte, ella es su propio hitbox
	if instance:IsA("BasePart") then
		return instance
	end

	-- 4. Generar Hitbox Automático (Bounding Box)
	return ModelUtil._createAutoHitbox(instance)
end

function ModelUtil._createAutoHitbox(instance: Model | BasePart): BasePart
	local cframe: CFrame, size: Vector3

	if instance:IsA("Model") then
		cframe, size = instance:GetBoundingBox()
	else
		-- Fallback (aunque el paso 3 ya cubre esto)
		local part = instance :: BasePart
		cframe = part.CFrame
		size = part.Size
	end

	local hitbox = Instance.new("Part")
	hitbox.Name = "AutoHitbox"
	hitbox.Size = size
	hitbox.CFrame = cframe
	hitbox.Anchored = true
	hitbox.CanCollide = false
	hitbox.Transparency = 1
	hitbox.Parent = instance

	if instance:IsA("Model") then
		instance.PrimaryPart = hitbox
	end

	return hitbox
end

return ModelUtil
