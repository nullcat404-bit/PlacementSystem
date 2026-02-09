-- src/client/ClientRuntime.client.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Services = script.Parent.Services

local loadedControllers = {}

-- 1. Cargar todos los módulos
for _, module in ipairs(Services:GetChildren()) do
	if module:IsA("ModuleScript") then
		local service = require(module)
		table.insert(loadedControllers, service)
	end
end

-- 2. Inicializarlos todos (Aquí se llama a tu Init)
for _, service in ipairs(loadedControllers) do
	if service.Init then
		task.spawn(function() -- task.spawn evita que un error en uno detenga a los demás
			service:Init()
		end)
	end
end

print("Client started successfully")
