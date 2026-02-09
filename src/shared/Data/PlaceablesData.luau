--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type PlaceableStats = {
	Name: string,
	Price: number,
	Size: Vector3,
	PlacementType: "Floor" | "Wall",
	ModelName: string,
	ImageId: string, -- Asegúrate de que este campo exista
}

local PlaceablesData: { [string]: PlaceableStats } = {
	["Chair"] = {
		Name = "Wooden Chair",
		Price = 50,
		Size = Vector3.new(4, 6, 4),
		PlacementType = "Floor",
		ModelName = "Chair",
		-- Pon aquí el ID de la imagen de la silla
		ImageId = "rbxassetid://74915990150101",
	},

	["Table"] = {
		Name = "Dining Table",
		Price = 150,
		Size = Vector3.new(8, 5, 6),
		PlacementType = "Floor",
		ModelName = "Table",
		-- Pon aquí el ID de la imagen de la mesa (si es diferente)
		ImageId = "rbxassetid://112210871398653",
	},

	["Wall"] = {
		Name = "Brick Wall",
		Price = 10,
		Size = Vector3.new(12, 10, 1),
		PlacementType = "Wall",
		ModelName = "Wall",
		-- Pon aquí el ID de la imagen de la pared
		ImageId = "rbxassetid://129255963855667",
	},
}

return PlaceablesData
