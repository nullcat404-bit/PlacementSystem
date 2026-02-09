--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

-- // Modules
local PlaceablesData = require(ReplicatedStorage.Data.PlaceablesData)
local PlacementValidator = require(ReplicatedStorage.Modules.Utils.PlacementValidator)

-- // Assets
local Assets = ReplicatedStorage.Assets
local Placeables = Assets.Placeables

-- // Network
local Network = ReplicatedStorage.Network
local RequestPlacement = Network.Functions.RequestPlacement

-- // Service Definition
local PlacementService = {}

-- // Public Methods
function PlacementService.Init()
	RequestPlacement.OnServerInvoke = function(player, itemName, itemCFrame)
		return PlacementService:PlaceItem(player, itemName, itemCFrame)
	end
end

-- // Internal Logic
function PlacementService:PlaceItem(player: Player, itemName: string, itemCFrame: CFrame): boolean
	if typeof(itemName) ~= "string" or typeof(itemCFrame) ~= "CFrame" then
		return false
	end

	local data = PlaceablesData[itemName]
	if not data then
		return false
	end

	local character = player.Character
	if not character or not character.PrimaryPart then
		return false
	end

	if (character.PrimaryPart.Position - itemCFrame.Position).Magnitude > 40 then
		return false
	end

	local modelTemplate = Placeables:FindFirstChild(data.ModelName)
	if not modelTemplate then
		return false
	end

	local realItem = modelTemplate:Clone()

	if realItem:IsA("Model") then
		realItem:PivotTo(itemCFrame)
	elseif realItem:IsA("BasePart") then
		realItem.CFrame = itemCFrame
	end

	local ignoreList = { player.Character, realItem }
	local isValid = PlacementValidator.IsValid(realItem, itemCFrame, ignoreList)

	if isValid then
		realItem.Parent = Workspace

		for _, part in realItem:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = true
			end
		end

		return true
	end

	realItem:Destroy()
	return false
end

return PlacementService
