-- src/client/ClientRuntime.client.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Controllers = script.Parent.Controllers

local loadedControllers = {}

-- 1. Cargar todos los módulos
for _, module in ipairs(Controllers:GetChildren()) do
	if module:IsA("ModuleScript") then
		local controller = require(module)
		table.insert(loadedControllers, controller)
	end
end

-- 2. Inicializarlos todos (Aquí se llama a tu Init)
for _, controller in ipairs(loadedControllers) do
	if controller.Init then
		task.spawn(function() -- task.spawn evita que un error en uno detenga a los demás
			controller:Init()
		end)
	end
end

print("Client started successfully")
