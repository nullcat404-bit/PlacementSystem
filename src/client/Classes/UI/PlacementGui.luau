--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlaceablesData = require(ReplicatedStorage.Data.PlaceablesData)

local PlacementGui = {}
PlacementGui.__index = PlacementGui

-- // Types
type PlaceableStats = PlaceablesData.PlaceableStats

type self = {
	ScreenGui: ScreenGui,
	MainFrame: Frame,
	ItemsContainer: ScrollingFrame,
	Template: Frame?,
	ImageId: string,
	OnItemSelected: ((itemId: string) -> ())?,
	_connections: { RBXScriptConnection },
}

export type PlacementGui = typeof(setmetatable({} :: self, PlacementGui))

-- // Constructor
function PlacementGui.new(screenGui: ScreenGui): PlacementGui
	local self = setmetatable({} :: self, PlacementGui)

	self.ScreenGui = screenGui
	self.MainFrame = screenGui:WaitForChild("MainFrame") :: Frame
	self.ItemsContainer = self.MainFrame:WaitForChild("ItemsFrame") :: ScrollingFrame
	self._connections = {}

	local templateFound = self.ItemsContainer:FindFirstChildWhichIsA("Frame")

	if templateFound then
		self.Template = templateFound:Clone()
		self:_clearList()
	else
		warn("[PlacementGui] No se encontró un botón Template en ItemsFrame.")
	end

	return self
end

-- // Public Methods

function PlacementGui:PopulateList()
	if not self.Template then
		return
	end

	self:_clearList()

	for itemId, data in pairs(PlaceablesData) do
		local newItemFrame = self.Template:Clone()
		newItemFrame.Name = itemId
		newItemFrame.LayoutOrder = data.Price
		newItemFrame.Visible = true
		newItemFrame.Parent = self.ItemsContainer

		self:_setupItemFrame(newItemFrame, data)

		local button = newItemFrame:FindFirstChild("ImageButton") :: ImageButton
		button.Image = data.ImageId
		if button then
			local conn = button.Activated:Connect(function()
				self:_onItemClicked(itemId)
			end)
			table.insert(self._connections, conn)
		end
	end
end

function PlacementGui:SetVisible(isVisible: boolean)
	self.MainFrame.Visible = isVisible
end

function PlacementGui:Destroy()
	for _, conn in ipairs(self._connections) do
		conn:Disconnect()
	end
	self._connections = {}
	setmetatable(self, nil)
end

-- // Private Helpers

function PlacementGui:_setupItemFrame(frame: Frame, data: PlaceableStats)
	local nameLabel = frame:FindFirstChild("Name") :: TextLabel
	if nameLabel then
		nameLabel.Text = data.Name
	end
end

function PlacementGui:_onItemClicked(itemId: string)
	if self.OnItemSelected then
		self.OnItemSelected(itemId)
	end
end

function PlacementGui:_clearList()
	for _, child in ipairs(self.ItemsContainer:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

return PlacementGui
