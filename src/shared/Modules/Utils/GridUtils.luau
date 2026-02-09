--!strict
-- // Roblox Services

local GRID_SIZE = 4

--!strict
local GridUtil = {}

local GRID_SIZE = 4 -- Asegúrate que esto coincida con el tamaño de tus muros (ej. 4 studs)

-- src/shared/Modules/Utils/GridUtil.luau
--!strict
local GridUtil = {}

local GRID_SIZE = 4 -- Tu tamaño de cuadrícula

function GridUtil.SnapPosition(position: Vector3, rotatedSize: Vector3): Vector3
	-- 1. Calculamos X y Z basándonos en el grid
	local x = math.round(position.X / GRID_SIZE) * GRID_SIZE
	local z = math.round(position.Z / GRID_SIZE) * GRID_SIZE

	-- 2. AJUSTE DE CENTRADO (Lógica Global):
	-- Detectamos si el objeto ocupa un número "Impar" de cuadros (ej. 1x1, 3x3)
	-- Si es impar, lo movemos medio cuadro para que quede centrado.
	-- Usamos math.round para soportar medidas decimales (ej. 18.9 -> 19 -> ~5 cuadros)
	local gridUnitsX = math.round(rotatedSize.X / GRID_SIZE)
	local gridUnitsZ = math.round(rotatedSize.Z / GRID_SIZE)

	if gridUnitsX % 2 ~= 0 then
		x += GRID_SIZE / 2
	end
	if gridUnitsZ % 2 ~= 0 then
		z += GRID_SIZE / 2
	end

	-- 3. ALTURA (Y):
	-- CORRECCIÓN IMPORTANTE: Devolvemos la altura original del suelo (position.Y).
	-- No le sumamos la mitad de la altura aquí, porque el Ghost.PivotTo ya lo hace.
	return Vector3.new(x, position.Y, z)
end

function GridUtil.GetGridSize(): number
	return GRID_SIZE
end

return GridUtil
