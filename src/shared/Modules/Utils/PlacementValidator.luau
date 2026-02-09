--!strict
local PlacementValidator = {}
local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude

function PlacementValidator.IsValid(object: Model | BasePart, cframe: CFrame, ignoreList: { Instance? }): boolean
	overlapParams.FilterDescendantsInstances = ignoreList

	local size = object:IsA("Model") and object:GetExtentsSize() or (object :: BasePart).Size
	local boundsSize = size - Vector3.new(0.15, 0.15, 0.15)

	local partsInBox = workspace:GetPartBoundsInBox(cframe, boundsSize, overlapParams)

	if #partsInBox > 0 then
		return false
	end

	return true
end

return PlacementValidator
